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
  String get previewBanner => 'Temporary design preview';

  @override
  String get heroEyebrow => 'Less waste, more meals';

  @override
  String get heroTitle => 'Rescue food. Feed people.';

  @override
  String get browseCta => 'Browse available food';

  @override
  String get joinCta => 'Join the movement';

  @override
  String get impactCta => 'See our impact';

  @override
  String get logIn => 'Log in';

  @override
  String get reserveNow => 'Reserve now';

  @override
  String get viewDetails => 'View details';

  @override
  String get searchPlaceholder => 'Search food or areas…';

  @override
  String get sectionButtons => 'Buttons';

  @override
  String get sectionInputs => 'Text field';

  @override
  String get sectionCards => 'Cards';

  @override
  String get sectionBadges => 'Badges';

  @override
  String get sectionColors => 'Brand colors';

  @override
  String get availableTitle => 'Food you can reserve right now';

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
  String get sampleDonationTitle => 'Fresh sourdough & baladi bread';

  @override
  String get sampleDonorName => 'Community Hope Kitchen';

  @override
  String get donorLabel => 'Donor';

  @override
  String get districtZamalek => 'Zamalek';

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

  @override
  String get colorPrimary => 'Primary';

  @override
  String get colorForest => 'Forest';

  @override
  String get colorAccent => 'Accent';

  @override
  String get colorMint => 'Mint';

  @override
  String get colorCream => 'Cream';

  @override
  String get colorSurface => 'Surface';

  @override
  String get colorDanger => 'Danger';
}
