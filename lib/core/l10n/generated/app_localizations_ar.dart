// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'إنقاذ الطعام';

  @override
  String get appTagline =>
      'نوصل فائض الطعام إلى من يحتاجه، حتى يقل الطعام المهدَر.';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageSwitchTooltip => 'Switch to English';

  @override
  String get previewBanner => 'معاينة مؤقتة للتصميم';

  @override
  String get heroEyebrow => 'هدر أقل، وجبات أكثر';

  @override
  String get heroTitle => 'أنقذ الطعام. أطعم الناس.';

  @override
  String get browseCta => 'تصفح الطعام المتاح';

  @override
  String get joinCta => 'انضم إلى الحركة';

  @override
  String get impactCta => 'شاهد أثرنا';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get reserveNow => 'احجز الآن';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get searchPlaceholder => 'ابحث عن طعام أو منطقة…';

  @override
  String get sectionButtons => 'الأزرار';

  @override
  String get sectionInputs => 'حقل الإدخال';

  @override
  String get sectionCards => 'البطاقات';

  @override
  String get sectionBadges => 'الشارات';

  @override
  String get sectionColors => 'ألوان الهوية';

  @override
  String get availableTitle => 'طعام يمكنك حجزه الآن';

  @override
  String get howTitle => 'كيف يعمل؟';

  @override
  String stepLabel(int n) {
    return 'الخطوة $n';
  }

  @override
  String get step1Title => 'انشر الطعام الفائض';

  @override
  String get step1Text => 'يضيف المتبرع ما لديه وكميته وموعد استلامه.';

  @override
  String get step2Title => 'احجزه بالقرب منك';

  @override
  String get step2Text => 'يرى المستلمون أقرب طعام إليهم ويحجزونه بضغطة واحدة.';

  @override
  String get step3Title => 'استلمه';

  @override
  String get step3Text =>
      'يؤكد المتبرع الحجز، فيرى كل منكما رقم هاتف الآخر، ويُستلم الطعام.';

  @override
  String get sampleDonationTitle => 'خبز ساوردو وبلدي طازج';

  @override
  String get sampleDonorName => 'مطبخ الأمل المجتمعي';

  @override
  String get donorLabel => 'المتبرع';

  @override
  String get districtZamalek => 'الزمالك';

  @override
  String kmAway(String km) {
    return '$km كم';
  }

  @override
  String portionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حصة',
      many: '$count حصةً',
      few: '$count حصص',
      two: 'حصتان',
      one: 'حصة واحدة',
    );
    return '$_temp0';
  }

  @override
  String expiresInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ينتهي خلال $count ساعة',
      few: 'ينتهي خلال $count ساعات',
      two: 'ينتهي خلال ساعتين',
      one: 'ينتهي خلال ساعة',
    );
    return '$_temp0';
  }

  @override
  String get statusAvailable => 'متاح';

  @override
  String get statusReserved => 'محجوز';

  @override
  String get statusExpired => 'منتهي الصلاحية';

  @override
  String get foodTypeBakery => 'مخبوزات وخبز';

  @override
  String get foodTypeCookedMeals => 'وجبات مطبوخة';

  @override
  String get foodTypeFruitsVegetables => 'فواكه وخضروات';

  @override
  String get colorPrimary => 'الأساسي';

  @override
  String get colorForest => 'الغابة';

  @override
  String get colorAccent => 'الكهرماني';

  @override
  String get colorMint => 'النعناعي';

  @override
  String get colorCream => 'الكريمي';

  @override
  String get colorSurface => 'السطح';

  @override
  String get colorDanger => 'الخطر';
}
