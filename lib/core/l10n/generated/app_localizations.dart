import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// App name (website: common.brand).
  ///
  /// In en, this message translates to:
  /// **'Food Rescue'**
  String get appName;

  /// Website: meta.description.
  ///
  /// In en, this message translates to:
  /// **'Connecting surplus food with people who need it, so less food goes to waste.'**
  String get appTagline;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @languageSwitchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch to Arabic'**
  String get languageSwitchTooltip;

  /// No description provided for @heroEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Less waste, more meals'**
  String get heroEyebrow;

  /// No description provided for @heroTitle.
  ///
  /// In en, this message translates to:
  /// **'Rescue food. Feed people.'**
  String get heroTitle;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @joinNow.
  ///
  /// In en, this message translates to:
  /// **'Join now'**
  String get joinNow;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get orDivider;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get backToHome;

  /// No description provided for @useAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use another account'**
  String get useAnotherAccount;

  /// No description provided for @howTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get howTitle;

  /// No description provided for @stepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {n}'**
  String stepLabel(int n);

  /// No description provided for @step1Title.
  ///
  /// In en, this message translates to:
  /// **'Post surplus food'**
  String get step1Title;

  /// No description provided for @step1Text.
  ///
  /// In en, this message translates to:
  /// **'A donor adds what they have, how much, and when it can be picked up.'**
  String get step1Text;

  /// No description provided for @step2Title.
  ///
  /// In en, this message translates to:
  /// **'Reserve it nearby'**
  String get step2Title;

  /// No description provided for @step2Text.
  ///
  /// In en, this message translates to:
  /// **'Receivers see the food closest to them and reserve it in one tap.'**
  String get step2Text;

  /// No description provided for @step3Title.
  ///
  /// In en, this message translates to:
  /// **'Pick it up'**
  String get step3Title;

  /// No description provided for @step3Text.
  ///
  /// In en, this message translates to:
  /// **'The donor confirms, you both see each other\'s phone number, and the food gets picked up.'**
  String get step3Text;

  /// No description provided for @splashError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t connect. Check your internet connection and try again.'**
  String get splashError;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get passwordHint;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneLabel;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'Only shared after you confirm a reservation'**
  String get phoneHint;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Log in to keep rescuing food.'**
  String get loginSubtitle;

  /// No description provided for @forgotLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotLink;

  /// No description provided for @newHere.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get newHere;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'It only takes a minute.'**
  String get registerSubtitle;

  /// No description provided for @joinAs.
  ///
  /// In en, this message translates to:
  /// **'I want to join as'**
  String get joinAs;

  /// No description provided for @donorTitle.
  ///
  /// In en, this message translates to:
  /// **'Donor'**
  String get donorTitle;

  /// No description provided for @donorText.
  ///
  /// In en, this message translates to:
  /// **'I have surplus food to share'**
  String get donorText;

  /// No description provided for @receiverTitle.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get receiverTitle;

  /// No description provided for @receiverText.
  ///
  /// In en, this message translates to:
  /// **'I collect food for people in need'**
  String get receiverText;

  /// No description provided for @roleLockedNote.
  ///
  /// In en, this message translates to:
  /// **'You can\'t change this later.'**
  String get roleLockedNote;

  /// No description provided for @registerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerSubmit;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccount;

  /// No description provided for @completeProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'One more step'**
  String get completeProfileTitle;

  /// No description provided for @completeProfileText.
  ///
  /// In en, this message translates to:
  /// **'Tell us how you\'ll use Food Rescue.'**
  String get completeProfileText;

  /// No description provided for @verifyEyebrow.
  ///
  /// In en, this message translates to:
  /// **'One last step'**
  String get verifyEyebrow;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get verifyTitle;

  /// No description provided for @verifyText.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link to {email}. Open it, then come back and tap \"I\'ve confirmed my email\".'**
  String verifyText(String email);

  /// No description provided for @verifyWhy.
  ///
  /// In en, this message translates to:
  /// **'Confirming your email keeps fake accounts out, so donors and receivers can trust each other.'**
  String get verifyWhy;

  /// No description provided for @verifyCheck.
  ///
  /// In en, this message translates to:
  /// **'I\'ve confirmed my email'**
  String get verifyCheck;

  /// No description provided for @verifyResend.
  ///
  /// In en, this message translates to:
  /// **'Resend link'**
  String get verifyResend;

  /// No description provided for @verifyResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend link in {seconds}s'**
  String verifyResendIn(int seconds);

  /// No description provided for @verifySent.
  ///
  /// In en, this message translates to:
  /// **'A new link is on its way. Check your inbox (and spam folder).'**
  String get verifySent;

  /// No description provided for @verifyNotYet.
  ///
  /// In en, this message translates to:
  /// **'Your email isn\'t confirmed yet. Open the link in the email, then try again.'**
  String get verifyNotYet;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email. We\'ll send you a link to choose a new password.'**
  String get forgotSubtitle;

  /// No description provided for @forgotSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send link'**
  String get forgotSubmit;

  /// No description provided for @forgotSentText.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for {email}, we sent a link to it. Check your inbox (and spam folder).'**
  String forgotSentText(String email);

  /// No description provided for @forgotBack.
  ///
  /// In en, this message translates to:
  /// **'Back to log in'**
  String get forgotBack;

  /// No description provided for @suspendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended'**
  String get suspendedTitle;

  /// No description provided for @suspendedText.
  ///
  /// In en, this message translates to:
  /// **'You can\'t use Food Rescue with this account right now. If you think this is a mistake, please contact the Food Rescue team.'**
  String get suspendedText;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMyDonations.
  ///
  /// In en, this message translates to:
  /// **'My donations'**
  String get navMyDonations;

  /// No description provided for @navBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get navBrowse;

  /// No description provided for @navReservations.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get navReservations;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navNotifications;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @homeHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeHello(String name);

  /// No description provided for @homeDonorText.
  ///
  /// In en, this message translates to:
  /// **'Have surplus food today? Post it, and a receiver nearby can reserve it.'**
  String get homeDonorText;

  /// No description provided for @homeReceiverText.
  ///
  /// In en, this message translates to:
  /// **'Find food near you and reserve it in one tap.'**
  String get homeReceiverText;

  /// No description provided for @homeAdminText.
  ///
  /// In en, this message translates to:
  /// **'Admin tools will be added in a later step.'**
  String get homeAdminText;

  /// No description provided for @addDonation.
  ///
  /// In en, this message translates to:
  /// **'Add a donation'**
  String get addDonation;

  /// No description provided for @browseFood.
  ///
  /// In en, this message translates to:
  /// **'Browse food'**
  String get browseFood;

  /// No description provided for @myDonationsTitle.
  ///
  /// In en, this message translates to:
  /// **'My donations'**
  String get myDonationsTitle;

  /// No description provided for @reservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reservations'**
  String get reservationsTitle;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get profileTitle;

  /// No description provided for @comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Coming in the next step'**
  String get comingSoonTitle;

  /// No description provided for @comingSoonText.
  ///
  /// In en, this message translates to:
  /// **'We\'re building this page. It will be ready in one of the next steps.'**
  String get comingSoonText;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileRole.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get profileRole;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @profileNoPhone.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get profileNoPhone;

  /// No description provided for @profileRoleNote.
  ///
  /// In en, this message translates to:
  /// **'Email and account type can\'t be changed.'**
  String get profileRoleNote;

  /// No description provided for @emailConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Email confirmed'**
  String get emailConfirmed;

  /// No description provided for @roleDonor.
  ///
  /// In en, this message translates to:
  /// **'Donor'**
  String get roleDonor;

  /// No description provided for @roleReceiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver'**
  String get roleReceiver;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try logging in instead.'**
  String get errorEmailTaken;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'This password is too weak. Use at least 8 characters, mixing letters and numbers.'**
  String get errorWeakPassword;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your connection and try again.'**
  String get errorNoInternet;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a few minutes and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get errorAccountDisabled;

  /// No description provided for @errorMethodDisabled.
  ///
  /// In en, this message translates to:
  /// **'This sign-in method isn\'t turned on yet.'**
  String get errorMethodDisabled;

  /// No description provided for @errorGoogleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in isn\'t set up for this app yet.'**
  String get errorGoogleNotConfigured;

  /// No description provided for @errorGoogleFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in didn\'t work. Please try again.'**
  String get errorGoogleFailed;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this.'**
  String get errorForbidden;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get nameRequired;

  /// No description provided for @nameMin.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters.'**
  String get nameMin;

  /// No description provided for @nameMax.
  ///
  /// In en, this message translates to:
  /// **'Name is too long.'**
  String get nameMax;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get passwordRequired;

  /// No description provided for @passwordMin.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get passwordMin;

  /// No description provided for @passwordMax.
  ///
  /// In en, this message translates to:
  /// **'Password is too long.'**
  String get passwordMax;

  /// No description provided for @phoneMax.
  ///
  /// In en, this message translates to:
  /// **'Phone is too long.'**
  String get phoneMax;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use digits only (you can start with +).'**
  String get phoneInvalid;

  /// No description provided for @roleRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose donor or receiver.'**
  String get roleRequired;

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kmAway(String km);

  /// No description provided for @portionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 portion} other{{count} portions}}'**
  String portionsCount(int count);

  /// No description provided for @expiresInHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Expires in 1 hr} other{Expires in {count} hrs}}'**
  String expiresInHours(int count);

  /// No description provided for @statusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get statusAvailable;

  /// No description provided for @statusReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get statusReserved;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @foodTypeBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery & bread'**
  String get foodTypeBakery;

  /// No description provided for @foodTypeCookedMeals.
  ///
  /// In en, this message translates to:
  /// **'Cooked meals'**
  String get foodTypeCookedMeals;

  /// No description provided for @foodTypeFruitsVegetables.
  ///
  /// In en, this message translates to:
  /// **'Fruits & vegetables'**
  String get foodTypeFruitsVegetables;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
