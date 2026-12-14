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

  // Admin tabs (accounts with the admin role)
  static const adminUsers = '/admin/users';
  static const adminDonations = '/admin/donations';

  // Full-screen pages opened from the tabs
  static const addDonation = '/donations/new';
  static const donationDetails = '/donations/:id';
  static const donationEdit = '/donations/:id/edit';
  static const reservationDetails = '/reservations/:id';
  static const editProfile = '/profile/edit';
  static const changePassword = '/profile/password';
  static const userProfile = '/users/:id';

  /// The public Impact page: open to everyone, also logged out.
  static const impact = '/impact';

  /// Address of someone's public profile, e.g. /users/abc123.
  static String user(String id) => '/users/$id';

  /// Address of one donation, e.g. /donations/abc123.
  static String donation(String id) => '/donations/$id';

  /// Address of its edit page, e.g. /donations/abc123/edit.
  static String editDonation(String id) => '/donations/$id/edit';

  /// Address of one reservation, e.g. /reservations/abc123.
  static String reservation(String id) => '/reservations/$id';

  /// True for /donations/{id}/edit (donors only).
  static bool isEditDonation(String location) => RegExp(r'^/donations/[^/]+/edit$').hasMatch(location);

  /// Pages anyone can see while logged out.
  static const loggedOutPages = {welcome, login, register, forgotPassword};

  /// Pages that only make sense before reaching the main app.
  static const gatePages = {splash, ...loggedOutPages, completeProfile, verifyEmail, suspended};

  /// Tabs and pages that belong to one role only.
  static const donorOnly = {myDonations, addDonation};
  static const receiverOnly = {browse};
  static const adminOnly = {adminUsers, adminDonations};
}
