// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Food Rescue';

  @override
  String get appTagline =>
      'Connecting surplus food with people who need it, so less food goes to waste.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSwitchTooltip => 'Switch to Arabic';

  @override
  String get heroEyebrow => 'Less waste, more meals';

  @override
  String get heroTitle => 'Rescue food. Feed people.';

  @override
  String get logIn => 'Log in';

  @override
  String get joinNow => 'Join now';

  @override
  String get logOut => 'Log out';

  @override
  String get continueAction => 'Continue';

  @override
  String get orDivider => 'or';

  @override
  String get retry => 'Try again';

  @override
  String get backToHome => 'Back to home';

  @override
  String get useAnotherAccount => 'Use another account';

  @override
  String get howTitle => 'How it works';

  @override
  String stepLabel(int n) {
    return 'Step $n';
  }

  @override
  String get step1Title => 'Post surplus food';

  @override
  String get step1Text =>
      'A donor adds what they have, how much, and when it can be picked up.';

  @override
  String get step2Title => 'Reserve it nearby';

  @override
  String get step2Text =>
      'Receivers see the food closest to them and reserve it in one tap.';

  @override
  String get step3Title => 'Pick it up';

  @override
  String get step3Text =>
      'The donor confirms, you both see each other\'s phone number, and the food gets picked up.';

  @override
  String get splashError =>
      'We couldn\'t connect. Check your internet connection and try again.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get phoneLabel => 'Phone (optional)';

  @override
  String get phoneHint => 'Only shared after you confirm a reservation';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Log in to keep rescuing food.';

  @override
  String get forgotLink => 'Forgot password?';

  @override
  String get newHere => 'New here?';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle => 'It only takes a minute.';

  @override
  String get joinAs => 'I want to join as';

  @override
  String get donorTitle => 'Donor';

  @override
  String get donorText => 'I have surplus food to share';

  @override
  String get receiverTitle => 'Receiver';

  @override
  String get receiverText => 'I collect food for people in need';

  @override
  String get roleLockedNote => 'You can\'t change this later.';

  @override
  String get registerSubmit => 'Create account';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get completeProfileTitle => 'One more step';

  @override
  String get completeProfileText => 'Tell us how you\'ll use Food Rescue.';

  @override
  String get verifyEyebrow => 'One last step';

  @override
  String get verifyTitle => 'Confirm your email';

  @override
  String verifyText(String email) {
    return 'We sent a confirmation link to $email. Open it, then come back and tap \"I\'ve confirmed my email\".';
  }

  @override
  String get verifyWhy =>
      'Confirming your email keeps fake accounts out, so donors and receivers can trust each other.';

  @override
  String get verifyCheck => 'I\'ve confirmed my email';

  @override
  String get verifyResend => 'Resend link';

  @override
  String verifyResendIn(int seconds) {
    return 'Resend link in ${seconds}s';
  }

  @override
  String get verifySent =>
      'A new link is on its way. Check your inbox (and spam folder).';

  @override
  String get verifyNotYet =>
      'Your email isn\'t confirmed yet. Open the link in the email, then try again.';

  @override
  String get forgotTitle => 'Reset your password';

  @override
  String get forgotSubtitle =>
      'Enter your account email. We\'ll send you a link to choose a new password.';

  @override
  String get forgotSubmit => 'Send link';

  @override
  String forgotSentText(String email) {
    return 'If an account exists for $email, we sent a link to it. Check your inbox (and spam folder).';
  }

  @override
  String get forgotBack => 'Back to log in';

  @override
  String get suspendedTitle => 'Your account is suspended';

  @override
  String get suspendedText =>
      'You can\'t use Food Rescue with this account right now. If you think this is a mistake, please contact the Food Rescue team.';

  @override
  String get navHome => 'Home';

  @override
  String get navMyDonations => 'My donations';

  @override
  String get navBrowse => 'Browse';

  @override
  String get navReservations => 'Reservations';

  @override
  String get navNotifications => 'Alerts';

  @override
  String get navProfile => 'Profile';

  @override
  String homeHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeDonorText =>
      'Have surplus food today? Post it, and a receiver nearby can reserve it.';

  @override
  String get homeReceiverText =>
      'Find food near you and reserve it in one tap.';

  @override
  String get homeAdminText => 'Admin tools will be added in a later step.';

  @override
  String get addDonation => 'Add a donation';

  @override
  String get browseFood => 'Browse food';

  @override
  String get myDonationsTitle => 'My donations';

  @override
  String get reservationsTitle => 'Reservations';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get comingSoonTitle => 'Coming in the next step';

  @override
  String get comingSoonText =>
      'We\'re building this page. It will be ready in one of the next steps.';

  @override
  String get profileName => 'Name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileRole => 'Account type';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profileNoPhone => 'Not added';

  @override
  String get profileRoleNote => 'Email and account type can\'t be changed.';

  @override
  String get emailConfirmed => 'Email confirmed';

  @override
  String get roleDonor => 'Donor';

  @override
  String get roleReceiver => 'Receiver';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get errorInvalidCredentials => 'Invalid email or password.';

  @override
  String get errorEmailTaken =>
      'An account with this email already exists. Try logging in instead.';

  @override
  String get errorWeakPassword =>
      'This password is too weak. Use at least 8 characters, mixing letters and numbers.';

  @override
  String get errorNoInternet =>
      'No internet connection. Check your connection and try again.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Please wait a few minutes and try again.';

  @override
  String get errorAccountDisabled => 'This account has been disabled.';

  @override
  String get errorMethodDisabled => 'This sign-in method isn\'t turned on yet.';

  @override
  String get errorGoogleNotConfigured =>
      'Google sign-in isn\'t set up for this app yet.';

  @override
  String get errorGoogleFailed =>
      'Google sign-in didn\'t work. Please try again.';

  @override
  String get errorForbidden => 'You don\'t have permission to do this.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get nameRequired => 'Name is required.';

  @override
  String get nameMin => 'Name must be at least 2 characters.';

  @override
  String get nameMax => 'Name is too long.';

  @override
  String get emailRequired => 'Email is required.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get passwordMin => 'Password must be at least 8 characters.';

  @override
  String get passwordMax => 'Password is too long.';

  @override
  String get phoneMax => 'Phone is too long.';

  @override
  String get phoneInvalid => 'Use digits only (you can start with +).';

  @override
  String get roleRequired => 'Choose donor or receiver.';

  @override
  String kmAway(String km) {
    return '$km km';
  }

  @override
  String portionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count portions',
      one: '1 portion',
    );
    return '$_temp0';
  }

  @override
  String expiresInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expires in $count hrs',
      one: 'Expires in 1 hr',
    );
    return '$_temp0';
  }

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusReserved => 'Reserved';

  @override
  String get statusExpired => 'Expired';

  @override
  String get foodTypeBakery => 'Bakery & bread';

  @override
  String get foodTypeCookedMeals => 'Cooked meals';

  @override
  String get foodTypeFruitsVegetables => 'Fruits & vegetables';
}
