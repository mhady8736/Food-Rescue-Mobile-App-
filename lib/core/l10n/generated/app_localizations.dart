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

  /// Shown at the top of the temporary home screen. Not from the website.
  ///
  /// In en, this message translates to:
  /// **'Temporary design preview'**
  String get previewBanner;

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

  /// No description provided for @browseCta.
  ///
  /// In en, this message translates to:
  /// **'Browse available food'**
  String get browseCta;

  /// No description provided for @joinCta.
  ///
  /// In en, this message translates to:
  /// **'Join the movement'**
  String get joinCta;

  /// No description provided for @impactCta.
  ///
  /// In en, this message translates to:
  /// **'See our impact'**
  String get impactCta;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get logIn;

  /// No description provided for @reserveNow.
  ///
  /// In en, this message translates to:
  /// **'Reserve now'**
  String get reserveNow;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @searchPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Search food or areas…'**
  String get searchPlaceholder;

  /// No description provided for @sectionButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get sectionButtons;

  /// No description provided for @sectionInputs.
  ///
  /// In en, this message translates to:
  /// **'Text field'**
  String get sectionInputs;

  /// No description provided for @sectionCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get sectionCards;

  /// No description provided for @sectionBadges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get sectionBadges;

  /// No description provided for @sectionColors.
  ///
  /// In en, this message translates to:
  /// **'Brand colors'**
  String get sectionColors;

  /// No description provided for @availableTitle.
  ///
  /// In en, this message translates to:
  /// **'Food you can reserve right now'**
  String get availableTitle;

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

  /// Sample data for the preview card (from the design mockups).
  ///
  /// In en, this message translates to:
  /// **'Fresh sourdough & baladi bread'**
  String get sampleDonationTitle;

  /// No description provided for @sampleDonorName.
  ///
  /// In en, this message translates to:
  /// **'Community Hope Kitchen'**
  String get sampleDonorName;

  /// No description provided for @donorLabel.
  ///
  /// In en, this message translates to:
  /// **'Donor'**
  String get donorLabel;

  /// No description provided for @districtZamalek.
  ///
  /// In en, this message translates to:
  /// **'Zamalek'**
  String get districtZamalek;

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

  /// No description provided for @colorPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get colorPrimary;

  /// No description provided for @colorForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get colorForest;

  /// No description provided for @colorAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get colorAccent;

  /// No description provided for @colorMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get colorMint;

  /// No description provided for @colorCream.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get colorCream;

  /// No description provided for @colorSurface.
  ///
  /// In en, this message translates to:
  /// **'Surface'**
  String get colorSurface;

  /// No description provided for @colorDanger.
  ///
  /// In en, this message translates to:
  /// **'Danger'**
  String get colorDanger;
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
