/// All screen addresses in one place, so we never mistype a path.
abstract final class AppRoutes {
  // Before the main app
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const completeProfile = '/complete-profile';
  static const verifyEmail = '/verify-email';
  static const suspended = '/suspended';

  // Main app (bottom navigation tabs)
  static const home = '/home';
  static const myDonations = '/my-donations';
  static const browse = '/browse';
  static const reservations = '/reservations';
  static const notifications = '/notifications';
  static const profile = '/profile';

  // Full-screen pages opened from the tabs
  static const addDonation = '/donations/new';

  /// Pages anyone can see while logged out.
  static const loggedOutPages = {welcome, login, register, forgotPassword};

  /// Pages that only make sense before reaching the main app.
  static const gatePages = {splash, ...loggedOutPages, completeProfile, verifyEmail, suspended};

  /// Tabs and pages that belong to one role only.
  static const donorOnly = {myDonations, addDonation};
  static const receiverOnly = {browse};
}
