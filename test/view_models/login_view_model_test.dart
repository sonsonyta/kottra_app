import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/services/auth_service.dart';
import 'package:kottra_app/view_models/login_view_model.dart';

class FakeAuthService implements AuthServiceBase {
  FakeAuthService({
    this.onEmailPasswordSignIn,
    this.onGoogleSignIn,
    this.onAppleSignIn,
    this.onTokenSignIn,
    this.onPasswordReset,
  });

  Future<void> Function(String email, String password)? onEmailPasswordSignIn;
  Future<bool> Function()? onGoogleSignIn;
  Future<bool> Function()? onAppleSignIn;
  Future<void> Function(String token)? onTokenSignIn;
  Future<void> Function(String email)? onPasswordReset;

  String? lastEmail;
  String? lastPassword;
  String? lastToken;
  int emailPasswordLoginCalls = 0;
  int googleLoginCalls = 0;
  int tokenLoginCalls = 0;

  @override
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    emailPasswordLoginCalls++;
    lastEmail = email;
    lastPassword = password;
    await onEmailPasswordSignIn?.call(email, password);
  }

  @override
  Future<bool> signInWithGoogle() async {
    googleLoginCalls++;
    return await onGoogleSignIn?.call() ?? true;
  }

  @override
  Future<bool> signInWithApple() async =>
      await onAppleSignIn?.call() ?? true;

  @override
  Future<void> signInWithEmployeeToken(String loginToken) async {
    tokenLoginCalls++;
    lastToken = loginToken;
    await onTokenSignIn?.call(loginToken);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async =>
      onPasswordReset?.call(email);

  @override
  Future<void> signOut() async {}
}

