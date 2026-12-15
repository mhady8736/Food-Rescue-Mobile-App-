// Who may open which page: the router guard for each session stage and role.

import 'package:flutter_test/flutter_test.dart';
import 'package:food_rescue/core/router/app_router.dart';
import 'package:food_rescue/features/auth/application/session.dart';
import 'package:food_rescue/features/auth/domain/app_user.dart';

Session ready(UserRole role) => Session(
  SessionStage.ready,
  user: AppUser(uid: 'u', name: 'N', role: role, status: UserStatus.active),
);

void main() {
  test('logged out: only the logged-out pages, everything else goes to welcome', () {
    const s = Session(SessionStage.signedOut);
    expect(guard(s, AppRoutes.login), isNull);
    expect(guard(s, AppRoutes.register), isNull);
    expect(guard(s, AppRoutes.forgotPassword), isNull);
    expect(guard(s, AppRoutes.home), AppRoutes.welcome);
    expect(guard(s, AppRoutes.profile), AppRoutes.welcome);
    expect(guard(s, AppRoutes.splash), AppRoutes.welcome);
  });

  test('while loading nobody is moved (e.g. in the middle of signing up)', () {
    const s = Session(SessionStage.loading);
    expect(guard(s, AppRoutes.register), isNull);
    expect(guard(s, AppRoutes.splash), isNull);
  });

  test('no profile yet: choose the role first', () {
    const s = Session(SessionStage.needsProfile);
    expect(guard(s, AppRoutes.home), AppRoutes.completeProfile);
    expect(guard(s, AppRoutes.login), AppRoutes.completeProfile);
    expect(guard(s, AppRoutes.register), isNull);
  });

  test('email not confirmed: the verify page only', () {
    const s = Session(SessionStage.unverified);
    expect(guard(s, AppRoutes.home), AppRoutes.verifyEmail);
    expect(guard(s, AppRoutes.verifyEmail), isNull);
  });

  test('suspended: the suspended page only', () {
    const s = Session(SessionStage.suspended);
    expect(guard(s, AppRoutes.home), AppRoutes.suspended);
    expect(guard(s, AppRoutes.verifyEmail), AppRoutes.suspended);
    expect(guard(s, AppRoutes.suspended), isNull);
  });

  test('ready: sign-in pages lead home, role-only pages are protected', () {
    expect(guard(ready(UserRole.donor), AppRoutes.login), AppRoutes.home);
    expect(guard(ready(UserRole.donor), AppRoutes.myDonations), isNull);
    expect(guard(ready(UserRole.donor), AppRoutes.addDonation), isNull);
    expect(guard(ready(UserRole.donor), AppRoutes.browse), AppRoutes.home);
    expect(guard(ready(UserRole.receiver), AppRoutes.browse), isNull);
    expect(guard(ready(UserRole.receiver), AppRoutes.myDonations), AppRoutes.home);
    expect(guard(ready(UserRole.receiver), AppRoutes.addDonation), AppRoutes.home);
  });

  test('donation pages: details for everyone signed in, edit for donors only', () {
    final details = AppRoutes.donation('abc123');
    final edit = AppRoutes.editDonation('abc123');
    expect(details, '/donations/abc123');
    expect(edit, '/donations/abc123/edit');

    expect(guard(ready(UserRole.receiver), details), isNull);
    expect(guard(ready(UserRole.donor), details), isNull);
    expect(guard(ready(UserRole.donor), edit), isNull);
    expect(guard(ready(UserRole.receiver), edit), AppRoutes.home);
    expect(guard(ready(UserRole.admin), edit), AppRoutes.home);
    expect(guard(const Session(SessionStage.signedOut), details), AppRoutes.welcome);
  });

  test('admin pages are for admins only; profile pages for everyone signed in', () {
    expect(guard(ready(UserRole.admin), AppRoutes.adminUsers), isNull);
    expect(guard(ready(UserRole.admin), AppRoutes.adminDonations), isNull);
    expect(guard(ready(UserRole.donor), AppRoutes.adminUsers), AppRoutes.home);
    expect(guard(ready(UserRole.receiver), AppRoutes.adminDonations), AppRoutes.home);

    expect(AppRoutes.user('abc'), '/users/abc');
    for (final role in UserRole.values) {
      expect(guard(ready(role), AppRoutes.user('abc')), isNull);
      expect(guard(ready(role), AppRoutes.editProfile), isNull);
      expect(guard(ready(role), AppRoutes.changePassword), isNull);
    }
    expect(guard(const Session(SessionStage.signedOut), AppRoutes.user('abc')), AppRoutes.welcome);
  });
}
