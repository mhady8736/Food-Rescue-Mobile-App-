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
  String get homeAdminText =>
      'أعداد المستخدمين والتبرعات والحجوزات. أدِرها من التبويبات بالأسفل.';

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
  String get foodTypeCookedMeals => 'وجبات مطبوخة';

  @override
  String get foodTypeBakery => 'مخبوزات وخبز';

  @override
  String get foodTypeFruitsVegetables => 'فواكه وخضروات';

  @override
  String get foodTypeDairy => 'ألبان';

  @override
  String get foodTypeMeatPoultry => 'لحوم ودواجن';

  @override
  String get foodTypeCannedGoods => 'معلبات';

  @override
  String get foodTypeDryGoods => 'بقالة جافة (أرز، مكرونة…)';

  @override
  String get foodTypeBeverages => 'مشروبات';

  @override
  String get foodTypeOther => 'أخرى';

  @override
  String unitMeals(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'وجبة',
      many: 'وجبةً',
      few: 'وجبات',
      one: 'وجبة',
    );
    return '$_temp0';
  }

  @override
  String unitPortions(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حصة',
      many: 'حصةً',
      few: 'حصص',
      one: 'حصة',
    );
    return '$_temp0';
  }

  @override
  String unitKg(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كجم',
    );
    return '$_temp0';
  }

  @override
  String unitPieces(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قطعة',
      many: 'قطعةً',
      few: 'قطع',
      one: 'قطعة',
    );
    return '$_temp0';
  }

  @override
  String unitBoxes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صندوق',
      many: 'صندوقًا',
      few: 'صناديق',
      one: 'صندوق',
    );
    return '$_temp0';
  }

  @override
  String unitBags(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كيس',
      many: 'كيسًا',
      few: 'أكياس',
      one: 'كيس',
    );
    return '$_temp0';
  }

  @override
  String unitLiters(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لتر',
      many: 'لترًا',
      few: 'لترات',
      one: 'لتر',
    );
    return '$_temp0';
  }

  @override
  String get statusAvailable => 'متاح';

  @override
  String get statusReserved => 'محجوز';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusExpired => 'منتهي الصلاحية';

  @override
  String get statusRemoved => 'محذوف بواسطة الإدارة';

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
  String expiresInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ينتهي خلال $count يومًا',
      few: 'ينتهي خلال $count أيام',
      two: 'ينتهي خلال يومين',
      one: 'ينتهي خلال يوم',
    );
    return '$_temp0';
  }

  @override
  String get expiresSoon => 'ينتهي خلال أقل من ساعة';

  @override
  String get timeExpired => 'انتهت صلاحيته';

  @override
  String kmAway(String km) {
    return '$km كم';
  }

  @override
  String metersAway(int m) {
    return '$m م';
  }

  @override
  String get donationNewTitle => 'إضافة تبرع';

  @override
  String get donationNewSubtitle =>
      'أخبر المستلمين بما لديك ومتى يمكنهم استلامه.';

  @override
  String get donationEditTitle => 'تعديل التبرع';

  @override
  String get fieldFoodType => 'نوع الطعام';

  @override
  String get fieldDescription => 'الوصف';

  @override
  String get descriptionPlaceholder =>
      'ما هو الطعام، وكيف هو مُغلَّف، وأي شيء يجب أن يعرفه المستلم؟';

  @override
  String get sectionAmount => 'ما الكمية؟';

  @override
  String get fieldQuantity => 'الكمية';

  @override
  String get fieldUnit => 'الوحدة';

  @override
  String get sectionWhen => 'متى';

  @override
  String get pickupFrom => 'الاستلام من';

  @override
  String get pickupUntil => 'الاستلام حتى';

  @override
  String get expiresAt => 'تنتهي صلاحية الطعام في';

  @override
  String get timeHint =>
      'يجب أن ينتهي وقت الاستلام قبل انتهاء صلاحية الطعام (أو معه).';

  @override
  String get chooseDateTime => 'اختر التاريخ والوقت';

  @override
  String get sectionWhere => 'أين';

  @override
  String get pickupAddress => 'عنوان الاستلام';

  @override
  String get useMyLocation => 'استخدم موقعي الحالي';

  @override
  String get gettingLocation => 'جارٍ تحديد موقعك…';

  @override
  String get locationAdded => 'تمت إضافة الموقع.';

  @override
  String get locationFailed =>
      'تعذّر تحديد موقعك. حدّد المكان بالدبوس على الخريطة.';

  @override
  String get locationRequired =>
      'أضف موقع الاستلام: استخدم الزر أو اضغط على الخريطة.';

  @override
  String get mapPickHint =>
      'اضغط على الخريطة لتحديد الموقع، أو اسحب الدبوس لتحريكه.';

  @override
  String get sectionPhoto => 'الصورة (اختيارية)';

  @override
  String get photoHint =>
      'صورة واحدة بحد أقصى 5 ميجابايت. نصغّرها ونحذف بيانات الموقع منها قبل الرفع.';

  @override
  String get takePhoto => 'الكاميرا';

  @override
  String get chooseFromGallery => 'المعرض';

  @override
  String get replacePhoto => 'تغيير الصورة';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get keepPhoto => 'الإبقاء على الصورة';

  @override
  String get noPhoto => 'لا توجد صورة بعد';

  @override
  String get photoWillBeRemoved => 'ستُزال الصورة عند الحفظ.';

  @override
  String get preparingPhoto => 'جارٍ تجهيز الصورة…';

  @override
  String uploadingPhoto(int percent) {
    return 'جارٍ رفع الصورة… $percent٪';
  }

  @override
  String get fieldNotes => 'ملاحظات للمستلم (اختيارية)';

  @override
  String get notesPlaceholder => 'مثال: اسأل عن أحمد عند الباب الخلفي.';

  @override
  String get publishDonation => 'نشر التبرع';

  @override
  String get saveChanges => 'حفظ التعديلات';

  @override
  String get saving => 'جارٍ الحفظ…';

  @override
  String get fixFields => 'من فضلك صحّح الحقول المحددة.';

  @override
  String get donationPublished => 'تم نشر التبرع.';

  @override
  String get changesSaved => 'تم حفظ التعديلات.';

  @override
  String notEditable(String status) {
    return 'هذا التبرع $status ولم يعد ممكنًا تعديله.';
  }

  @override
  String get onlyOwner => 'لا يعدّل هذا التبرع إلا المتبرع الذي نشره.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get foodTypeInvalid => 'اختر نوع طعام من القائمة.';

  @override
  String get descriptionRequired => 'الوصف مطلوب.';

  @override
  String get descriptionMin => 'يجب ألا يقل الوصف عن 3 أحرف.';

  @override
  String get descriptionMax => 'الوصف طويل جدًا (الحد الأقصى 1000 حرف).';

  @override
  String get quantityNumber => 'الكمية يجب أن تكون رقمًا.';

  @override
  String get quantityPositive => 'الكمية يجب أن تكون أكبر من صفر.';

  @override
  String get quantityMax => 'الكمية كبيرة جدًا.';

  @override
  String get unitInvalid => 'اختر وحدة من القائمة.';

  @override
  String get addressRequired => 'العنوان مطلوب.';

  @override
  String get addressMax => 'العنوان طويل جدًا.';

  @override
  String get notesMax => 'الملاحظات طويلة جدًا (الحد الأقصى 500 حرف).';

  @override
  String get dateTimeRequired => 'اختر التاريخ والوقت.';

  @override
  String get expiryFuture => 'وقت انتهاء الصلاحية يجب أن يكون في المستقبل.';

  @override
  String get pickupEndAfterStart => 'نهاية الاستلام يجب أن تكون بعد بدايته.';

  @override
  String get pickupBeforeExpiry =>
      'يجب أن ينتهي الاستلام قبل انتهاء صلاحية الطعام (أو معه).';

  @override
  String photoTooBig(int mb) {
    return 'الصورة كبيرة جدًا. الحد الأقصى $mb ميجابايت.';
  }

  @override
  String get photoWrongType => 'يمكن استخدام صور JPG وPNG وWEBP فقط.';

  @override
  String get photoUploadFailed => 'تعذّر رفع الصورة. حاول مرة أخرى.';

  @override
  String get photoUnreadable => 'تعذّرت قراءة هذا الملف كصورة. جرّب صورة أخرى.';

  @override
  String get photoPickFailed => 'تعذّر فتح الكاميرا أو المعرض. حاول مرة أخرى.';

  @override
  String get cameraDenied =>
      'الوصول إلى الكاميرا متوقف لتطبيق Food Rescue. يمكنك تفعيله من الإعدادات، أو اختيار صورة من المعرض.';

  @override
  String photoNotSaved(String error) {
    return 'تم حفظ باقي التغييرات، لكن الصورة لم تُحفظ: $error';
  }

  @override
  String get errorDonationNotFound => 'التبرع غير موجود.';

  @override
  String get errorDonationChanged =>
      'تغيّر هذا التبرع للتو. حدّث الصفحة وحاول مرة أخرى.';

  @override
  String get errorReservedNoDelete => 'هذا التبرع محجوز ولا يمكن حذفه.';

  @override
  String get browseSubtitle => 'فائض طعام قريب منك وجاهز للاستلام.';

  @override
  String get searchPlaceholder => 'ابحث في نوع الطعام أو الوصف أو المنطقة…';

  @override
  String get allFoodTypes => 'كل أنواع الطعام';

  @override
  String get maxDistanceLabel => 'أقصى مسافة';

  @override
  String get anyDistance => 'أي مسافة';

  @override
  String withinKm(int km) {
    return 'في حدود $km كم';
  }

  @override
  String get sortedByDistance => 'مرتبة حسب المسافة منك';

  @override
  String get sortedBySoonest => 'الترتيب: الأقرب انتهاءً';

  @override
  String browseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تبرعًا متاحًا',
      few: '$count تبرعات متاحة',
      two: 'تبرعان متاحان',
      one: 'تبرع واحد متاح',
      zero: 'لا توجد تبرعات متاحة',
    );
    return '$_temp0';
  }

  @override
  String get emptyTitle => 'لا يوجد طعام متاح الآن';

  @override
  String get emptyText => 'عُد قريبًا، فالتبرعات الجديدة تُنشر كل يوم.';

  @override
  String get emptyFilteredTitle => 'لا يوجد طعام يطابق بحثك';

  @override
  String get emptyFilteredText =>
      'جرّب نوع طعام آخر أو مسافة أكبر، أو امسح البحث.';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get viewList => 'قائمة';

  @override
  String get viewMap => 'خريطة';

  @override
  String get filtersTitle => 'الفلاتر';

  @override
  String get locationOffBanner =>
      'فعّل الموقع لترى أقرب طعام أولًا وتفلتر حسب المسافة.';

  @override
  String get mapAttribution => 'مساهمو OpenStreetMap';

  @override
  String get youAreHere => 'أنت هنا';

  @override
  String get viewDetails => 'عرض التفاصيل';

  @override
  String get pinLabel => 'الموقع المختار';

  @override
  String get donationDetailsTitle => 'التبرع';

  @override
  String get donatedBy => 'تبرّع به';

  @override
  String reviewsSummary(int count, String rating) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '★ $rating ($count تقييمًا)',
      few: '★ $rating ($count تقييمات)',
      two: '★ $rating (تقييمان)',
      one: '★ $rating (تقييم واحد)',
    );
    return '$_temp0';
  }

  @override
  String get noReviews => 'لا توجد تقييمات بعد';

  @override
  String get aboutTitle => 'عن هذا الطعام';

  @override
  String get pickupWindow => 'وقت الاستلام';

  @override
  String get expiresLabel => 'تنتهي الصلاحية';

  @override
  String get addressLabel => 'العنوان';

  @override
  String get notesTitle => 'ملاحظات من المتبرع';

  @override
  String get locationTitle => 'مكان الاستلام';

  @override
  String get getDirections => 'الاتجاهات';

  @override
  String get reserveNow => 'احجز الآن';

  @override
  String get postedLabel => 'تاريخ النشر';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get deleting => 'جارٍ الحذف…';

  @override
  String get deleteConfirm => 'حذف هذا التبرع؟ لا يمكن التراجع عن ذلك.';

  @override
  String get donationDeleted => 'تم حذف التبرع.';

  @override
  String get reservedCantChange => 'التبرع محجوز، لذلك لا يمكن تعديله أو حذفه.';

  @override
  String get mapsOpenFailed => 'تعذّر فتح تطبيق الخرائط.';

  @override
  String photoOf(String food) {
    return 'صورة $food';
  }

  @override
  String get myDonationsEmptyTitle => 'لم تنشر أي تبرعات بعد';

  @override
  String get myDonationsEmptyText =>
      'هل لديك فائض طعام اليوم؟ انشره ليتمكن المستلمون القريبون من حجزه.';

  @override
  String get postFirst => 'انشر أول تبرع لك';

  @override
  String get locationWhyTitle => 'استخدام موقعك؟';

  @override
  String get locationWhyText =>
      'يستخدم Food Rescue موقعك على هذا الهاتف فقط: ليعرض أقرب طعام أولًا، وليحدد مكان الاستلام على الخريطة. ويمكنك دائمًا تحديد المكان على الخريطة بنفسك.';

  @override
  String get allow => 'سماح';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get locationDeniedForever =>
      'الوصول إلى الموقع متوقف لتطبيق Food Rescue. يمكنك تفعيله من الإعدادات.';

  @override
  String get locationServiceOff =>
      'خدمة الموقع (GPS) في هاتفك متوقفة. شغّلها وحاول مرة أخرى.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get reserveHint => 'سيؤكد المتبرع الحجز، وبعدها سترى رقم هاتفه.';

  @override
  String get reservedToast => 'تم الحجز! سيؤكد المتبرع، وبعدها سترى رقم هاتفه.';

  @override
  String get yourReservation => 'حجزك';

  @override
  String get pendingText => 'في انتظار تأكيد المتبرع. سيصلك إشعار.';

  @override
  String get confirmedText =>
      'تم التأكيد! رقم هاتف المتبرع موجود في صفحة الحجوزات.';

  @override
  String get completedText =>
      'لقد استلمت هذا الطعام. شكرًا لك على إنقاذ الطعام!';

  @override
  String get cancelledText => 'أُلغي هذا الحجز.';

  @override
  String get goToReservations => 'افتح في الحجوزات';

  @override
  String notReservable(String status) {
    return 'هذا التبرع $status ولا يمكن حجزه.';
  }

  @override
  String reservedBy(String name) {
    return 'حجزه $name';
  }

  @override
  String get manageInReservations => 'إدارة في الحجوزات';

  @override
  String get verifyToReserve => 'أكّد بريدك الإلكتروني لتتمكن من الحجز.';

  @override
  String get tabActive => 'الحالية';

  @override
  String get tabPast => 'السابقة';

  @override
  String get reservationsReceiverIntro =>
      'الطعام الذي حجزته. يظهر رقم هاتف المتبرع بعد تأكيده.';

  @override
  String get reservationsDonorIntro =>
      'الأشخاص الذين حجزوا تبرعاتك. أكّد حجوزاتهم، ثم سجّل استلامها.';

  @override
  String get emptyActiveTitle => 'لا توجد حجوزات حالية';

  @override
  String get emptyActiveReceiver => 'ابحث عن طعام بالقرب منك في صفحة التصفح.';

  @override
  String get emptyActiveDonor => 'عندما يحجز مستلمٌ أحد تبرعاتك، سيظهر هنا.';

  @override
  String get emptyPastTitle => 'لا توجد حجوزات سابقة بعد';

  @override
  String get emptyPastText => 'تظهر هنا الحجوزات التي تم استلامها أو إلغاؤها.';

  @override
  String get reservationTitle => 'الحجز';

  @override
  String get reservationNotFound => 'هذا الحجز غير موجود، أو ليس لك.';

  @override
  String get reservationStatusPending => 'بانتظار التأكيد';

  @override
  String get reservationStatusConfirmed => 'مؤكد';

  @override
  String get reservationStatusCompleted => 'تم الاستلام';

  @override
  String get reservationStatusCancelled => 'ملغى';

  @override
  String get stepReserved => 'تم الحجز';

  @override
  String get stepConfirmed => 'تم التأكيد';

  @override
  String get stepPickedUp => 'تم الاستلام';

  @override
  String get stepCancelled => 'أُلغي';

  @override
  String get progressTitle => 'مراحل الاستلام';

  @override
  String get cancelledByDonor => 'ألغاه المتبرع';

  @override
  String get cancelledByReceiver => 'ألغاه المستلم';

  @override
  String get cancelledByYou => 'ألغيته أنت';

  @override
  String get cancelledByAdmin => 'ألغته الإدارة';

  @override
  String reservedOn(String date) {
    return 'تم الحجز $date';
  }

  @override
  String get pickupLabel => 'الاستلام';

  @override
  String get phoneTitle => 'الهاتف';

  @override
  String get phoneAfterConfirm => 'يظهر رقم الهاتف بعد التأكيد';

  @override
  String get noPhoneOnFile => 'لا يوجد رقم هاتف مسجّل';

  @override
  String callPerson(String name) {
    return 'اتصل بـ $name';
  }

  @override
  String get callFailed => 'تعذّر فتح تطبيق الهاتف.';

  @override
  String get actionConfirm => 'تأكيد';

  @override
  String get actionComplete => 'تم الاستلام';

  @override
  String get actionCancel => 'إلغاء الحجز';

  @override
  String get cancelReservationTitle => 'إلغاء هذا الحجز؟';

  @override
  String cancelReservationText(String name) {
    return 'سيصل إشعار إلى $name. وسيصبح الطعام متاحًا للآخرين مرة أخرى.';
  }

  @override
  String get completeTitle => 'تسجيل الاستلام؟';

  @override
  String completeText(String name) {
    return 'سجّل الاستلام فقط بعد أن يستلم $name الطعام.';
  }

  @override
  String get keepIt => 'الإبقاء عليه';

  @override
  String get yesCancel => 'نعم، إلغاء';

  @override
  String get yesPickedUp => 'نعم، تم الاستلام';

  @override
  String get confirmedToast => 'تم التأكيد. يمكنكما الآن رؤية رقمي هاتفيكما.';

  @override
  String get completedToast => 'تم تسجيل الاستلام. شكرًا لك على إنقاذ الطعام!';

  @override
  String get cancelledToast => 'أُلغي الحجز.';

  @override
  String get errorReservationTaken => 'عذرًا، حجز شخص آخر هذا الطعام قبلك.';

  @override
  String get errorDonationExpired => 'انتهت صلاحية هذا التبرع.';

  @override
  String get errorReservationTooSoon =>
      'من فضلك انتظر دقيقة قبل أن تحجز مرة أخرى.';

  @override
  String get errorReservationChanged =>
      'تغيّر هذا الحجز للتو. راجعه وحاول مرة أخرى.';

  @override
  String get errorReservationNotFound => 'هذا الحجز لم يعد موجودًا.';

  @override
  String get markAllRead => 'تعليم الكل كمقروء';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات بعد';

  @override
  String get notificationsEmptyText => 'سنخبرك عندما يحدث شيء جديد في حجوزاتك.';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count غير مقروءة',
    );
    return '$_temp0';
  }

  @override
  String get allCaughtUp => 'لا يوجد جديد';

  @override
  String get unreadLabel => 'غير مقروء';

  @override
  String unreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إشعارًا غير مقروء',
      few: '$count إشعارات غير مقروءة',
      two: 'إشعاران غير مقروءين',
      one: 'إشعار واحد غير مقروء',
    );
    return '$_temp0';
  }

  @override
  String quantityOf(String quantity, String food) {
    return '$quantity من $food';
  }

  @override
  String notifReservationCreated(String name, String what) {
    return 'حجز $name تبرعك ($what). من فضلك أكّد الحجز.';
  }

  @override
  String notifReservationConfirmed(String name, String what) {
    return 'أكّد $name حجزك ($what). يمكنك الآن رؤية رقم هاتفه.';
  }

  @override
  String notifReservationCompleted(String name, String what) {
    return 'سجّل $name استلام $what. شكرًا لك على إنقاذ الطعام!';
  }

  @override
  String notifReservationCancelled(String name, String what) {
    return 'ألغى $name حجز $what.';
  }

  @override
  String notifReviewReceived(String name, String rating, String what) {
    return 'قيّمك $name بـ $rating ★ على $what.';
  }

  @override
  String notifDonationRemoved(String what) {
    return 'حذفت الإدارة تبرعك: $what.';
  }

  @override
  String notifReservationRemoved(String what) {
    return 'حذفت الإدارة $what، لذلك أُلغي حجزك.';
  }

  @override
  String notifDonationNearby(String km, String what, String name) {
    return 'جديد بالقرب منك ($km كم): $what من $name.';
  }

  @override
  String get justNow => 'الآن';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String starsOutOf5(String rating) {
    return '$rating من 5 نجوم';
  }

  @override
  String starsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نجمة',
      many: '$count نجمة',
      few: '$count نجوم',
      two: 'نجمتان',
      one: 'نجمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String reviewCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تقييم',
      many: '$count تقييمًا',
      few: '$count تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
    );
    return '$_temp0';
  }

  @override
  String ratingBasedOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بناءً على $count تقييم',
      many: 'بناءً على $count تقييمًا',
      few: 'بناءً على $count تقييمات',
      two: 'بناءً على تقييمين',
      one: 'بناءً على تقييم واحد',
    );
    return '$_temp0';
  }

  @override
  String get noRatingYet => 'لا توجد تقييمات بعد';

  @override
  String rateDonorPrompt(String name) {
    return 'كيف كانت تجربة الاستلام من $name؟ تقييمك يساعد المستلمين الآخرين.';
  }

  @override
  String get rateAction => 'قيّم المتبرع';

  @override
  String youRated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قيّمت بـ $count نجمة',
      many: 'قيّمت بـ $count نجمة',
      few: 'قيّمت بـ $count نجوم',
      two: 'قيّمت بنجمتين',
      one: 'قيّمت بنجمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String theyRatedYou(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نجمة',
      few: '$count نجوم',
      two: 'نجمتين',
      one: 'نجمة واحدة',
    );
    return 'قيّمك $name بـ $_temp0';
  }

  @override
  String rateTitle(String name) {
    return 'قيّم $name';
  }

  @override
  String get rateText =>
      'يمكنك تقييم كل عملية استلام مرة واحدة فقط. يظهر اسمك وتقييمك في الملف الشخصي للمتبرع.';

  @override
  String get commentOptional => 'تعليق (اختياري)';

  @override
  String get chooseStars => 'اختر من نجمة إلى 5 نجوم.';

  @override
  String get sendRating => 'إرسال التقييم';

  @override
  String get ratingSaved => 'شكرًا لك! تم حفظ تقييمك.';

  @override
  String get reviewNotCompleted => 'يمكنك التقييم فقط بعد استلام الطعام.';

  @override
  String get alreadyReviewed => 'لقد قيّمت عملية الاستلام هذه من قبل.';

  @override
  String get userStatusActive => 'نشط';

  @override
  String get userStatusSuspended => 'موقوف';

  @override
  String memberSince(String date) {
    return 'عضو منذ $date';
  }

  @override
  String get publicProfileTitle => 'الملف الشخصي';

  @override
  String get profileUnavailable => 'هذا الملف الشخصي غير متاح.';

  @override
  String get availableNowTitle => 'المتاح الآن';

  @override
  String get noAvailableNow => 'لا يوجد شيء متاح من هذا المتبرع حاليًا.';

  @override
  String get reviewsTitle => 'التقييمات';

  @override
  String get noReviewsReceived => 'لا توجد تقييمات بعد.';

  @override
  String reviewFor(String food) {
    return 'عن: $food';
  }

  @override
  String get viewPublicProfile => 'عرض ملفي العام';

  @override
  String get cantBeChanged => 'لا يمكن تغييره';

  @override
  String get profileAddress => 'العنوان';

  @override
  String get locationSaved => 'محفوظ على الخريطة';

  @override
  String get editProfileTitle => 'تعديل الملف الشخصي';

  @override
  String get profileSaved => 'تم حفظ الملف الشخصي.';

  @override
  String get addressOptional => 'العنوان (اختياري)';

  @override
  String get myLocationTitle => 'موقعي';

  @override
  String get myLocationText =>
      'اختياري. يُستخدم لعرض الطعام القريب منك، ولا يراه أحد غيرك.';

  @override
  String get removeLocation => 'إزالة الموقع';

  @override
  String get changePasswordTitle => 'تغيير كلمة المرور';

  @override
  String get setPasswordTitle => 'تعيين كلمة مرور';

  @override
  String get changePasswordText =>
      'أدخل كلمة المرور الحالية، ثم كلمة المرور الجديدة.';

  @override
  String get setPasswordText =>
      'لقد سجّلت الدخول بحساب Google. عيّن كلمة مرور لتتمكن أيضًا من الدخول ببريدك الإلكتروني.';

  @override
  String get currentPasswordLabel => 'كلمة المرور الحالية';

  @override
  String get newPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get repeatPasswordLabel => 'أعد كتابة كلمة المرور الجديدة';

  @override
  String get samePassword => 'يجب أن تختلف كلمة المرور الجديدة عن الحالية.';

  @override
  String get passwordsDontMatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get currentPasswordWrong => 'كلمة المرور الحالية غير صحيحة.';

  @override
  String get errorRecentLogin =>
      'لأمانك، سجّل الخروج ثم سجّل الدخول من جديد، وبعدها حاول مرة أخرى.';

  @override
  String get passwordAlreadySet => 'هذا الحساب لديه كلمة مرور بالفعل.';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور.';

  @override
  String get passwordSet =>
      'تم تعيين كلمة المرور. يمكنك الآن الدخول ببريدك الإلكتروني أيضًا.';

  @override
  String get statActiveDonations => 'تبرعات نشطة';

  @override
  String get statCompletedPickups => 'عمليات استلام مكتملة';

  @override
  String get statWaitingConfirm => 'بانتظار تأكيدك';

  @override
  String get statMyRating => 'تقييمي';

  @override
  String get statActiveReservations => 'حجوزات حالية';

  @override
  String get statNearMe => 'متاح بالقرب مني';

  @override
  String get statAvailableNow => 'متاح الآن';

  @override
  String get needsAction => 'يحتاج إجراءً منك';

  @override
  String get actionNeededTitle => 'مطلوب منك';

  @override
  String get actionNeededText =>
      'أكّد سريعًا: لا يرى المستلم رقم هاتفك إلا بعد تأكيدك.';

  @override
  String get manageReservations => 'إدارة';

  @override
  String get nothingWaitingTitle => 'لا يوجد شيء بانتظارك';

  @override
  String get nothingWaitingText => 'ستظهر هنا الحجوزات الجديدة على تبرعاتك.';

  @override
  String seeAllWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض كل الحجوزات المنتظرة ($count)',
    );
    return '$_temp0';
  }

  @override
  String get firstDonationTitle => 'انشر أول تبرع لك';

  @override
  String get firstDonationText =>
      'يستغرق الأمر دقيقة: ماذا، وكم، ومتى، وأين. بعدها يمكن للمستلمين القريبين حجزه.';

  @override
  String get myActiveReservationsTitle => 'حجوزاتي الحالية';

  @override
  String get noActiveReservationsTitle => 'لا توجد حجوزات حالية';

  @override
  String get noActiveReservationsText =>
      'احجز طعامًا من القائمة بالأسفل أو من صفحة التصفح.';

  @override
  String get nearestTitle => 'الأقرب إليك';

  @override
  String get soonestTitle => 'المتاح الآن';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get dashboardLocationHint => 'شارك موقعك لترى الطعام الأقرب أولًا.';

  @override
  String get navOverview => 'نظرة عامة';

  @override
  String get navUsers => 'المستخدمون';

  @override
  String get navAllDonations => 'التبرعات';

  @override
  String get adminClaimMissing =>
      'حسابك ليس مشرفًا على الخادم بعد. شغّل سكربت المشرف، ثم سجّل الخروج وادخل من جديد.';

  @override
  String get adminUsersTitle => 'المستخدمون';

  @override
  String get adminDonationsTitle => 'التبرعات';

  @override
  String get adminUsersSearch => 'ابحث بالاسم أو اكتب بريدًا إلكترونيًا';

  @override
  String get allRoles => 'كل الأدوار';

  @override
  String get allStatuses => 'الكل';

  @override
  String usersShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مستخدم',
      many: '$count مستخدمًا',
      few: '$count مستخدمين',
      two: 'مستخدمان',
      one: 'مستخدم واحد',
      zero: 'لا يوجد مستخدمون',
    );
    return '$_temp0';
  }

  @override
  String donationsShown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تبرع',
      many: '$count تبرعًا',
      few: '$count تبرعات',
      two: 'تبرعان',
      one: 'تبرع واحد',
      zero: 'لا توجد تبرعات',
    );
    return '$_temp0';
  }

  @override
  String get noUsersFound => 'لم يُعثر على مستخدمين';

  @override
  String get noDonationsFound => 'لم يُعثر على تبرعات';

  @override
  String get emailSearchHint => 'البحث بالبريد يبحث عن العنوان بالضبط.';

  @override
  String get findByEmail => 'ابحث بالبريد';

  @override
  String get thisIsYou => 'أنت';

  @override
  String get suspendAction => 'إيقاف';

  @override
  String get activateAction => 'تفعيل';

  @override
  String suspendTitle(String name) {
    return 'إيقاف $name؟';
  }

  @override
  String activateTitle(String name) {
    return 'تفعيل $name؟';
  }

  @override
  String get suspendText =>
      'لن يتمكن من النشر أو الحجز أو تغيير أي شيء حتى تعيد تفعيله.';

  @override
  String get activateText => 'سيتمكن من استخدام التطبيق بشكل طبيعي مرة أخرى.';

  @override
  String userSuspended(String name) {
    return 'تم إيقاف $name.';
  }

  @override
  String userActivated(String name) {
    return 'تم تفعيل $name.';
  }

  @override
  String get cantSuspendSelf => 'لا يمكنك إيقاف حسابك أنت.';

  @override
  String get removeAction => 'إزالة';

  @override
  String get removeDonationTitle => 'إزالة هذا التبرع؟';

  @override
  String removeDonationText(String name) {
    return 'سيُخفى عن الجميع، وسيصل إشعار إلى $name.';
  }

  @override
  String get removeDonationReserved =>
      'هذا التبرع محجوز: سيُلغى الحجز ويصل إشعار إلى المستلم.';

  @override
  String get donationRemovedToast =>
      'تمت إزالة التبرع، ووصل إشعار إلى المتبرع.';

  @override
  String get donationAlreadyRemoved => 'هذا التبرع أُزيل بالفعل.';

  @override
  String get impactTitle => 'أثرنا';

  @override
  String get impactIntro =>
      'كل رقم هنا محسوب من نشاط حقيقي في التطبيق، بدون أي تقديرات.';

  @override
  String get kpiCompletedPickups => 'عمليات استلام مكتملة';

  @override
  String get kpiDonationsShared => 'تبرعات تمت مشاركتها';

  @override
  String get kpiActiveDonors => 'متبرعون نشطون';

  @override
  String get kpiActiveReceivers => 'مستلمون نشطون';

  @override
  String get rescuedTitle => 'الطعام الذي تم إنقاذه';

  @override
  String get rescuedText =>
      'كل وحدة تُحسب وحدها: لا نجمع الكيلوجرامات مع الوجبات أبدًا.';

  @override
  String get rescuedEmpty => 'لا توجد عمليات استلام مكتملة بعد.';

  @override
  String pickupsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عملية استلام',
      many: '$count عملية استلام',
      few: '$count عمليات استلام',
      two: 'عمليتا استلام',
      one: 'عملية استلام واحدة',
      zero: 'لا توجد عمليات استلام',
    );
    return '$_temp0';
  }

  @override
  String get foodTypesTitle => 'التبرعات حسب نوع الطعام';

  @override
  String foodTypesSummary(String food, int count, int total) {
    return '$food هو الأكثر مشاركة: $count من أصل $total تبرعًا.';
  }

  @override
  String get foodTypesEmpty => 'لم تتم مشاركة أي تبرعات بعد.';

  @override
  String perDayTitle(int days) {
    return 'عمليات الاستلام في آخر $days يومًا';
  }

  @override
  String perDaySummary(int total, int days, String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total عملية استلام',
      few: '$total عمليات استلام',
      two: 'عمليتا استلام',
      one: 'عملية استلام واحدة',
      zero: 'لا توجد عمليات استلام',
    );
    return '$_temp0 في آخر $days يومًا. أكثر يوم: $date ($count).';
  }

  @override
  String perDayNone(int days) {
    return 'لا توجد عمليات استلام في آخر $days يومًا بعد.';
  }

  @override
  String get mapTitle => 'أين تمت مشاركة الطعام';

  @override
  String mapSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نُشرت التبرعات في $count منطقة.',
      few: 'نُشرت التبرعات في $count مناطق.',
      two: 'نُشرت التبرعات في منطقتين.',
      one: 'نُشرت التبرعات في منطقة واحدة.',
    );
    return '$_temp0 كل دائرة منطقة مساحتها نحو 5 كم، وليست عنوانًا محددًا أبدًا.';
  }

  @override
  String get mapEmpty => 'لم يُنشر أي تبرع بعد.';

  @override
  String get impactFootnote =>
      'محسوب من عمليات استلام وتبرعات حقيقية. لا تقديرات لثاني أكسيد الكربون أو المال أو عدد الوجبات.';

  @override
  String get seeImpact => 'شاهد أثرنا';

  @override
  String get seeImpactShort => 'الأثر';

  @override
  String get impactCardText =>
      'عمليات الاستلام والطعام الذي أُنقذ وأين يحدث ذلك.';

  @override
  String get heroPhotoLabel => 'مخبز به خبز طازج';

  @override
  String get forDonorsEyebrow => 'للمتبرعين';

  @override
  String get forDonorsTitle => 'حوّل فائض الطعام إلى وجبة لشخص آخر';

  @override
  String get forDonorsText =>
      'تنشر المخابز والمطاعم والمتاجر ما تبقى لديها في دقيقة، وتختار موعد استلامه.';

  @override
  String get forReceiversEyebrow => 'للمستلمين';

  @override
  String get forReceiversTitle => 'طعام جيد لمطبخك ولمجتمعك';

  @override
  String get forReceiversText =>
      'ترى المطابخ المجتمعية والأسر الطعام الطازج القريب منها وتحجزه بكرامة.';

  @override
  String get ctaTitle => 'مستعد لإيقاف هدر الطعام؟';

  @override
  String get ctaText => 'انضم إلى من يشاركون فائض الطعام في أنحاء مصر.';

  @override
  String get photoCredits => 'حقوق الصور';

  @override
  String get creditsGenerated =>
      'صور المخبز والطاهية والمطبخ المجتمعي صُنعت خصيصًا لتطبيق إنقاذ الطعام، ولا تُظهر أشخاصًا أو أماكن حقيقية.';

  @override
  String get creditsUnsplash =>
      'باقي الصور من Unsplash، ويُسمح باستخدامها مجانًا وفق رخصة Unsplash (بعد تغيير حجمها).';
}
