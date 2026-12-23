import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:kottra_app/services/auth_service.dart';
import 'package:kottra_app/view_models/employee_identity.dart';

/// How the signed-in person proves it's them before their account is deleted.
enum AccountLogin {
  apple,
  google,
  password,

  /// An employee account. It belongs to the store, so deleting it is a request
  /// and needs no new login.
  employee,
}

enum AccountDeletion { deleted, requested }

/// The account is the only owner of these stores, so it can't be deleted yet.
class OwnsStoreException implements Exception {
  const OwnsStoreException(this.storeNames);

  final List<String> storeNames;
}

abstract class AccountServiceBase {
  AccountLogin get login;

  /// Logs in again. Returns false when the user closed Google's or Apple's
  /// window.
  Future<bool> reauthenticate({String? password});

  Future<AccountDeletion> deleteAccount();

  Future<void> signOut();
}

class AccountService implements AccountServiceBase {
  AccountService({
    AuthService? authService,
    FirebaseAuth? firebaseAuth,
    FirebaseFunctions? functions,
  }) : _authService = authService ?? AuthService(),
       _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _functions = functions;

  final AuthService _authService;
  final FirebaseAuth _firebaseAuth;
  final FirebaseFunctions? _functions;

  String? _appleAuthorizationCode;

  @override
  AccountLogin get login {
    final User? user = _firebaseAuth.currentUser;
    if (user != null && isEmployeeUid(user.uid)) return AccountLogin.employee;
    return loginFor({
      for (final provider in user?.providerData ?? const <UserInfo>[])
        provider.providerId,
    });
  }

  /// Apple comes first when it's linked, because its access must be revoked.
  /// Its window only opens on iOS.
  @visibleForTesting
  static AccountLogin loginFor(Set<String> providerIds) {
    if (providerIds.contains('apple.com') &&
        defaultTargetPlatform == TargetPlatform.iOS) {
      return AccountLogin.apple;
    }
    return providerIds.contains('google.com')
        ? AccountLogin.google
        : AccountLogin.password;
  }

  @override
  Future<bool> reauthenticate({String? password}) async {
    final User user = _firebaseAuth.currentUser!;
    final AuthCredential? credential = switch (login) {
      AccountLogin.apple => await _requestAppleCredential(),
      AccountLogin.google => await _authService.requestGoogleCredential(),
      AccountLogin.password => EmailAuthProvider.credential(
        email: user.email ?? '',
        password: password ?? '',
      ),
      AccountLogin.employee => null,
    };
    if (credential == null) return false;
    await user.reauthenticateWithCredential(credential);
    return true;
  }

  Future<AuthCredential?> _requestAppleCredential() async {
    final apple = await _authService.requestAppleCredential();
    _appleAuthorizationCode = apple?.authorizationCode;
    return apple?.credential;
  }

  /// Apple requires this when an account is deleted. It needs the account to
  /// still exist, so it runs first; a failure doesn't stop the deletion. Works
  /// only with Apple's code flow set up in Firebase.
  Future<void> _revokeAppleAccess() async {
    final String? code = _appleAuthorizationCode;
    if (code == null) return;
    _appleAuthorizationCode = null;
    try {
      await _firebaseAuth.revokeTokenWithAuthorizationCode(code);
    } catch (error) {
      debugPrint('Could not revoke Apple access: $error');
    }
  }

  @override
  Future<AccountDeletion> deleteAccount() async {
    await _revokeAppleAccess();
    // The function runs next to the database.
    final functions =
        _functions ?? FirebaseFunctions.instanceFor(region: 'asia-east1');
    try {
      final result = await functions
          .httpsCallable('deleteMyAccount')
          .call<Object?>();
      return parseResult(result.data);
    } on FirebaseFunctionsException catch (error) {
      final Object? details = error.details;
      if (details is Map && details['reason'] == 'owns-store') {
        final Object? names = details['storeNames'];
        throw OwnsStoreException([
          if (names is List)
            for (final name in names) '$name',
        ]);
      }
      rethrow;
    }
  }

  static AccountDeletion parseResult(Object? data) =>
      switch (data is Map ? data['status'] : null) {
        'deleted' => AccountDeletion.deleted,
        'requested' => AccountDeletion.requested,
        _ => throw const FormatException('Unexpected deleteMyAccount response'),
      };

  @override
  Future<void> signOut() => _authService.signOut();
}
