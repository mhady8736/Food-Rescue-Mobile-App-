import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import '../data/user_repository.dart';
import '../domain/app_user.dart';

/// Where the person is in the sign-in journey. The router uses it to pick the screen.
enum SessionStage {
  /// Still asking Firebase (app start).
  loading,

  /// Firebase couldn't be reached.
  error,

  signedOut,

  /// Signed in, but `users/{uid}` doesn't exist yet (new Google account, or an
  /// interrupted sign-up): ask for the role.
  needsProfile,

  suspended,

  /// Email/password account whose email isn't confirmed yet.
  unverified,

  /// Everything is fine: show the main app.
  ready,
}

/// The stage plus the data that goes with it. [user] is null until the profile is loaded.
class Session {
  const Session(this.stage, {this.authUser, this.user, this.error});

  final SessionStage stage;
  final User? authUser;
  final AppUser? user;
  final Object? error;
}

/// The Firebase Auth account (null = logged out).
final authUserProvider = StreamProvider<User?>((ref) => ref.watch(authRepositoryProvider).userChanges());

/// The public profile of one user, live.
final userDocProvider = StreamProvider.autoDispose.family<AppUser?, String>(
  (ref, uid) => ref.watch(userRepositoryProvider).watchUser(uid),
);

/// Bumped after "I've confirmed my email" so the session reads the fresh flag.
class AuthRefresh extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

/// Firebase does not tell us when the email gets confirmed, so the verify page bumps this.
final authRefreshProvider = NotifierProvider<AuthRefresh, int>(AuthRefresh.new);

/// Combines the Auth account and the user document into one answer.
final sessionProvider = Provider<Session>((ref) {
  ref.watch(authRefreshProvider);
  final auth = ref.watch(authUserProvider);

  return auth.when(
    loading: () => const Session(SessionStage.loading),
    error: (e, _) => Session(SessionStage.error, error: e),
    data: (authUser) {
      if (authUser == null) return const Session(SessionStage.signedOut);
      // After reload() the cached object can be stale: read the current one.
      final current = ref.read(authRepositoryProvider).currentUser ?? authUser;

      final doc = ref.watch(userDocProvider(authUser.uid));
      // Riverpod retries a failed provider by itself (up to 10 times, ~40 s) and reports
      // "loading" meanwhile. Show the error at once instead (the splash says "no
      // connection, try again"); the retries go on, so it recovers by itself.
      if (doc.hasError && !doc.hasValue) {
        return Session(SessionStage.error, authUser: current, error: doc.error);
      }
      return doc.when(
        loading: () => Session(SessionStage.loading, authUser: current),
        error: (e, _) => Session(SessionStage.error, authUser: current, error: e),
        data: (user) {
          if (user == null) return Session(SessionStage.needsProfile, authUser: current);
          if (user.isSuspended) return Session(SessionStage.suspended, authUser: current, user: user);
          if (!current.emailVerified) {
            return Session(SessionStage.unverified, authUser: current, user: user);
          }
          return Session(SessionStage.ready, authUser: current, user: user);
        },
      );
    },
  );
});

/// When the last verification email was sent (for the resend cooldown).
class VerificationEmailSentAt extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void markSent() => state = DateTime.now();
}

/// When the last email was sent: the verify page counts down from it before a resend.
final verificationEmailSentAtProvider = NotifierProvider<VerificationEmailSentAt, DateTime?>(
  VerificationEmailSentAt.new,
);

/// The signed-in user's private data (phone, email) for the profile page.
final myPrivateProfileProvider = StreamProvider<PrivateProfile?>((ref) {
  final uid = ref.watch(sessionProvider).authUser?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(userRepositoryProvider).watchPrivateProfile(uid);
});
