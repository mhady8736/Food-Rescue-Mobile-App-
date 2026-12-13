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
  String get heroEyebrow => 'هدر أقل، وجبات أكثر';

  @override
  String get heroTitle => 'أنقذ الطعام. أطعم الناس.';

  @override
  String get logIn => 'تسجيل الدخول';

  @override
  String get joinNow => 'انضم الآن';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get continueAction => 'متابعة';

  @override
  String get orDivider => 'أو';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get backToHome => 'العودة إلى الرئيسية';

  @override
  String get useAnotherAccount => 'استخدام حساب آخر';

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
  String get splashError =>
      'تعذّر الاتصال. تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get passwordHint => '8 أحرف على الأقل';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get phoneLabel => 'رقم الهاتف (اختياري)';

  @override
  String get phoneHint => 'لا يظهر لأحد إلا بعد تأكيد الحجز';

  @override
  String get loginTitle => 'أهلًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لتواصل إنقاذ الطعام.';

  @override
  String get forgotLink => 'نسيت كلمة المرور؟';

  @override
  String get newHere => 'جديد هنا؟';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get registerTitle => 'أنشئ حسابك';

  @override
  String get registerSubtitle => 'لن يستغرق الأمر أكثر من دقيقة.';

  @override
  String get joinAs => 'أريد الانضمام بصفتي';

  @override
  String get donorTitle => 'متبرع';

  @override
  String get donorText => 'لديّ فائض طعام أريد مشاركته';

  @override
  String get receiverTitle => 'مستلم';

  @override
  String get receiverText => 'أجمع الطعام لمن يحتاجه';

  @override
  String get roleLockedNote => 'لا يمكن تغيير هذا الاختيار لاحقًا.';

  @override
  String get registerSubmit => 'إنشاء الحساب';

  @override
  String get haveAccount => 'لديك حساب بالفعل؟';

  @override
  String get completeProfileTitle => 'خطوة واحدة أخرى';

  @override
  String get completeProfileText => 'أخبرنا كيف ستستخدم إنقاذ الطعام.';

  @override
  String get verifyEyebrow => 'خطوة أخيرة';

  @override
  String get verifyTitle => 'أكّد بريدك الإلكتروني';

  @override
  String verifyText(String email) {
    return 'أرسلنا رابط تأكيد إلى $email. افتحه، ثم عُد واضغط «أكّدت بريدي».';
  }

  @override
  String get verifyWhy =>
      'تأكيد البريد يمنع الحسابات الوهمية، فيثق المتبرعون والمستلمون ببعضهم.';

  @override
  String get verifyCheck => 'أكّدت بريدي';

  @override
  String get verifyResend => 'إعادة إرسال الرابط';

  @override
  String verifyResendIn(int seconds) {
    return 'إعادة الإرسال بعد $seconds ث';
  }

  @override
  String get verifySent =>
      'رابط جديد في الطريق إليك. تحقق من بريدك (ومجلد الرسائل غير المرغوب فيها).';

  @override
  String get verifyNotYet =>
      'لم يتم تأكيد بريدك بعد. افتح الرابط الموجود في الرسالة، ثم حاول مرة أخرى.';

  @override
  String get forgotTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get forgotSubtitle =>
      'أدخل البريد الإلكتروني لحسابك، وسنرسل لك رابطًا لاختيار كلمة مرور جديدة.';

  @override
  String get forgotSubmit => 'إرسال الرابط';

  @override
  String forgotSentText(String email) {
    return 'إذا كان هناك حساب مسجّل بالبريد $email، فقد أرسلنا إليه رابطًا. تحقق من بريدك (ومجلد الرسائل غير المرغوب فيها).';
  }

  @override
  String get forgotBack => 'العودة لتسجيل الدخول';

  @override
  String get suspendedTitle => 'تم إيقاف حسابك';

  @override
  String get suspendedText =>
      'لا يمكنك استخدام إنقاذ الطعام بهذا الحساب حاليًا. إذا كنت ترى أن هذا خطأ، تواصل مع فريق إنقاذ الطعام.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navMyDonations => 'تبرعاتي';

  @override
  String get navBrowse => 'تصفح';

  @override
  String get navReservations => 'الحجوزات';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get navProfile => 'حسابي';

  @override
  String homeHello(String name) {
    return 'أهلًا، $name';
  }

  @override
  String get homeDonorText =>
      'لديك فائض طعام اليوم؟ انشره، ويستطيع مستلم قريب منك حجزه.';

  @override
  String get homeReceiverText => 'اعثر على طعام بالقرب منك واحجزه بضغطة واحدة.';

  @override
  String get homeAdminText => 'ستُضاف أدوات الإدارة في خطوة لاحقة.';

  @override
  String get addDonation => 'أضف تبرعًا';

  @override
  String get browseFood => 'تصفح الطعام';

  @override
  String get myDonationsTitle => 'تبرعاتي';

  @override
  String get reservationsTitle => 'الحجوزات';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get profileTitle => 'ملفك الشخصي';

  @override
  String get comingSoonTitle => 'قريبًا في الخطوة التالية';

  @override
  String get comingSoonText =>
      'نعمل على هذه الصفحة الآن، وستكون جاهزة في إحدى الخطوات القادمة.';

  @override
  String get profileName => 'الاسم';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get profileRole => 'نوع الحساب';

  @override
  String get profilePhone => 'الهاتف';

  @override
  String get profileNoPhone => 'غير مُضاف';

  @override
  String get profileRoleNote =>
      'لا يمكن تغيير البريد الإلكتروني أو نوع الحساب.';

  @override
  String get emailConfirmed => 'البريد مؤكَّد';

  @override
  String get roleDonor => 'متبرع';

  @override
  String get roleReceiver => 'مستلم';

  @override
  String get roleAdmin => 'مدير';

  @override
  String get errorInvalidCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorEmailTaken =>
      'يوجد حساب بهذا البريد الإلكتروني بالفعل. جرّب تسجيل الدخول.';

  @override
  String get errorWeakPassword =>
      'كلمة المرور ضعيفة. استخدم 8 أحرف على الأقل تجمع بين الحروف والأرقام.';

  @override
  String get errorNoInternet =>
      'لا يوجد اتصال بالإنترنت. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get errorTooManyRequests =>
      'محاولات كثيرة جدًا. انتظر بضع دقائق ثم حاول مرة أخرى.';

  @override
  String get errorAccountDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get errorMethodDisabled => 'طريقة تسجيل الدخول هذه غير مفعّلة بعد.';

  @override
  String get errorGoogleNotConfigured =>
      'تسجيل الدخول باستخدام Google غير مُعدّ لهذا التطبيق بعد.';

  @override
  String get errorGoogleFailed =>
      'تعذّر تسجيل الدخول باستخدام Google. حاول مرة أخرى.';

  @override
  String get errorForbidden => 'ليست لديك صلاحية للقيام بذلك.';

  @override
  String get errorGeneric => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get nameRequired => 'الاسم مطلوب.';

  @override
  String get nameMin => 'يجب ألا يقل الاسم عن حرفين.';

  @override
  String get nameMax => 'الاسم طويل جدًا.';

  @override
  String get emailRequired => 'البريد الإلكتروني مطلوب.';

  @override
  String get emailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get passwordRequired => 'كلمة المرور مطلوبة.';

  @override
  String get passwordMin => 'يجب ألا تقل كلمة المرور عن 8 أحرف.';

  @override
  String get passwordMax => 'كلمة المرور طويلة جدًا.';

  @override
  String get phoneMax => 'رقم الهاتف طويل جدًا.';

  @override
  String get phoneInvalid => 'استخدم الأرقام فقط (يمكنك البدء بعلامة +).';

  @override
  String get roleRequired => 'اختر متبرع أو مستلم.';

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
}