void main() {
  group('LoginViewModel', () {
    test('logs in with email and password successfully', () async {
      final FakeAuthService authService = FakeAuthService();
      final LoginViewModel viewModel = LoginViewModel(authService: authService);

      viewModel.emailController.text = ' employee@example.com ';
      viewModel.passwordController.text = 'secret123';

      final bool result = await viewModel.loginWithEmailPassword();

      expect(result, isTrue);
      expect(authService.emailPasswordLoginCalls, 1);
      expect(authService.lastEmail, 'employee@example.com');
      expect(authService.lastPassword, 'secret123');
      expect(viewModel.error, isNull);
      expect(viewModel.isLoading, isFalse);

      viewModel.dispose();
    });

    test(
      'returns validation error when email or password is missing',
      () async {
        final LoginViewModel viewModel = LoginViewModel(
          authService: FakeAuthService(),
        );

        viewModel.emailController.text = '';
        viewModel.passwordController.text = '';

        final bool result = await viewModel.loginWithEmailPassword();

        expect(result, isFalse);
        expect(viewModel.error, LoginError.missingCredentials);
        expect(viewModel.isLoading, isFalse);

        viewModel.dispose();
      },
    );

    test('logs in with token successfully', () async {
      final FakeAuthService authService = FakeAuthService();
      final LoginViewModel viewModel = LoginViewModel(authService: authService);

      viewModel.tokenController.text = ' employee-token ';

      final bool result = await viewModel.loginWithToken();

      expect(result, isTrue);
      expect(authService.tokenLoginCalls, 1);
      expect(authService.lastToken, 'employee-token');
      expect(viewModel.error, isNull);

      viewModel.dispose();
    });

    test('logs in with Google', () async {
      final FakeAuthService authService = FakeAuthService();
      final LoginViewModel viewModel = LoginViewModel(authService: authService);

      expect(await viewModel.loginWithGoogle(), isTrue);
      expect(authService.googleLoginCalls, 1);
      expect(viewModel.error, isNull);

      viewModel.dispose();
    });

    test('closing the Google window is not an error', () async {
      final LoginViewModel viewModel = LoginViewModel(
        authService: FakeAuthService(onGoogleSignIn: () async => false),
      );

      expect(await viewModel.loginWithGoogle(), isFalse);
      expect(viewModel.error, isNull);
      expect(viewModel.isLoading, isFalse);

      viewModel.dispose();
    });

    test('closing the Apple window is not an error, finishing logs in', () async {
      bool finishes = false;
      final LoginViewModel viewModel = LoginViewModel(
        authService: FakeAuthService(onAppleSignIn: () async => finishes),
      );
      expect(await viewModel.loginWithApple(), isFalse);
      expect(viewModel.error, isNull);

      finishes = true;
      expect(await viewModel.loginWithApple(), isTrue);
      viewModel.dispose();
    });

    test('surfaces service errors from Google sign in', () async {
      final LoginViewModel viewModel = LoginViewModel(
        authService: FakeAuthService(
          onGoogleSignIn: () async {
            throw Exception('Google login failed.');
          },
        ),
      );

      final bool result = await viewModel.loginWithGoogle();

      expect(result, isFalse);
      expect(viewModel.error, LoginError.unknown);
      expect(viewModel.isLoading, isFalse);

      viewModel.dispose();
    });
  });

  group('LoginViewModel errors', () {
    Future<LoginError?> emailError(String code) async {
      final viewModel = LoginViewModel(
        authService: FakeAuthService(
          onEmailPasswordSignIn: (_, _) async =>
              throw FirebaseAuthException(code: code),
        ),
      );
      viewModel.emailController.text = 'a@example.com';
      viewModel.passwordController.text = 'secret';
      expect(await viewModel.loginWithEmailPassword(), isFalse);
      final error = viewModel.error;
      viewModel.dispose();
      return error;
    }

    Future<LoginError?> tokenError(String code, String message) async {
      final viewModel = LoginViewModel(
        authService: FakeAuthService(
          onTokenSignIn: (_) async =>
              throw FirebaseFunctionsException(code: code, message: message),
        ),
      );
      viewModel.tokenController.text = 'abc';
      expect(await viewModel.loginWithToken(), isFalse);
      final error = viewModel.error;
      viewModel.dispose();
      return error;
    }

    test('maps email sign-in codes', () async {
      expect(await emailError('wrong-password'), LoginError.wrongCredentials);
      expect(await emailError('user-not-found'), LoginError.wrongCredentials);
      expect(
        await emailError('invalid-credential'),
        LoginError.wrongCredentials,
      );
      expect(await emailError('invalid-email'), LoginError.invalidEmail);
      expect(await emailError('user-disabled'), LoginError.deactivated);
      expect(await emailError('too-many-requests'), LoginError.tooManyAttempts);
      expect(await emailError('network-request-failed'), LoginError.network);
      expect(await emailError('something-else'), LoginError.unknown);
    });

    test('maps token function errors', () async {
      expect(
        await tokenError('not-found', 'Invalid users login token.'),
        LoginError.tokenInvalid,
      );
      expect(
        await tokenError(
          'failed-precondition',
          'Employee login token has already been used.',
        ),
        LoginError.tokenUsed,
      );
      expect(
        await tokenError(
          'deadline-exceeded',
          'Employee login token has expired.',
        ),
        LoginError.tokenExpired,
      );
      expect(
        await tokenError('deadline-exceeded', 'DEADLINE_EXCEEDED'),
        LoginError.network,
      );
      expect(await tokenError('unavailable', ''), LoginError.network);
      expect(await tokenError('internal', 'INTERNAL'), LoginError.unknown);
    });
  });

  group('LoginViewModel password reset', () {
    LoginViewModel build(Future<void> Function(String) onReset) {
      final viewModel = LoginViewModel(
        authService: FakeAuthService(onPasswordReset: onReset),
      );
      addTearDown(viewModel.dispose);
      return viewModel;
    }

    test('asks for the email first', () async {
      var calls = 0;
      final viewModel = build((_) async => calls++);
      await viewModel.sendPasswordReset();
      expect(viewModel.error, LoginError.missingEmail);
      expect(calls, 0);
    });

    test('sends to the trimmed address, until the next message', () async {
      String? sentTo;
      final viewModel = build((email) async => sentTo = email);
      viewModel.emailController.text = ' a@example.com ';
      await viewModel.sendPasswordReset();
      expect(sentTo, 'a@example.com');
      expect(viewModel.resetSentTo, 'a@example.com');
      expect(viewModel.error, isNull);

      await viewModel.loginWithEmailPassword();
      expect(viewModel.resetSentTo, isNull);
      expect(viewModel.error, LoginError.missingCredentials);
    });

    test('does not reveal an unknown address', () async {
      final viewModel = build(
        (_) async => throw FirebaseAuthException(code: 'user-not-found'),
      );
      viewModel.emailController.text = 'a@example.com';
      await viewModel.sendPasswordReset();
      expect(viewModel.resetSentTo, 'a@example.com');
      expect(viewModel.error, isNull);
    });

    test('reports a failed connection', () async {
      final viewModel = build(
        (_) async =>
            throw FirebaseAuthException(code: 'network-request-failed'),
      );
      viewModel.emailController.text = 'a@example.com';
      await viewModel.sendPasswordReset();
      expect(viewModel.resetSentTo, isNull);
      expect(viewModel.error, LoginError.network);
    });
  });

  group('LoginViewModel pasteToken', () {
    late LoginViewModel viewModel;
    setUp(() => viewModel = LoginViewModel(authService: FakeAuthService()));
    tearDown(() => viewModel.dispose());

    test('trims a copied token', () {
      viewModel.pasteToken('  aB3_-x \n');
      expect(viewModel.tokenController.text, 'aB3_-x');
    });

    test('takes only the token from the full copied details', () {
      viewModel.pasteToken(
        'Employee: A B\nEmployee Code: E1\nToken: aB3_-x\nExpires: 1/1/2027',
      );
      expect(viewModel.tokenController.text, 'aB3_-x');
    });

    test('keeps the field when the clipboard is empty', () {
      viewModel.tokenController.text = 'typed';
      viewModel.pasteToken('');
      expect(viewModel.tokenController.text, 'typed');
    });
  });

  group('LoginViewModel scanned token', () {
    const token = 'aB3_-xaB3_-xaB3_-xaB3_-xaB3_-x12';

    test('accepts only codes that can hold a token', () {
      expect(LoginViewModel.isTokenQr(token), isTrue);
      expect(LoginViewModel.isTokenQr('Employee: A\nToken: $token'), isTrue);
      expect(LoginViewModel.isTokenQr(''), isFalse);
      expect(LoginViewModel.isTokenQr('EMP-001'), isFalse);
      expect(
        LoginViewModel.isTokenQr('kottra-attendance:abcdefghijklmnopqrstuvwxyz'),
        isFalse,
      );
      expect(
        LoginViewModel.isTokenQr('https://example.com/aB3aB3aB3aB3aB3aB3'),
        isFalse,
      );
    });

    test('logs in with the scanned token', () async {
      final authService = FakeAuthService();
      final viewModel = LoginViewModel(authService: authService);
      expect(await viewModel.loginWithScannedToken(' $token '), isTrue);
      expect(authService.lastToken, token);
      viewModel.dispose();
    });
  });

  group('LoginViewModel deactivated account', () {
    test('shows the pending sign-out notice once', () {
      SignOutNotice.set(deactivatedAccountMessage);

      final first = LoginViewModel(authService: FakeAuthService());
      final second = LoginViewModel(authService: FakeAuthService());

      expect(first.error, LoginError.deactivated);
      expect(second.error, isNull);
      first.dispose();
      second.dispose();
    });

    test('explains a token login refused for an inactive employee', () async {
      final viewModel = LoginViewModel(
        authService: FakeAuthService(
          onTokenSignIn: (_) async => throw FirebaseFunctionsException(
            code: 'failed-precondition',
            message: 'Employee is not active.',
          ),
        ),
      );
      viewModel.tokenController.text = 'abc';

      expect(await viewModel.loginWithToken(), isFalse);
      expect(viewModel.error, LoginError.deactivated);
      viewModel.dispose();
    });
  });
}
