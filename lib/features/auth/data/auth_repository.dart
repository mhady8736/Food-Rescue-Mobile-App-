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
    final credential = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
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

  /// True when the account can log in with a password. Google-only accounts can't yet:
  /// they get "Set a password" instead of "Change password".
  bool get hasPassword => _auth.currentUser?.providerData.any((p) => p.providerId == 'password') ?? false;

  /// Website rule: the current password must be right, and the new one different.
  /// Firebase also asks for a recent login before a password change, so we log in again
  /// with the current password first (that is also how we check it).
  Future<void> changePassword({required String current, required String next}) async {
    final user = _auth.currentUser!;
    await user.reauthenticateWithCredential(EmailAuthProvider.credential(email: user.email!, password: current));
    await user.updatePassword(next);
  }

  /// For Google accounts: adds a password, so the same email can also log in with it.
  /// Firebase may ask for a recent login ("requires-recent-login"): then the person logs
  /// out and in again with Google and tries once more.
  Future<void> setPassword(String next) async {
    final user = _auth.currentUser!;
    await user.linkWithCredential(EmailAuthProvider.credential(email: user.email!, password: next));
    await user.reload();
  }

  /// True when the account has the `admin` custom claim (set by scripts/admin/set-admin.mjs).
  /// [refresh] fetches a fresh token, so a claim given a minute ago is seen at once.
  Future<bool> isAdmin({bool refresh = false}) async {
    final user = _auth.currentUser;
    if (user == null) return false;
    final token = await user.getIdTokenResult(refresh);
    return token.claims?['admin'] == true;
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

/// Log in, sign up and log out go through here; widgets never call Firebase Auth directly.
final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(firebaseAuthProvider)));
