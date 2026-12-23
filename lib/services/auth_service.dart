import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:kottra_app/services/notification_service.dart';
import 'package:kottra_app/services/user_service.dart';

/// Notice left when a Resigned or Terminated employee is signed out. The login
/// screen shows its own translated text for it.
const String deactivatedAccountMessage =
    'Your account is no longer active. Please contact your manager.';

/// Why the app signed the user out on its own. The login screen shows it once.
class SignOutNotice {
  SignOutNotice._();

  static String? _pending;

  static void set(String message) => _pending = message;

  /// Returns the pending message, if any, and clears it.
  static String? take() {
    final message = _pending;
    _pending = null;
    return message;
  }
}

abstract class AuthServiceBase {
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  });

  /// Returns false when the user closed Google's sign-in window.
  Future<bool> signInWithGoogle();

  Future<void> signInWithEmployeeToken(String loginToken);

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();
}

class AuthService implements AuthServiceBase {
  AuthService({
    FirebaseAuth? firebaseAuth,
    FirebaseFunctions? firebaseFunctions,
    GoogleSignIn? googleSignIn,
    UserService? userService,
  }) : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
       _firebaseFunctions = firebaseFunctions ?? FirebaseFunctions.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
       _userService = userService ?? UserService();

  final FirebaseAuth _firebaseAuth;
  final FirebaseFunctions _firebaseFunctions;
  final GoogleSignIn _googleSignIn;
  final UserService _userService;

  static Future<void>? _googleInitialization;

  /// Google's plugin must be initialized exactly once per app run.
  Future<void> _initializeGoogle() async {
    try {
      await (_googleInitialization ??= _googleSignIn.initialize());
    } catch (_) {
      _googleInitialization = null;
      rethrow;
    }
  }

  @override
  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<bool> signInWithGoogle() async {
    await _initializeGoogle();
    final GoogleSignInAccount googleUser;
    try {
      googleUser = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        // Android also reports a missing SHA-1 fingerprint this way.
        debugPrint('Google sign-in canceled: ${error.description}');
        return false;
      }
      rethrow;
    }
    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final AuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );

    final UserCredential result = await _firebaseAuth.signInWithCredential(
      credential,
    );
    final User? user = result.user;
    if (user != null) {
      // Not awaited: login must not wait for it, or fail with it.
      unawaited(_ensureProfile(user));
    }
    return true;
  }

  /// Store owners find people to add by their profile. Checked at every Google
  /// login, so one that failed to save is created the next time.
  Future<void> _ensureProfile(User user) async {
    try {
      await _userService.createProfileIfMissing(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName,
        photoUrl: user.photoURL,
      );
    } catch (error) {
      debugPrint('Could not create the user profile: $error');
    }
  }

  @override
  Future<void> signInWithEmployeeToken(String loginToken) async {
    final HttpsCallable callable = _firebaseFunctions.httpsCallable(
      'consumeEmployeeLoginToken',options: HttpsCallableOptions(limitedUseAppCheckToken: true)
    );
    final HttpsCallableResult<dynamic> result = await callable.call(
      <String, dynamic>{'token': loginToken},
    );

    final dynamic data = result.data;
    if (data is! Map) {
      throw const FormatException(
        'The consumeEmployeeLoginToken response is invalid.',
      );
    }

    final dynamic customTokenValue = data['customToken'];
    if (customTokenValue is! String || customTokenValue.isEmpty) {
      throw const FormatException(
        'The consumeEmployeeLoginToken response did not include a customToken.',
      );
    }

    await _firebaseAuth.signInWithCustomToken(customTokenValue);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _firebaseAuth.sendPasswordResetEmail(email: email);

  @override
  Future<void> signOut() async {
    // Clear notifications first so a signed-out device stops receiving the
    // user's reminders and pushes.
    await NotificationService.instance.clearForSignOut();
    await Future.wait<void>([_firebaseAuth.signOut(), _googleSignIn.signOut()]);
  }
}
