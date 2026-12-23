import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:kottra_app/services/auth_service.dart';

/// Why a login failed. The login screen turns each into a translated message.
enum LoginError {
  missingCredentials,
  missingToken,
  missingEmail,
  invalidEmail,
  wrongCredentials,
  deactivated,
  tooManyAttempts,
  network,
  tokenInvalid,
  tokenUsed,
  tokenExpired,
  unknown,
}

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({AuthServiceBase? authService})
    : _authService = authService ?? AuthService(),
      _error = SignOutNotice.take() == null ? null : LoginError.deactivated;

  final AuthServiceBase _authService;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController tokenController = TextEditingController();

  bool _isLoading = false;
  LoginError? _error;
  String? _resetSentTo;

  bool get isLoading => _isLoading;
  LoginError? get error => _error;

  /// The address a password reset link was just requested for.
  String? get resetSentTo => _resetSentTo;

  /// Clears the error or the reset confirmation, whichever is showing.
  void clearMessage() {
    if (_error == null && _resetSentTo == null) {
      return;
    }
    _error = null;
    _resetSentTo = null;
    notifyListeners();
  }

  /// Fills the token field from copied [text]. The POS can also copy the token
  /// inside a message ("Employee: … Token: … Expires: …"); only the token is
  /// kept.
  void pasteToken(String text) {
    final String token = _extractToken(text);
    if (token.isEmpty) {
      return;
    }
    tokenController.value = TextEditingValue(
      text: token,
      selection: TextSelection.collapsed(offset: token.length),
    );
    clearMessage();
  }

  /// Whether a scanned QR code can hold a login token, so that others (store
  /// attendance, staff ID card, links) are refused before asking the server.
  static bool isTokenQr(String text) =>
      RegExp(r'^[A-Za-z0-9_-]{32,}$').hasMatch(_extractToken(text));

  static String _extractToken(String text) {
    final Match? labelled = RegExp(
      r'^\s*Token:\s*(\S+)',
      multiLine: true,
    ).firstMatch(text);
    return labelled?.group(1) ?? text.trim();
  }

  /// Logs in with the token in a scanned QR code, which holds the same text
  /// that [pasteToken] accepts.
  Future<bool> loginWithScannedToken(String text) {
    pasteToken(text);
    return loginWithToken();
  }

  Future<bool> loginWithEmailPassword() async {
    final String email = emailController.text.trim();
    final String password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      return _fail(LoginError.missingCredentials);
    }

    return _runAuthAction(() async {
      await _authService.signInWithEmailPassword(
        email: email,
        password: password,
      );
    });
  }

  /// Emails a link for setting a new password to the address in the email field.
  Future<void> sendPasswordReset() async {
    final String email = emailController.text.trim();
    if (email.isEmpty) {
      _fail(LoginError.missingEmail);
      return;
    }

    await _runAuthAction(() async {
      try {
        await _authService.sendPasswordResetEmail(email);
      } on FirebaseAuthException catch (error) {
        // Don't reveal whether an address has an account.
        if (error.code != 'user-not-found') {
          rethrow;
        }
      }
      _resetSentTo = email;
    });
  }

  /// False without an [error] when the user closed Google's window.
  Future<bool> loginWithGoogle() =>
      _loginWithWindow(_authService.signInWithGoogle);

  /// False without an [error] when the user closed Apple's window.
  Future<bool> loginWithApple() =>
      _loginWithWindow(_authService.signInWithApple);

  Future<bool> _loginWithWindow(Future<bool> Function() signIn) async {
    bool signedIn = false;
    final bool succeeded = await _runAuthAction(() async {
      signedIn = await signIn();
    });
    return succeeded && signedIn;
  }

  Future<bool> loginWithToken() async {
    final String token = tokenController.text.trim();
    if (token.isEmpty) {
      return _fail(LoginError.missingToken);
    }

    return _runAuthAction(() async {
      await _authService.signInWithEmployeeToken(token);
    });
  }

  bool _fail(LoginError error) {
    _error = error;
    _resetSentTo = null;
    notifyListeners();
    return false;
  }

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    // The keyboard can submit again while a login is running.
    if (_isLoading) {
      return false;
    }
    _isLoading = true;
    _error = null;
    _resetSentTo = null;
    notifyListeners();

    try {
      await action();
      return true;
    } on Exception catch (error) {
      debugPrint('Login failed: $error');
      _error = _errorFor(error);
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  LoginError _errorFor(Exception error) {
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'invalid-email' => LoginError.invalidEmail,
        'wrong-password' ||
        'user-not-found' ||
        'invalid-credential' ||
        'INVALID_LOGIN_CREDENTIALS' => LoginError.wrongCredentials,
        'user-disabled' => LoginError.deactivated,
        'too-many-requests' => LoginError.tooManyAttempts,
        'network-request-failed' => LoginError.network,
        _ => LoginError.unknown,
      };
    }
    if (error is FirebaseFunctionsException) {
      return _tokenErrorFor(error);
    }
    return LoginError.unknown;
  }

  /// Maps the errors thrown by the `consumeEmployeeLoginToken` function.
  LoginError _tokenErrorFor(FirebaseFunctionsException error) {
    switch (error.code) {
      case 'invalid-argument':
      case 'not-found':
        return LoginError.tokenInvalid;
      case 'failed-precondition':
        // One code for three cases, so the message tells them apart.
        return switch (error.message) {
          'Employee is not active.' => LoginError.deactivated,
          'Employee login token has already been used.' => LoginError.tokenUsed,
          _ => LoginError.tokenExpired,
        };
      case 'deadline-exceeded':
        // Also the code for a request that timed out on the phone.
        return error.message == 'Employee login token has expired.'
            ? LoginError.tokenExpired
            : LoginError.network;
      case 'unavailable':
      // iOS reports a failed connection as 'unknown'; errors on the server
      // arrive as 'internal'.
      case 'unknown':
        return LoginError.network;
      default:
        return LoginError.unknown;
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    tokenController.dispose();
    super.dispose();
  }
}
