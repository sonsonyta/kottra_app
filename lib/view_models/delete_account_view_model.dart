import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:kottra_app/services/account_service.dart';

/// Why an account wasn't deleted. The screen turns each into a translated
/// message.
enum DeleteAccountError {
  missingPassword,
  wrongPassword,
  wrongAccount,
  ownsStore,
  tooManyAttempts,
  network,
  unknown,
}

class DeleteAccountViewModel extends ChangeNotifier {
  DeleteAccountViewModel({AccountServiceBase? accountService})
    : _accountService = accountService ?? AccountService() {
    login = _accountService.login;
  }

  final AccountServiceBase _accountService;

  /// Kept from the start, as it can't be read once the account is gone.
  late final AccountLogin login;

  bool _isLoading = false;
  bool _isDisposed = false;
  AccountDeletion? _result;
  DeleteAccountError? _error;
  List<String> _ownedStores = const [];

  bool get isLoading => _isLoading;

  /// Set once the account is deleted, or its deletion requested.
  AccountDeletion? get result => _result;

  DeleteAccountError? get error => _error;

  /// The stores to hand over or delete first, for [DeleteAccountError.ownsStore].
  List<String> get ownedStores => _ownedStores;

  /// Checks the form before asking the user to confirm.
  bool validate(String password) {
    final missing = login == AccountLogin.password && password.isEmpty;
    _error = missing ? DeleteAccountError.missingPassword : null;
    _notify();
    return !missing;
  }

  Future<void> submit({String password = ''}) async {
    if (_isLoading || _result != null || !validate(password)) return;
    _isLoading = true;
    _notify();

    try {
      if (login != AccountLogin.employee &&
          !await _accountService.reauthenticate(password: password)) {
        return;
      }
      final result = await _accountService.deleteAccount();
      if (result == AccountDeletion.deleted) await _signOut();
      _result = result;
    } on OwnsStoreException catch (error) {
      _ownedStores = error.storeNames;
      _error = DeleteAccountError.ownsStore;
    } on Exception catch (error) {
      debugPrint('Account deletion failed: $error');
      _error = _errorFor(error);
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  /// The account is already gone, so a failure here must not look like one.
  Future<void> _signOut() async {
    try {
      await _accountService.signOut();
    } catch (error) {
      debugPrint('Sign-out after account deletion failed: $error');
    }
  }

  DeleteAccountError _errorFor(Exception error) {
    if (error is FirebaseAuthException) {
      return switch (error.code) {
        'wrong-password' ||
        'invalid-credential' ||
        'INVALID_LOGIN_CREDENTIALS' => DeleteAccountError.wrongPassword,
        'user-mismatch' => DeleteAccountError.wrongAccount,
        'too-many-requests' => DeleteAccountError.tooManyAttempts,
        'network-request-failed' => DeleteAccountError.network,
        _ => DeleteAccountError.unknown,
      };
    }
    if (error is FirebaseFunctionsException) {
      return switch (error.code) {
        // iOS reports a failed connection as 'unknown'.
        'unavailable' ||
        'deadline-exceeded' ||
        'unknown' => DeleteAccountError.network,
        _ => DeleteAccountError.unknown,
      };
    }
    return DeleteAccountError.unknown;
  }

  // Signing out can close the screen before submit() finishes.
  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
