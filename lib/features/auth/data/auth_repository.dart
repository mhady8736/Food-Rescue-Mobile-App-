import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/firebase/firebase_providers.dart';

/// Everything about the Firebase Auth account: sign up, log in, Google, emails.
class AuthRepository {
  AuthRepository(this._auth);

  final FirebaseAuth _auth;
  Future<void>? _googleInit;

  /// Fires on log in, log out and profile changes.
  Stream<User?> userChanges() => _auth.userChanges();

  User? get currentUser => _auth.currentUser;

  Future<User> register({required String email, required String password}) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user!;
  }

  Future<void> logIn({required String email, required String password}) {
    return _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  }

  /// Shows Google's account picker. Returns `false` if the person closed it.
  Future<bool> logInWithGoogle() async {
    final google = GoogleSignIn.instance;
    await (_googleInit ??= google.initialize());
    try {
      final account = await google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const GoogleSignInException(
          code: GoogleSignInExceptionCode.clientConfigurationError,
          description: 'Google returned no ID token (is the Web client ID configured?).',
        );
      }
      await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
      return true;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }
  }

  /// Emails are written by Firebase in [languageCode] ('ar' or 'en').
  Future<void> sendEmailVerification(String languageCode) async {
    await _auth.setLanguageCode(languageCode);
    await _auth.currentUser?.sendEmailVerification();
  }

  /// Asks the server whether the email is confirmed now. A fresh token is fetched too,
  /// so the security rules see `email_verified == true` right away.
  Future<bool> refreshEmailVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    final fresh = _auth.currentUser!;
    if (fresh.emailVerified) await fresh.getIdToken(true);
    return fresh.emailVerified;
  }

  Future<void> sendPasswordReset({required String email, required String languageCode}) async {
    await _auth.setLanguageCode(languageCode);
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> logOut() async {
    // Also forget the Google account, so the picker shows again next time.
    if (_googleInit != null) {
      try {
        await GoogleSignIn.instance.signOut();
      } on Object {
        // Not signed in with Google: nothing to do.
      }
    }
    await _auth.signOut();
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(firebaseAuthProvider)),
);
