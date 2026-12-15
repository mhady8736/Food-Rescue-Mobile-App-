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
  /// **'Counts of users, donations and reservations. Manage them from the tabs below.'**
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

  /// No description provided for @foodTypeCookedMeals.
  ///
  /// In en, this message translates to:
  /// **'Cooked meals'**
  String get foodTypeCookedMeals;

  /// No description provided for @foodTypeBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery & bread'**
  String get foodTypeBakery;

  /// No description provided for @foodTypeFruitsVegetables.
  ///
  /// In en, this message translates to:
  /// **'Fruits & vegetables'**
  String get foodTypeFruitsVegetables;

  /// No description provided for @foodTypeDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get foodTypeDairy;

  /// No description provided for @foodTypeMeatPoultry.
  ///
  /// In en, this message translates to:
  /// **'Meat & poultry'**
  String get foodTypeMeatPoultry;

  /// No description provided for @foodTypeCannedGoods.
  ///
  /// In en, this message translates to:
  /// **'Canned goods'**
  String get foodTypeCannedGoods;

  /// No description provided for @foodTypeDryGoods.
  ///
  /// In en, this message translates to:
  /// **'Dry goods (rice, pasta…)'**
  String get foodTypeDryGoods;

  /// No description provided for @foodTypeBeverages.
  ///
  /// In en, this message translates to:
  /// **'Beverages'**
  String get foodTypeBeverages;

  /// No description provided for @foodTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get foodTypeOther;

  /// No description provided for @unitMeals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{meal} other{meals}}'**
  String unitMeals(num count);

  /// No description provided for @unitPortions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{portion} other{portions}}'**
  String unitPortions(num count);

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{kg}}'**
  String unitKg(num count);

  /// No description provided for @unitPieces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{piece} other{pieces}}'**
  String unitPieces(num count);

  /// No description provided for @unitBoxes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{box} other{boxes}}'**
  String unitBoxes(num count);

  /// No description provided for @unitBags.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{bag} other{bags}}'**
  String unitBags(num count);

  /// No description provided for @unitLiters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{liter} other{liters}}'**
  String unitLiters(num count);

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

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get statusRemoved;

  /// No description provided for @expiresInHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Expires in 1 hr} other{Expires in {count} hrs}}'**
  String expiresInHours(int count);

  /// No description provided for @expiresInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Expires in 1 day} other{Expires in {count} days}}'**
  String expiresInDays(int count);

  /// No description provided for @expiresSoon.
  ///
  /// In en, this message translates to:
  /// **'Expires in < 1 hr'**
  String get expiresSoon;

  /// No description provided for @timeExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get timeExpired;

  /// No description provided for @kmAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String kmAway(String km);

  /// No description provided for @metersAway.
  ///
  /// In en, this message translates to:
  /// **'{m} m'**
  String metersAway(int m);

  /// No description provided for @donationNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a donation'**
  String get donationNewTitle;

  /// No description provided for @donationNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell receivers what you have and when they can pick it up.'**
  String get donationNewSubtitle;

  /// No description provided for @donationEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit donation'**
  String get donationEditTitle;

  /// No description provided for @fieldFoodType.
  ///
  /// In en, this message translates to:
  /// **'Food type'**
  String get fieldFoodType;

  /// No description provided for @fieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// No description provided for @descriptionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'What is it, how is it packed, anything receivers should know?'**
  String get descriptionPlaceholder;

  /// No description provided for @sectionAmount.
  ///
  /// In en, this message translates to:
  /// **'How much?'**
  String get sectionAmount;

  /// No description provided for @fieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fieldQuantity;

  /// No description provided for @fieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get fieldUnit;

  /// No description provided for @sectionWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get sectionWhen;

  /// No description provided for @pickupFrom.
  ///
  /// In en, this message translates to:
  /// **'Pickup from'**
  String get pickupFrom;

  /// No description provided for @pickupUntil.
  ///
  /// In en, this message translates to:
  /// **'Pickup until'**
  String get pickupUntil;

  /// No description provided for @expiresAt.
  ///
  /// In en, this message translates to:
  /// **'Food expires at'**
  String get expiresAt;

  /// No description provided for @timeHint.
  ///
  /// In en, this message translates to:
  /// **'Pickup must end before (or when) the food expires.'**
  String get timeHint;

  /// No description provided for @chooseDateTime.
  ///
  /// In en, this message translates to:
  /// **'Choose date and time'**
  String get chooseDateTime;

  /// No description provided for @sectionWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get sectionWhere;

  /// No description provided for @pickupAddress.
  ///
  /// In en, this message translates to:
  /// **'Pickup address'**
  String get pickupAddress;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyLocation;

  /// No description provided for @gettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Getting your location…'**
  String get gettingLocation;

  /// No description provided for @locationAdded.
  ///
  /// In en, this message translates to:
  /// **'Location added.'**
  String get locationAdded;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Place the pin on the map instead.'**
  String get locationFailed;

  /// No description provided for @locationRequired.
  ///
  /// In en, this message translates to:
  /// **'Add the pickup location: use the button or tap the map.'**
  String get locationRequired;

  /// No description provided for @mapPickHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the map to set the location, or drag the pin to move it.'**
  String get mapPickHint;

  /// No description provided for @sectionPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo (optional)'**
  String get sectionPhoto;

  /// No description provided for @photoHint.
  ///
  /// In en, this message translates to:
  /// **'One photo, up to 5 MB. We make it smaller and remove its location data before uploading.'**
  String get photoHint;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get chooseFromGallery;

  /// No description provided for @replacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Replace photo'**
  String get replacePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @keepPhoto.
  ///
  /// In en, this message translates to:
  /// **'Keep the photo'**
  String get keepPhoto;

  /// No description provided for @noPhoto.
  ///
  /// In en, this message translates to:
  /// **'No photo yet'**
  String get noPhoto;

  /// No description provided for @photoWillBeRemoved.
  ///
  /// In en, this message translates to:
  /// **'The photo will be removed when you save.'**
  String get photoWillBeRemoved;

  /// No description provided for @preparingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Preparing the photo…'**
  String get preparingPhoto;

  /// No description provided for @uploadingPhoto.
  ///
  /// In en, this message translates to:
  /// **'Uploading photo… {percent}%'**
  String uploadingPhoto(int percent);

  /// No description provided for @fieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes for the receiver (optional)'**
  String get fieldNotes;

  /// No description provided for @notesPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g. Ask for Ahmed at the back door.'**
  String get notesPlaceholder;

  /// No description provided for @publishDonation.
  ///
  /// In en, this message translates to:
  /// **'Publish donation'**
  String get publishDonation;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @fixFields.
  ///
  /// In en, this message translates to:
  /// **'Please fix the highlighted fields.'**
  String get fixFields;

  /// No description provided for @donationPublished.
  ///
  /// In en, this message translates to:
  /// **'Donation published.'**
  String get donationPublished;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get changesSaved;

  /// No description provided for @notEditable.
  ///
  /// In en, this message translates to:
  /// **'This donation is {status} and can no longer be edited.'**
  String notEditable(String status);

  /// No description provided for @onlyOwner.
  ///
  /// In en, this message translates to:
  /// **'Only the donor who posted this donation can edit it.'**
  String get onlyOwner;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @foodTypeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a food type from the list.'**
  String get foodTypeInvalid;

  /// No description provided for @descriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Description is required.'**
  String get descriptionRequired;

  /// No description provided for @descriptionMin.
  ///
  /// In en, this message translates to:
  /// **'Description must be at least 3 characters.'**
  String get descriptionMin;

  /// No description provided for @descriptionMax.
  ///
  /// In en, this message translates to:
  /// **'Description is too long (max 1000 characters).'**
  String get descriptionMax;

  /// No description provided for @quantityNumber.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be a number.'**
  String get quantityNumber;

  /// No description provided for @quantityPositive.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than 0.'**
  String get quantityPositive;

  /// No description provided for @quantityMax.
  ///
  /// In en, this message translates to:
  /// **'Quantity is too large.'**
  String get quantityMax;

  /// No description provided for @unitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Choose a unit from the list.'**
  String get unitInvalid;

  /// No description provided for @addressRequired.
  ///
  /// In en, this message translates to:
  /// **'Address is required.'**
  String get addressRequired;

  /// No description provided for @addressMax.
  ///
  /// In en, this message translates to:
  /// **'Address is too long.'**
  String get addressMax;

  /// No description provided for @notesMax.
  ///
  /// In en, this message translates to:
  /// **'Notes are too long (max 500 characters).'**
  String get notesMax;

  /// No description provided for @dateTimeRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a date and time.'**
  String get dateTimeRequired;

  /// No description provided for @expiryFuture.
  ///
  /// In en, this message translates to:
  /// **'Expiry time must be in the future.'**
  String get expiryFuture;

  /// No description provided for @pickupEndAfterStart.
  ///
  /// In en, this message translates to:
  /// **'Pickup end must be after pickup start.'**
  String get pickupEndAfterStart;

  /// No description provided for @pickupBeforeExpiry.
  ///
  /// In en, this message translates to:
  /// **'Pickup must end before (or when) the food expires.'**
  String get pickupBeforeExpiry;

  /// No description provided for @photoTooBig.
  ///
  /// In en, this message translates to:
  /// **'The photo is too large. The maximum is {mb} MB.'**
  String photoTooBig(int mb);

  /// No description provided for @photoWrongType.
  ///
  /// In en, this message translates to:
  /// **'Only JPG, PNG and WEBP photos can be used.'**
  String get photoWrongType;

  /// No description provided for @photoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo couldn\'t be uploaded. Please try again.'**
  String get photoUploadFailed;

  /// No description provided for @photoUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This file couldn\'t be read as a photo. Try another one.'**
  String get photoUnreadable;

  /// No description provided for @photoPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the camera or gallery. Please try again.'**
  String get photoPickFailed;

  /// No description provided for @cameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off for Food Rescue. You can turn it on in Settings, or choose a photo from the gallery.'**
  String get cameraDenied;

  /// No description provided for @photoNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Your other changes were saved, but the photo was not: {error}'**
  String photoNotSaved(String error);

  /// No description provided for @errorDonationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Donation not found.'**
  String get errorDonationNotFound;

  /// No description provided for @errorDonationChanged.
  ///
  /// In en, this message translates to:
  /// **'This donation was just changed. Refresh and try again.'**
  String get errorDonationChanged;

  /// No description provided for @errorReservedNoDelete.
  ///
  /// In en, this message translates to:
  /// **'This donation is reserved and can\'t be deleted.'**
  String get errorReservedNoDelete;

  /// No description provided for @browseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Surplus food near you, ready to be picked up.'**
  String get browseSubtitle;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search food, description or area…'**
  String get searchPlaceholder;

  /// No description provided for @allFoodTypes.
  ///
  /// In en, this message translates to:
  /// **'All food types'**
  String get allFoodTypes;

  /// No description provided for @maxDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Maximum distance'**
  String get maxDistanceLabel;

  /// No description provided for @anyDistance.
  ///
  /// In en, this message translates to:
  /// **'Any distance'**
  String get anyDistance;

  /// No description provided for @withinKm.
  ///
  /// In en, this message translates to:
  /// **'Within {km} km'**
  String withinKm(int km);

  /// No description provided for @sortedByDistance.
  ///
  /// In en, this message translates to:
  /// **'Sorted by distance from you'**
  String get sortedByDistance;

  /// No description provided for @sortedBySoonest.
  ///
  /// In en, this message translates to:
  /// **'Sorted by: expiring soonest'**
  String get sortedBySoonest;

  /// No description provided for @browseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 donation available} other{{count} donations available}}'**
  String browseCount(int count);

  /// No description provided for @emptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No food available right now'**
  String get emptyTitle;

  /// No description provided for @emptyText.
  ///
  /// In en, this message translates to:
  /// **'Check back soon: new donations are posted every day.'**
  String get emptyText;

  /// No description provided for @emptyFilteredTitle.
  ///
  /// In en, this message translates to:
  /// **'No food matches your filters'**
  String get emptyFilteredTitle;

  /// No description provided for @emptyFilteredText.
  ///
  /// In en, this message translates to:
  /// **'Try a different food type, a wider distance, or clear the search.'**
  String get emptyFilteredText;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get viewList;

  /// No description provided for @viewMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get viewMap;

  /// No description provided for @filtersTitle.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filtersTitle;

  /// No description provided for @locationOffBanner.
  ///
  /// In en, this message translates to:
  /// **'Turn on location to see the nearest food first and filter by distance.'**
  String get locationOffBanner;

  /// No description provided for @mapAttribution.
  ///
  /// In en, this message translates to:
  /// **'OpenStreetMap contributors'**
  String get mapAttribution;

  /// No description provided for @youAreHere.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get youAreHere;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @pinLabel.
  ///
  /// In en, this message translates to:
  /// **'Chosen location'**
  String get pinLabel;

  /// No description provided for @donationDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Donation'**
  String get donationDetailsTitle;

  /// No description provided for @donatedBy.
  ///
  /// In en, this message translates to:
  /// **'Donated by'**
  String get donatedBy;

  /// No description provided for @reviewsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{★ {rating} (1 review)} other{★ {rating} ({count} reviews)}}'**
  String reviewsSummary(int count, String rating);

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviews;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About this food'**
  String get aboutTitle;

  /// No description provided for @pickupWindow.
  ///
  /// In en, this message translates to:
  /// **'Pickup window'**
  String get pickupWindow;

  /// No description provided for @expiresLabel.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get expiresLabel;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes from the donor'**
  String get notesTitle;

  /// No description provided for @locationTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup location'**
  String get locationTitle;

  /// No description provided for @getDirections.
  ///
  /// In en, this message translates to:
  /// **'Get directions'**
  String get getDirections;

  /// No description provided for @reserveNow.
  ///
  /// In en, this message translates to:
  /// **'Reserve now'**
  String get reserveNow;

  /// No description provided for @postedLabel.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get postedLabel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get deleting;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this donation? This can\'t be undone.'**
  String get deleteConfirm;

  /// No description provided for @donationDeleted.
  ///
  /// In en, this message translates to:
  /// **'Donation deleted.'**
  String get donationDeleted;

  /// No description provided for @reservedCantChange.
  ///
  /// In en, this message translates to:
  /// **'It\'s reserved, so it can\'t be edited or deleted.'**
  String get reservedCantChange;

  /// No description provided for @mapsOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the maps app.'**
  String get mapsOpenFailed;

  /// No description provided for @photoOf.
  ///
  /// In en, this message translates to:
  /// **'Photo of {food}'**
  String photoOf(String food);

  /// No description provided for @myDonationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t posted any donations yet'**
  String get myDonationsEmptyTitle;

  /// No description provided for @myDonationsEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Have surplus food today? Post it and receivers nearby can reserve it.'**
  String get myDonationsEmptyText;

  /// No description provided for @postFirst.
  ///
  /// In en, this message translates to:
  /// **'Post your first donation'**
  String get postFirst;

  /// No description provided for @locationWhyTitle.
  ///
  /// In en, this message translates to:
  /// **'Use your location?'**
  String get locationWhyTitle;

  /// No description provided for @locationWhyText.
  ///
  /// In en, this message translates to:
  /// **'Food Rescue uses your location only on this phone: to show the nearest food first, and to place the pickup pin. You can always set the place on the map yourself.'**
  String get locationWhyText;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @locationDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location access is off for Food Rescue. You can turn it on in Settings.'**
  String get locationDeniedForever;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Your phone\'s location (GPS) is off. Turn it on and try again.'**
  String get locationServiceOff;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @reserveHint.
  ///
  /// In en, this message translates to:
  /// **'The donor will confirm, then you\'ll see their phone number.'**
  String get reserveHint;

  /// No description provided for @reservedToast.
  ///
  /// In en, this message translates to:
  /// **'Reserved! The donor will confirm, then you\'ll see their phone number.'**
  String get reservedToast;

  /// No description provided for @yourReservation.
  ///
  /// In en, this message translates to:
  /// **'Your reservation'**
  String get yourReservation;

  /// No description provided for @pendingText.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the donor to confirm. You\'ll get a notification.'**
  String get pendingText;

  /// No description provided for @confirmedText.
  ///
  /// In en, this message translates to:
  /// **'Confirmed! The donor\'s phone is on your Reservations page.'**
  String get confirmedText;

  /// No description provided for @completedText.
  ///
  /// In en, this message translates to:
  /// **'You picked this up. Thank you for rescuing food!'**
  String get completedText;

  /// No description provided for @cancelledText.
  ///
  /// In en, this message translates to:
  /// **'This reservation was cancelled.'**
  String get cancelledText;

  /// No description provided for @goToReservations.
  ///
  /// In en, this message translates to:
  /// **'Open in Reservations'**
  String get goToReservations;

  /// No description provided for @notReservable.
  ///
  /// In en, this message translates to:
  /// **'This donation is {status} and can\'t be reserved.'**
  String notReservable(String status);

  /// No description provided for @reservedBy.
  ///
  /// In en, this message translates to:
  /// **'Reserved by {name}'**
  String reservedBy(String name);

  /// No description provided for @manageInReservations.
  ///
  /// In en, this message translates to:
  /// **'Manage in Reservations'**
  String get manageInReservations;

  /// No description provided for @verifyToReserve.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email to reserve food.'**
  String get verifyToReserve;

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tabActive;

  /// No description provided for @tabPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get tabPast;

  /// No description provided for @reservationsReceiverIntro.
  ///
  /// In en, this message translates to:
  /// **'Food you reserved. The donor\'s phone appears once they confirm.'**
  String get reservationsReceiverIntro;

  /// No description provided for @reservationsDonorIntro.
  ///
  /// In en, this message translates to:
  /// **'People who reserved your donations. Confirm them, then mark them as picked up.'**
  String get reservationsDonorIntro;

  /// No description provided for @emptyActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'No active reservations'**
  String get emptyActiveTitle;

  /// No description provided for @emptyActiveReceiver.
  ///
  /// In en, this message translates to:
  /// **'Find food near you on the Browse page.'**
  String get emptyActiveReceiver;

  /// No description provided for @emptyActiveDonor.
  ///
  /// In en, this message translates to:
  /// **'When a receiver reserves one of your donations, it shows up here.'**
  String get emptyActiveDonor;

  /// No description provided for @emptyPastTitle.
  ///
  /// In en, this message translates to:
  /// **'No past reservations yet'**
  String get emptyPastTitle;

  /// No description provided for @emptyPastText.
  ///
  /// In en, this message translates to:
  /// **'Picked-up and cancelled reservations appear here.'**
  String get emptyPastText;

  /// No description provided for @reservationTitle.
  ///
  /// In en, this message translates to:
  /// **'Reservation'**
  String get reservationTitle;

  /// No description provided for @reservationNotFound.
  ///
  /// In en, this message translates to:
  /// **'This reservation doesn\'t exist, or it isn\'t yours.'**
  String get reservationNotFound;

  /// No description provided for @reservationStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get reservationStatusPending;

  /// No description provided for @reservationStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get reservationStatusConfirmed;

  /// No description provided for @reservationStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get reservationStatusCompleted;

  /// No description provided for @reservationStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get reservationStatusCancelled;

  /// No description provided for @stepReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get stepReserved;

  /// No description provided for @stepConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get stepConfirmed;

  /// No description provided for @stepPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Picked up'**
  String get stepPickedUp;

  /// No description provided for @stepCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get stepCancelled;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickup progress'**
  String get progressTitle;

  /// No description provided for @cancelledByDonor.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the donor'**
  String get cancelledByDonor;

  /// No description provided for @cancelledByReceiver.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the receiver'**
  String get cancelledByReceiver;

  /// No description provided for @cancelledByYou.
  ///
  /// In en, this message translates to:
  /// **'You cancelled it'**
  String get cancelledByYou;

  /// No description provided for @cancelledByAdmin.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the admins'**
  String get cancelledByAdmin;

  /// No description provided for @reservedOn.
  ///
  /// In en, this message translates to:
  /// **'Reserved {date}'**
  String reservedOn(String date);

  /// No description provided for @pickupLabel.
  ///
  /// In en, this message translates to:
  /// **'Pickup'**
  String get pickupLabel;

  /// No description provided for @phoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneTitle;

  /// No description provided for @phoneAfterConfirm.
  ///
  /// In en, this message translates to:
  /// **'Phone shown after confirmation'**
  String get phoneAfterConfirm;

  /// No description provided for @noPhoneOnFile.
  ///
  /// In en, this message translates to:
  /// **'No phone on file'**
  String get noPhoneOnFile;

  /// No description provided for @callPerson.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String callPerson(String name);

  /// No description provided for @callFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the phone app.'**
  String get callFailed;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark as picked up'**
  String get actionComplete;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel reservation'**
  String get actionCancel;

  /// No description provided for @cancelReservationTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this reservation?'**
  String get cancelReservationTitle;

  /// No description provided for @cancelReservationText.
  ///
  /// In en, this message translates to:
  /// **'{name} will be told. The food becomes available to others again.'**
  String cancelReservationText(String name);

  /// No description provided for @completeTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as picked up?'**
  String get completeTitle;

  /// No description provided for @completeText.
  ///
  /// In en, this message translates to:
  /// **'Do this only once {name} has picked up the food.'**
  String completeText(String name);

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @yesCancel.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel'**
  String get yesCancel;

  /// No description provided for @yesPickedUp.
  ///
  /// In en, this message translates to:
  /// **'Yes, picked up'**
  String get yesPickedUp;

  /// No description provided for @confirmedToast.
  ///
  /// In en, this message translates to:
  /// **'Confirmed. You can now see each other\'s phone numbers.'**
  String get confirmedToast;

  /// No description provided for @completedToast.
  ///
  /// In en, this message translates to:
  /// **'Marked as picked up. Thank you for rescuing food!'**
  String get completedToast;

  /// No description provided for @cancelledToast.
  ///
  /// In en, this message translates to:
  /// **'Reservation cancelled.'**
  String get cancelledToast;

  /// No description provided for @errorReservationTaken.
  ///
  /// In en, this message translates to:
  /// **'Sorry, someone else reserved this food first.'**
  String get errorReservationTaken;

  /// No description provided for @errorDonationExpired.
  ///
  /// In en, this message translates to:
  /// **'This donation has expired.'**
  String get errorDonationExpired;

  /// No description provided for @errorReservationTooSoon.
  ///
  /// In en, this message translates to:
  /// **'Please wait a minute before reserving again.'**
  String get errorReservationTooSoon;

  /// No description provided for @errorReservationChanged.
  ///
  /// In en, this message translates to:
  /// **'This reservation was just changed. Check it and try again.'**
  String get errorReservationChanged;

  /// No description provided for @errorReservationNotFound.
  ///
  /// In en, this message translates to:
  /// **'This reservation no longer exists.'**
  String get errorReservationNotFound;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyText.
  ///
  /// In en, this message translates to:
  /// **'We\'ll let you know when something happens with your reservations.'**
  String get notificationsEmptyText;

  /// No description provided for @unreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread} other{{count} unread}}'**
  String unreadCount(int count);

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get allCaughtUp;

  /// No description provided for @unreadLabel.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unreadLabel;

  /// No description provided for @unreadBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unread notification} other{{count} unread notifications}}'**
  String unreadBadge(int count);

  /// No description provided for @quantityOf.
  ///
  /// In en, this message translates to:
  /// **'{quantity} of {food}'**
  String quantityOf(String quantity, String food);

  /// No description provided for @notifReservationCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} reserved your {what}. Please confirm it.'**
  String notifReservationCreated(String name, String what);

  /// No description provided for @notifReservationConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{name} confirmed your reservation for {what}. You can now see their phone number.'**
  String notifReservationConfirmed(String name, String what);

  /// No description provided for @notifReservationCompleted.
  ///
  /// In en, this message translates to:
  /// **'{name} marked {what} as picked up. Thank you for rescuing food!'**
  String notifReservationCompleted(String name, String what);

  /// No description provided for @notifReservationCancelled.
  ///
  /// In en, this message translates to:
  /// **'{name} cancelled the reservation for {what}.'**
  String notifReservationCancelled(String name, String what);

  /// No description provided for @notifReviewReceived.
  ///
  /// In en, this message translates to:
  /// **'{name} rated you {rating} ★ for {what}.'**
  String notifReviewReceived(String name, String rating, String what);

  /// No description provided for @notifDonationRemoved.
  ///
  /// In en, this message translates to:
  /// **'An admin removed your donation: {what}.'**
  String notifDonationRemoved(String what);

  /// No description provided for @notifReservationRemoved.
  ///
  /// In en, this message translates to:
  /// **'An admin removed {what}, so your reservation was cancelled.'**
  String notifReservationRemoved(String what);

  /// No description provided for @notifDonationNearby.
  ///
  /// In en, this message translates to:
  /// **'New near you ({km} km): {what} from {name}.'**
  String notifDonationNearby(String km, String what, String name);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 min ago} other{{count} min ago}}'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hr ago} other{{count} hrs ago}}'**
  String hoursAgo(int count);

  /// No description provided for @starsOutOf5.
  ///
  /// In en, this message translates to:
  /// **'{rating} out of 5 stars'**
  String starsOutOf5(String rating);

  /// No description provided for @starsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star} other{{count} stars}}'**
  String starsCount(int count);

  /// No description provided for @reviewCountShort.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String reviewCountShort(int count);

  /// No description provided for @ratingBasedOn.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Based on 1 review} other{Based on {count} reviews}}'**
  String ratingBasedOn(int count);

  /// No description provided for @noRatingYet.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noRatingYet;

  /// No description provided for @rateDonorPrompt.
  ///
  /// In en, this message translates to:
  /// **'How was your pickup from {name}? Your rating helps other receivers.'**
  String rateDonorPrompt(String name);

  /// No description provided for @rateAction.
  ///
  /// In en, this message translates to:
  /// **'Rate the donor'**
  String get rateAction;

  /// No description provided for @youRated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You rated 1 star} other{You rated {count} stars}}'**
  String youRated(int count);

  /// No description provided for @theyRatedYou.
  ///
  /// In en, this message translates to:
  /// **'{name} rated you {count, plural, =1{1 star} other{{count} stars}}'**
  String theyRatedYou(String name, int count);

  /// No description provided for @rateTitle.
  ///
  /// In en, this message translates to:
  /// **'Rate {name}'**
  String rateTitle(String name);

  /// No description provided for @rateText.
  ///
  /// In en, this message translates to:
  /// **'You can rate each pickup once. Your name and rating are shown on the donor\'s profile.'**
  String get rateText;

  /// No description provided for @commentOptional.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get commentOptional;

  /// No description provided for @chooseStars.
  ///
  /// In en, this message translates to:
  /// **'Choose 1 to 5 stars.'**
  String get chooseStars;

  /// No description provided for @sendRating.
  ///
  /// In en, this message translates to:
  /// **'Send rating'**
  String get sendRating;

  /// No description provided for @ratingSaved.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your rating was saved.'**
  String get ratingSaved;

  /// No description provided for @reviewNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'You can rate only after the food is picked up.'**
  String get reviewNotCompleted;

  /// No description provided for @alreadyReviewed.
  ///
  /// In en, this message translates to:
  /// **'You already rated this pickup.'**
  String get alreadyReviewed;

  /// No description provided for @userStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get userStatusActive;

  /// No description provided for @userStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get userStatusSuspended;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String memberSince(String date);

  /// No description provided for @publicProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get publicProfileTitle;

  /// No description provided for @profileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This profile isn\'t available.'**
  String get profileUnavailable;

  /// No description provided for @availableNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get availableNowTitle;

  /// No description provided for @noAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'Nothing available from this donor right now.'**
  String get noAvailableNow;

  /// No description provided for @reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsTitle;

  /// No description provided for @noReviewsReceived.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get noReviewsReceived;

  /// No description provided for @reviewFor.
  ///
  /// In en, this message translates to:
  /// **'For: {food}'**
  String reviewFor(String food);

  /// No description provided for @viewPublicProfile.
  ///
  /// In en, this message translates to:
  /// **'View my public profile'**
  String get viewPublicProfile;

  /// No description provided for @cantBeChanged.
  ///
  /// In en, this message translates to:
  /// **'Can\'t be changed'**
  String get cantBeChanged;

  /// No description provided for @profileAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get profileAddress;

  /// No description provided for @locationSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on the map'**
  String get locationSaved;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get profileSaved;

  /// No description provided for @addressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get addressOptional;

  /// No description provided for @myLocationTitle.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocationTitle;

  /// No description provided for @myLocationText.
  ///
  /// In en, this message translates to:
  /// **'Optional. Used to show food near you. Only you can see it.'**
  String get myLocationText;

  /// No description provided for @removeLocation.
  ///
  /// In en, this message translates to:
  /// **'Remove location'**
  String get removeLocation;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordTitle;

  /// No description provided for @setPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a password'**
  String get setPasswordTitle;

  /// No description provided for @changePasswordText.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password, then the new one.'**
  String get changePasswordText;

  /// No description provided for @setPasswordText.
  ///
  /// In en, this message translates to:
  /// **'You signed in with Google. Set a password to also log in with your email.'**
  String get setPasswordText;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @repeatPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat the new password'**
  String get repeatPasswordLabel;

  /// No description provided for @samePassword.
  ///
  /// In en, this message translates to:
  /// **'The new password must be different from the current one.'**
  String get samePassword;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match.'**
  String get passwordsDontMatch;

  /// No description provided for @currentPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'The current password is wrong.'**
  String get currentPasswordWrong;

  /// No description provided for @errorRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For your safety, log out and log in again, then try again.'**
  String get errorRecentLogin;

  /// No description provided for @passwordAlreadySet.
  ///
  /// In en, this message translates to:
  /// **'This account already has a password.'**
  String get passwordAlreadySet;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get passwordChanged;

  /// No description provided for @passwordSet.
  ///
  /// In en, this message translates to:
  /// **'Password set. You can now log in with your email too.'**
  String get passwordSet;

  /// No description provided for @statActiveDonations.
  ///
  /// In en, this message translates to:
  /// **'Active donations'**
  String get statActiveDonations;

  /// No description provided for @statCompletedPickups.
  ///
  /// In en, this message translates to:
  /// **'Completed pickups'**
  String get statCompletedPickups;

  /// No description provided for @statWaitingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your confirmation'**
  String get statWaitingConfirm;

  /// No description provided for @statMyRating.
  ///
  /// In en, this message translates to:
  /// **'My rating'**
  String get statMyRating;

  /// No description provided for @statActiveReservations.
  ///
  /// In en, this message translates to:
  /// **'Active reservations'**
  String get statActiveReservations;

  /// No description provided for @statNearMe.
  ///
  /// In en, this message translates to:
  /// **'Available near me'**
  String get statNearMe;

  /// No description provided for @statAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get statAvailableNow;

  /// No description provided for @needsAction.
  ///
  /// In en, this message translates to:
  /// **'Needs your action'**
  String get needsAction;

  /// No description provided for @actionNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get actionNeededTitle;

  /// No description provided for @actionNeededText.
  ///
  /// In en, this message translates to:
  /// **'Confirm soon: the receiver sees your phone only after you confirm.'**
  String get actionNeededText;

  /// No description provided for @manageReservations.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manageReservations;

  /// No description provided for @nothingWaitingTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get nothingWaitingTitle;

  /// No description provided for @nothingWaitingText.
  ///
  /// In en, this message translates to:
  /// **'New reservations for your donations will appear here.'**
  String get nothingWaitingText;

  /// No description provided for @seeAllWaiting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{See all {count} waiting}}'**
  String seeAllWaiting(int count);

  /// No description provided for @firstDonationTitle.
  ///
  /// In en, this message translates to:
  /// **'Post your first donation'**
  String get firstDonationTitle;

  /// No description provided for @firstDonationText.
  ///
  /// In en, this message translates to:
  /// **'It takes a minute: what, how much, when and where. Receivers nearby can then reserve it.'**
  String get firstDonationText;

  /// No description provided for @myActiveReservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'My active reservations'**
  String get myActiveReservationsTitle;

  /// No description provided for @noActiveReservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'No active reservations'**
  String get noActiveReservationsTitle;

  /// No description provided for @noActiveReservationsText.
  ///
  /// In en, this message translates to:
  /// **'Reserve food from the list below or from the Browse page.'**
  String get noActiveReservationsText;

  /// No description provided for @nearestTitle.
  ///
  /// In en, this message translates to:
  /// **'Nearest to you'**
  String get nearestTitle;

  /// No description provided for @soonestTitle.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get soonestTitle;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @dashboardLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Share your location to see the nearest food first.'**
  String get dashboardLocationHint;

  /// No description provided for @navOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get navOverview;

  /// No description provided for @navUsers.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get navUsers;

  /// No description provided for @navAllDonations.
  ///
  /// In en, this message translates to:
  /// **'Donations'**
  String get navAllDonations;

  /// No description provided for @adminClaimMissing.
  ///
  /// In en, this message translates to:
  /// **'Your account isn\'t an admin on the server yet. Run the admin script, then log out and log in again.'**
  String get adminClaimMissing;

  /// No description provided for @adminUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Users'**
  String get adminUsersTitle;

  /// No description provided for @adminDonationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Donations'**
  String get adminDonationsTitle;

  /// No description provided for @adminUsersSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name, or type an email'**
  String get adminUsersSearch;

  /// No description provided for @allRoles.
  ///
  /// In en, this message translates to:
  /// **'All roles'**
  String get allRoles;

  /// No description provided for @allStatuses.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allStatuses;

  /// No description provided for @usersShown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 user} other{{count} users}}'**
  String usersShown(int count);

  /// No description provided for @donationsShown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 donation} other{{count} donations}}'**
  String donationsShown(int count);

  /// No description provided for @noUsersFound.
  ///
  /// In en, this message translates to:
  /// **'No users found'**
  String get noUsersFound;

  /// No description provided for @noDonationsFound.
  ///
  /// In en, this message translates to:
  /// **'No donations found'**
  String get noDonationsFound;

  /// No description provided for @emailSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Email search looks for the exact address.'**
  String get emailSearchHint;

  /// No description provided for @findByEmail.
  ///
  /// In en, this message translates to:
  /// **'Find by email'**
  String get findByEmail;

  /// No description provided for @thisIsYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get thisIsYou;

  /// No description provided for @suspendAction.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get suspendAction;

  /// No description provided for @activateAction.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activateAction;

  /// No description provided for @suspendTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspend {name}?'**
  String suspendTitle(String name);

  /// No description provided for @activateTitle.
  ///
  /// In en, this message translates to:
  /// **'Activate {name}?'**
  String activateTitle(String name);

  /// No description provided for @suspendText.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to post, reserve or change anything until you activate them again.'**
  String get suspendText;

  /// No description provided for @activateText.
  ///
  /// In en, this message translates to:
  /// **'They can use the app normally again.'**
  String get activateText;

  /// No description provided for @userSuspended.
  ///
  /// In en, this message translates to:
  /// **'{name} was suspended.'**
  String userSuspended(String name);

  /// No description provided for @userActivated.
  ///
  /// In en, this message translates to:
  /// **'{name} was activated.'**
  String userActivated(String name);

  /// No description provided for @cantSuspendSelf.
  ///
  /// In en, this message translates to:
  /// **'You can\'t suspend your own account.'**
  String get cantSuspendSelf;

  /// No description provided for @removeAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// No description provided for @removeDonationTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this donation?'**
  String get removeDonationTitle;

  /// No description provided for @removeDonationText.
  ///
  /// In en, this message translates to:
  /// **'It will be hidden from everyone, and {name} will be notified.'**
  String removeDonationText(String name);

  /// No description provided for @removeDonationReserved.
  ///
  /// In en, this message translates to:
  /// **'It is reserved: the reservation will be cancelled and the receiver notified.'**
  String get removeDonationReserved;

  /// No description provided for @donationRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Donation removed. The donor was notified.'**
  String get donationRemovedToast;

  /// No description provided for @donationAlreadyRemoved.
  ///
  /// In en, this message translates to:
  /// **'This donation was already removed.'**
  String get donationAlreadyRemoved;

  /// No description provided for @impactTitle.
  ///
  /// In en, this message translates to:
  /// **'Our impact'**
  String get impactTitle;

  /// No description provided for @impactIntro.
  ///
  /// In en, this message translates to:
  /// **'Every number here is counted from real activity in the app: no estimates.'**
  String get impactIntro;

  /// No description provided for @kpiCompletedPickups.
  ///
  /// In en, this message translates to:
  /// **'Completed pickups'**
  String get kpiCompletedPickups;

  /// No description provided for @kpiDonationsShared.
  ///
  /// In en, this message translates to:
  /// **'Donations shared'**
  String get kpiDonationsShared;

  /// No description provided for @kpiActiveDonors.
  ///
  /// In en, this message translates to:
  /// **'Active donors'**
  String get kpiActiveDonors;

  /// No description provided for @kpiActiveReceivers.
  ///
  /// In en, this message translates to:
  /// **'Active receivers'**
  String get kpiActiveReceivers;

  /// No description provided for @rescuedTitle.
  ///
  /// In en, this message translates to:
  /// **'Food rescued'**
  String get rescuedTitle;

  /// No description provided for @rescuedText.
  ///
  /// In en, this message translates to:
  /// **'Each unit is counted on its own: we never add kilos to meals.'**
  String get rescuedText;

  /// No description provided for @rescuedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No completed pickups yet.'**
  String get rescuedEmpty;

  /// No description provided for @pickupsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pickup} other{{count} pickups}}'**
  String pickupsCount(int count);

  /// No description provided for @foodTypesTitle.
  ///
  /// In en, this message translates to:
  /// **'Donations by food type'**
  String get foodTypesTitle;

  /// No description provided for @foodTypesSummary.
  ///
  /// In en, this message translates to:
  /// **'{food} is shared the most: {count} of {total} donations.'**
  String foodTypesSummary(String food, int count, int total);

  /// No description provided for @foodTypesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No donations shared yet.'**
  String get foodTypesEmpty;

  /// No description provided for @perDayTitle.
  ///
  /// In en, this message translates to:
  /// **'Pickups in the last {days} days'**
  String perDayTitle(int days);

  /// No description provided for @perDaySummary.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{1 pickup} other{{total} pickups}} in the last {days} days. Busiest day: {date} ({count}).'**
  String perDaySummary(int total, int days, String date, int count);

  /// No description provided for @perDayNone.
  ///
  /// In en, this message translates to:
  /// **'No pickups in the last {days} days yet.'**
  String perDayNone(int days);

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Where food was shared'**
  String get mapTitle;

  /// No description provided for @mapSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Donations were posted in 1 area.} other{Donations were posted in {count} areas.}} Each circle is an area of about 5 km, never an exact address.'**
  String mapSummary(int count);

  /// No description provided for @mapEmpty.
  ///
  /// In en, this message translates to:
  /// **'No donations posted yet.'**
  String get mapEmpty;

  /// No description provided for @impactFootnote.
  ///
  /// In en, this message translates to:
  /// **'Counted from real pickups and donations. No CO₂, money or meal estimates.'**
  String get impactFootnote;

  /// No description provided for @seeImpact.
  ///
  /// In en, this message translates to:
  /// **'See our impact'**
  String get seeImpact;

  /// No description provided for @seeImpactShort.
  ///
  /// In en, this message translates to:
  /// **'Impact'**
  String get seeImpactShort;

  /// No description provided for @impactCardText.
  ///
  /// In en, this message translates to:
  /// **'Pickups, food rescued and where it happens.'**
  String get impactCardText;

  /// No description provided for @heroPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'A bakery with fresh bread'**
  String get heroPhotoLabel;

  /// No description provided for @forDonorsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'For donors'**
  String get forDonorsEyebrow;

  /// No description provided for @forDonorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn surplus food into someone\'s meal'**
  String get forDonorsTitle;

  /// No description provided for @forDonorsText.
  ///
  /// In en, this message translates to:
  /// **'Bakeries, restaurants and shops post what is left in a minute, and choose when it can be picked up.'**
  String get forDonorsText;

  /// No description provided for @forReceiversEyebrow.
  ///
  /// In en, this message translates to:
  /// **'For receivers'**
  String get forReceiversEyebrow;

  /// No description provided for @forReceiversTitle.
  ///
  /// In en, this message translates to:
  /// **'Good food for your kitchen and community'**
  String get forReceiversTitle;

  /// No description provided for @forReceiversText.
  ///
  /// In en, this message translates to:
  /// **'Community kitchens and families see fresh food nearby and reserve it with dignity.'**
  String get forReceiversText;

  /// No description provided for @ctaTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to stop food waste?'**
  String get ctaTitle;

  /// No description provided for @ctaText.
  ///
  /// In en, this message translates to:
  /// **'Join the people sharing surplus food across Egypt.'**
  String get ctaText;

  /// No description provided for @photoCredits.
  ///
  /// In en, this message translates to:
  /// **'Photo credits'**
  String get photoCredits;

  /// No description provided for @creditsGenerated.
  ///
  /// In en, this message translates to:
  /// **'The bakery, chef and community kitchen photos were generated for Food Rescue. They do not show real people or places.'**
  String get creditsGenerated;

  /// No description provided for @creditsUnsplash.
  ///
  /// In en, this message translates to:
  /// **'The other photos are from Unsplash, free to use under the Unsplash License (resized).'**
  String get creditsUnsplash;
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
