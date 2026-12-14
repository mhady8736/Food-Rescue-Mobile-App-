import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/admin/presentation/admin_donations_screen.dart';
import '../../features/admin/presentation/admin_users_screen.dart';
import '../../features/auth/application/session.dart';
import '../../features/auth/domain/app_user.dart';
import '../../features/auth/presentation/complete_profile_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/suspended_screen.dart';
import '../../features/auth/presentation/verify_email_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/browse/presentation/browse_screen.dart';
import '../../features/donations/presentation/donation_details_screen.dart';
import '../../features/donations/presentation/donation_form_screen.dart';
import '../../features/donations/presentation/my_donations_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/impact/presentation/impact_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/change_password_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/profile/presentation/public_profile_screen.dart';
import '../../features/reservations/presentation/reservation_details_screen.dart';
import '../../features/reservations/presentation/reservations_screen.dart';
import '../../features/shell/presentation/main_shell.dart';
import 'app_routes.dart';

export 'app_routes.dart';

/// Decides which page a person may see, from their session. Returns the page to
/// send them to, or null to let them stay where they are.
///
/// Kept as a plain function so it can be unit-tested without Firebase.
@visibleForTesting
String? guard(Session session, String location) {
  // The Impact page is public (like the website's /impact).
  if (location == AppRoutes.impact && session.stage != SessionStage.loading) return null;
  switch (session.stage) {
    case SessionStage.loading:
    case SessionStage.error:
      // Don't move anyone while we wait (e.g. in the middle of signing up).
      // At app start they are on the splash, which shows a spinner or "try again".
      return null;

    case SessionStage.signedOut:
      return AppRoutes.loggedOutPages.contains(location) ? null : AppRoutes.welcome;

    case SessionStage.needsProfile:
      // The register screen may be finishing its own work: let it.
      if (location == AppRoutes.completeProfile || location == AppRoutes.register) return null;
      return AppRoutes.completeProfile;

    case SessionStage.suspended:
      return location == AppRoutes.suspended ? null : AppRoutes.suspended;

    case SessionStage.unverified:
      return location == AppRoutes.verifyEmail ? null : AppRoutes.verifyEmail;

    case SessionStage.ready:
      if (AppRoutes.gatePages.contains(location)) return AppRoutes.home;
      final role = session.user!.role;
      final donorPage = AppRoutes.donorOnly.contains(location) || AppRoutes.isEditDonation(location);
      if (role != UserRole.donor && donorPage) return AppRoutes.home;
      if (role == UserRole.donor && AppRoutes.receiverOnly.contains(location)) return AppRoutes.home;
      // The rules check the admin claim on every admin write; this only hides the pages.
      if (role != UserRole.admin && AppRoutes.adminOnly.contains(location)) return AppRoutes.home;
      return null;
  }
}

/// The app's navigation map: which screen opens for which path, and the guards.
final appRouterProvider = Provider<GoRouter>((ref) {
  // Re-check the guards every time the session changes.
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  // Switching tabs: a quick cross-fade (no slide: the bottom bar stays put).
  CustomTransitionPage<void> tab(Widget child) => CustomTransitionPage(
    child: child,
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 120),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurveTween(curve: Curves.easeOut).animate(animation),
      child: child,
    ),
  );

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => guard(ref.read(sessionProvider), state.matchedLocation),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.splash),
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(path: AppRoutes.forgotPassword, builder: (_, _) => const ForgotPasswordScreen()),
      GoRoute(path: AppRoutes.completeProfile, builder: (_, _) => const CompleteProfileScreen()),
      GoRoute(path: AppRoutes.verifyEmail, builder: (_, _) => const VerifyEmailScreen()),
      GoRoute(path: AppRoutes.suspended, builder: (_, _) => const SuspendedScreen()),
      // "/donations/new" must come before "/donations/:id", or "new" would be read as an id.
      GoRoute(path: AppRoutes.addDonation, builder: (_, _) => const DonationFormScreen()),
      GoRoute(
        path: AppRoutes.donationDetails,
        builder: (_, state) => DonationDetailsScreen(donationId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'edit',
            builder: (_, state) => DonationFormScreen(donationId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.reservationDetails,
        builder: (_, state) => ReservationDetailsScreen(reservationId: state.pathParameters['id']!),
      ),

      GoRoute(path: AppRoutes.impact, builder: (_, _) => const ImpactScreen()),
      GoRoute(path: AppRoutes.editProfile, builder: (_, _) => const EditProfileScreen()),
      GoRoute(path: AppRoutes.changePassword, builder: (_, _) => const ChangePasswordScreen()),
      GoRoute(
        path: AppRoutes.userProfile,
        builder: (_, state) => PublicProfileScreen(uid: state.pathParameters['id']!),
      ),

      // The main app: the pages below share the bottom navigation bar.
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.home, pageBuilder: (_, _) => tab(const HomeScreen())),
          GoRoute(path: AppRoutes.myDonations, pageBuilder: (_, _) => tab(const MyDonationsScreen())),
          GoRoute(path: AppRoutes.browse, pageBuilder: (_, _) => tab(const BrowseScreen())),
          GoRoute(path: AppRoutes.reservations, pageBuilder: (_, _) => tab(const ReservationsScreen())),
          GoRoute(path: AppRoutes.notifications, pageBuilder: (_, _) => tab(const NotificationsScreen())),
          GoRoute(path: AppRoutes.profile, pageBuilder: (_, _) => tab(const ProfileScreen())),
          GoRoute(path: AppRoutes.adminUsers, pageBuilder: (_, _) => tab(const AdminUsersScreen())),
          GoRoute(path: AppRoutes.adminDonations, pageBuilder: (_, _) => tab(const AdminDonationsScreen())),
        ],
      ),
    ],
  );
});
