// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get adherenceTitle => 'تفاصيل الالتزام';

  @override
  String get adherenceExport => 'تصدير';

  @override
  String get adherenceRange7 => '7 أيام';

  @override
  String get adherenceRange30 => '30 يومًا';

  @override
  String get adherenceRange90 => '90 يومًا';

  @override
  String get adherenceRangeCustom => 'مخصص';

  @override
  String get adherenceOverall => 'الالتزام العام';

  @override
  String get adherenceLast7 => 'آخر 7 أيام';

  @override
  String get adherenceLast30 => 'آخر 30 يومًا';

  @override
  String get adherenceLast90 => 'آخر 90 يومًا';

  @override
  String adherenceCustomRange(String from, String to) {
    return '$from - $to';
  }

  @override
  String get adherenceAllMedications => 'كل الأدوية';

  @override
  String adherenceVsPrevious(String change) {
    return '$change مقارنة بالفترة السابقة';
  }

  @override
  String adherenceGoal(int percent) {
    return 'الهدف $percent%';
  }

  @override
  String get adherenceTaken => 'تم أخذها';

  @override
  String get adherenceMissed => 'فائتة';

  @override
  String get adherenceSkipped => 'متخطاة';

  @override
  String get adherencePerMedication => 'لكل دواء';

  @override
  String get adherenceNoData => 'لا توجد بيانات التزام';

  @override
  String get adherenceFilterTooltip => 'تصفية الدواء';

  @override
  String get adherenceAllMeds => 'الكل';

  @override
  String get adherenceExportView => 'تصدير هذا العرض إلى التقارير';

  @override
  String adherenceTakenCount(int count) {
    return '$count تم أخذها';
  }

  @override
  String adherenceMissedCount(int count) {
    return '$count فائتة';
  }

  @override
  String adherenceSkippedCount(int count) {
    return '$count متخطاة';
  }

  @override
  String get missedReasonTitle => 'جرعة فائتة';

  @override
  String get missedReasonQuestion => 'لماذا فاتت هذه الجرعة؟';

  @override
  String get missedReasonHelp => 'يساعد هذا على معرفة الأنماط وتحسين روتينك.';

  @override
  String get missedReasonForgot => 'نسيت';

  @override
  String get missedReasonSideEffect => 'أثر جانبي';

  @override
  String get missedReasonRanOut => 'نفد الدواء';

  @override
  String get missedReasonOther => 'أخرى';

  @override
  String get missedReasonOtherHint => 'اكتب سبب فوات هذه الجرعة...';

  @override
  String get missedReasonNotesLabel => 'ملاحظات إضافية (اختياري)';

  @override
  String get missedReasonNotesHint =>
      'أضف تفاصيل أكثر عن سبب فوات هذه الجرعة...';

  @override
  String get missedReasonSave => 'حفظ السبب';

  @override
  String get missedReasonSkip => 'تخطي الآن';

  @override
  String get missedReasonPick => 'اختر سببًا أو اختر أخرى.';

  @override
  String get missedReasonTypeIt => 'اكتب السبب.';

  @override
  String get missedReasonBarrier => 'إغلاق سبب الجرعة الفائتة';

  @override
  String get missedReasonClose => 'إغلاق';

  @override
  String get calendarTitle => 'التقويم';

  @override
  String get calendarMonth => 'شهر';

  @override
  String get calendarWeek => 'أسبوع';

  @override
  String get calendarToday => 'اليوم';

  @override
  String get calendarLegendTaken => 'تم أخذها';

  @override
  String get calendarLegendPartial => 'جزئي';

  @override
  String get calendarLegendMissed => 'فائتة';

  @override
  String calendarTodayDate(String date) {
    return 'اليوم · $date';
  }

  @override
  String calendarDoseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جرعات',
      one: 'جرعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get calendarViewReport => 'عرض تقرير الالتزام الكامل';

  @override
  String get calendarNoDoses => 'لا توجد جرعات مجدولة لهذا اليوم';

  @override
  String get calendarNoProfileTitle => 'لم يتم العثور على ملف';

  @override
  String get calendarNoProfileBody => 'سجّل الدخول أو اختر ملفًا لعرض التقويم.';

  @override
  String calendarReasonSaved(String reason) {
    return 'تم حفظ السبب: $reason';
  }

  @override
  String get calendarTapAddReason => 'اضغط لإضافة سبب الجرعة الفائتة';

  @override
  String get calendarTapUpdateReason => 'اضغط لتعديل سبب الجرعة الفائتة';

  @override
  String get calendarStatusTaken => 'تم أخذها';

  @override
  String get calendarStatusMissed => 'فائتة';

  @override
  String get calendarStatusPending => 'قيد الانتظار';

  @override
  String get calendarStatusUpcoming => 'قادمة';

  @override
  String get calendarPreviousTooltip => 'السابق';

  @override
  String get calendarNextTooltip => 'التالي';

  @override
  String get addSymptomTitle => 'إضافة عرض';

  @override
  String get addSymptomNameLabel => 'اسم العرض';

  @override
  String get addSymptomNameHint => 'مثال: صداع، غثيان، دوخة';

  @override
  String get symptomChipNausea => 'غثيان';

  @override
  String get symptomChipHeadache => 'صداع';

  @override
  String get symptomChipDizziness => 'دوخة';

  @override
  String get symptomChipFatigue => 'إرهاق';

  @override
  String get symptomChipStomach => 'اضطراب في المعدة';

  @override
  String get addSymptomSeverityLabel => 'مستوى الشدة';

  @override
  String addSymptomLevel(int level) {
    return 'المستوى $level من 5';
  }

  @override
  String get addSymptomSev1 => 'خفيف جدًا';

  @override
  String get addSymptomSev2 => 'خفيف';

  @override
  String get addSymptomSev3 => 'متوسط';

  @override
  String get addSymptomSev4 => 'ملحوظ';

  @override
  String get addSymptomSev5 => 'شديد';

  @override
  String get addSymptomMedicationLabel => 'الدواء المرتبط';

  @override
  String get addSymptomMedicationHelp => 'اختر الدواء المرتبط بهذا العرض';

  @override
  String get addSymptomNotesLabel => 'ملاحظات (اختياري)';

  @override
  String get addSymptomNotesHint =>
      'أي تفاصيل إضافية عن هذا العرض (مثل بدايته، مع الطعام)...';

  @override
  String get addSymptomSave => 'حفظ العرض';

  @override
  String get addAllergyThisAllergen => 'هذه المادة';

  @override
  String get addAllergyTitle => 'إضافة حساسية';

  @override
  String get addAllergyCritical => 'سجل سلامة حرج';

  @override
  String get addAllergyRequired => 'مطلوب';

  @override
  String get addAllergySearchHint =>
      'اكتب مادة مسببة للحساسية أو ابحث عن دواء…';

  @override
  String addAllergySubBrandGeneric(String generic) {
    return 'علامة تجارية • الاسم العلمي: $generic';
  }

  @override
  String get addAllergySubIngredient => 'مادة فعالة';

  @override
  String get addAllergySubMedication => 'دواء';

  @override
  String get addAllergyReactionLabel => 'تفاصيل التفاعل';

  @override
  String get addAllergyOptional => 'اختياري';

  @override
  String get addAllergyReactionHint =>
      'صف الأعراض أو الحالات السابقة أو وقت البداية...';

  @override
  String get addAllergySeverityLabel => 'مستوى الشدة';

  @override
  String get addAllergyTypeLabel => 'نوع المادة المسببة للحساسية';

  @override
  String get allergyCategoryMedication => 'دواء';

  @override
  String get allergyCategoryFood => 'طعام';

  @override
  String get allergyCategoryEnvironmental => 'بيئة';

  @override
  String get allergyCategoryOther => 'أخرى';

  @override
  String get addAllergyGuardTitle => 'فحص الحساسية';

  @override
  String addAllergyGuardBody(String allergen) {
    return 'تتم مقارنة اسم الدواء مع $allergen عند إضافته وعند فتحه.';
  }

  @override
  String get addAllergySave => 'حفظ الحساسية';

  @override
  String get addAllergyCancel => 'إلغاء';

  @override
  String addAllergySaved(String name) {
    return 'تم حفظ $name في قائمة الحساسية';
  }

  @override
  String get sideEffectsTitle => 'الآثار الجانبية';

  @override
  String sideEffectsThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سجلات هذا الشهر',
      one: 'سجل واحد هذا الشهر',
    );
    return '$_temp0';
  }

  @override
  String get sideEffectsSeverityTitle => 'الشدة';

  @override
  String get sideEffectSeverityMild => 'خفيفة';

  @override
  String get sideEffectSeverityModerate => 'متوسطة';

  @override
  String get sideEffectSeveritySevere => 'شديدة';

  @override
  String sideEffectSeverityLabel(String name, int level) {
    return '$name ($level/5)';
  }

  @override
  String sideEffectsToday(String time) {
    return 'اليوم، $time';
  }

  @override
  String sideEffectsYesterday(String time) {
    return 'أمس، $time';
  }

  @override
  String get sideEffectsEmpty => 'لا توجد آثار جانبية مسجلة';

  @override
  String get sideEffectsAddTooltip => 'إضافة أثر جانبي';

  @override
  String get sideEffectsTapHint => 'اضغط على سجل لعرض تفاصيله';

  @override
  String get sideEffectsExportTitle => 'تصدير ملخص للطبيب';

  @override
  String get sideEffectsExportBody =>
      'أنشئ تقرير PDF عن آثارك الجانبية لمشاركته مع طبيبك.';

  @override
  String get sideEffectsExportButton => 'تصدير';

  @override
  String get sideEffectsDetailMedicine => 'الدواء';

  @override
  String get sideEffectsDetailWhen => 'متى';

  @override
  String get sideEffectsDetailNote => 'ملاحظة';

  @override
  String get sideEffectsDetailNoNote => 'لا توجد ملاحظة';

  @override
  String allergiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حساسيات مسجلة',
      one: 'حساسية واحدة مسجلة',
    );
    return '$_temp0';
  }

  @override
  String get allergiesEmpty => 'لا توجد حساسيات مسجلة';

  @override
  String get allergiesSafetyNote =>
      'تتم مقارنة اسم الدواء بهذه القائمة عند إضافته وعند فتحه. لا يتم التعرف على الأدوية المرتبطة (مثل مضاد حيوي آخر من العائلة نفسها): اسأل طبيبك أو الصيدلي.';

  @override
  String allergiesAdded(String date) {
    return 'أُضيفت في $date';
  }

  @override
  String get allergySeverityMild => 'خفيفة';

  @override
  String get allergySeverityModerate => 'متوسطة';

  @override
  String get allergySeverityHigh => 'شديدة';

  @override
  String allergiesSeverityLine(String severity) {
    return 'الشدة: $severity';
  }

  @override
  String allergiesSeverityWithSymptoms(String severity, String symptoms) {
    return 'الشدة: $severity — $symptoms';
  }

  @override
  String get allergiesOtherTitle => 'هل لديك حساسية من غير الأدوية؟';

  @override
  String get allergiesOtherBody =>
      'يمكنك أيضًا تسجيل حساسية الطعام والبيئة وغيرها هنا.';

  @override
  String get allergiesAddNew => 'إضافة حساسية';

  @override
  String get allergiesTapHint => 'اضغط على حساسية لتعديلها أو إزالتها';

  @override
  String get allergySheetEditTitle => 'تعديل الحساسية';

  @override
  String get allergySheetAddTitle => 'إضافة حساسية';

  @override
  String get allergySheetNote =>
      'يتم التنبيه إلى أي دواء بهذا الاسم عند إضافته أو فتحه.';

  @override
  String get allergySheetNameLabel => 'اسم المادة المسببة للحساسية';

  @override
  String get allergySheetSeverityLabel => 'شدة التفاعل';

  @override
  String get allergySheetSymptomsLabel => 'الأعراض الملاحظة';

  @override
  String get allergySheetNameHint => 'مثال: بنسلين، فول سوداني، لاتكس';

  @override
  String get allergySheetSymptomsHint =>
      'مثال: طفح جلدي، تورم، صعوبة في التنفس';

  @override
  String get allergySheetNameRequired => 'أدخل اسم المادة المسببة للحساسية.';

  @override
  String get allergySheetSave => 'حفظ التغييرات';

  @override
  String get allergySheetSaveNew => 'حفظ الحساسية';

  @override
  String get allergySheetRemove => 'إزالة هذه الحساسية';

  @override
  String allergyRemoveTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get allergyRemoveBody => 'ستتم إزالتها من قائمة الحساسية لهذا الملف.';

  @override
  String get allergyRemoveConfirm => 'إزالة';

  @override
  String medsDiscontinueTitle(String name) {
    return 'إيقاف $name؟';
  }

  @override
  String get medsDiscontinueBody =>
      'سينتقل إلى المؤرشفة. يمكنك رؤيته هناك، لكنه لن يذكّرك بعد الآن ولن يظهر ضمن أدويتك النشطة.';

  @override
  String get medsDiscontinueReasonLabel => 'السبب (اختياري)';

  @override
  String get medsDiscontinueReasonHint => 'مثال: انتهى العلاج، تم تغيير الدواء';

  @override
  String get medsDiscontinuedByUser => 'أوقفته أنت';

  @override
  String get medsClearSearch => 'مسح البحث';

  @override
  String medsNextTomorrow(String time) {
    return 'التالية: غداً، $time';
  }

  @override
  String medsNextOn(String day, String time) {
    return 'التالية: $day، $time';
  }

  @override
  String get inventoryCountNotSet => 'لم يتم تحديد الكمية';

  @override
  String get inventoryCountNotSetHelp => 'أدخل كم لديك لمعرفة مخزونك.';

  @override
  String get inventorySetCount => 'تحديد';

  @override
  String get medsNoMatches => 'لا توجد أدوية تطابق بحثك.';

  @override
  String get medsNoProfile =>
      'لم يتم العثور على ملف شخصي. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get addMedStockTitle => 'المخزون';

  @override
  String get addMedStockLabel => 'كم لديك الآن؟';

  @override
  String get addMedStockHint => 'مثال: 30';

  @override
  String get addMedStockHelp =>
      'يستخدم المخزون هذا الرقم لعرض كميتك الفعلية وتنبيهك قبل نفادها. يمكنك تغييره لاحقاً من المخزون.';

  @override
  String get addMedStockTooBig => 'أدخل رقماً حتى 100000.';

  @override
  String get addMedStockSaveFailed =>
      'تم حفظ الدواء لكن تعذّر حفظ كميته. حدّدها من المخزون.';

  @override
  String get pharmacyEmpty =>
      'لا توجد صيدلية محفوظة بعد. أضف صيدليتك للاتصال بها ومعرفة الأدوية التي توفرها.';

  @override
  String get pharmacyAdd => 'إضافة صيدلية';

  @override
  String get pharmacySaved => 'تم حفظ بيانات الصيدلية';

  @override
  String get pharmacySaveFailed => 'تعذّر حفظ الصيدلية.';

  @override
  String get pharmacyCannotOpenPhone => 'تعذّر فتح تطبيق الهاتف لهذا الرقم.';

  @override
  String get pharmacyCannotOpenMaps => 'تعذّر فتح الخريطة.';

  @override
  String get pharmacyNoAddress =>
      'لا يوجد عنوان محفوظ لهذه الصيدلية. عدّلها لإضافة عنوان.';

  @override
  String get refillNoPharmacy => 'لا توجد صيدلية محفوظة';

  @override
  String get refillSaveFailed => 'تعذّر حفظ إعادة التعبئة.';

  @override
  String refillMarked(String name) {
    return 'تم تمييز $name على أنه أُعيد تعبئته';
  }

  @override
  String get inventoryEmpty => 'لا توجد أدوية بعد. أضف دواءً لتتبع مخزونه.';

  @override
  String get inventoryCountSaveFailed =>
      'تعذّر حفظ العدد الجديد. حاول مرة أخرى.';

  @override
  String get signupTitle => 'إنشاء حساب';

  @override
  String get signupSubtitle => 'ابدأ رحلتك الصحية اليوم';

  @override
  String get signupNameLabel => 'الاسم الكامل';

  @override
  String get signupNameHint => 'سارة أحمد';

  @override
  String get signupEmailLabel => 'البريد الإلكتروني';

  @override
  String get signupEmailHint => 'sara@email.com';

  @override
  String get signupPasswordLabel => 'كلمة المرور';

  @override
  String get signupPasswordHint => '8-64 حرفاً';

  @override
  String get signupNameRequired => 'أدخل اسمك.';

  @override
  String get signupPasswordRule => 'استخدم من 8 إلى 64 حرفاً.';

  @override
  String get signupStrengthWeak => 'ضعيفة';

  @override
  String get signupStrengthGood => 'جيدة';

  @override
  String get signupStrengthStrong => 'قوية';

  @override
  String get signupButton => 'إنشاء حساب';

  @override
  String get signupCreating => 'جارٍ إنشاء الحساب...';

  @override
  String get signupHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get signupLogIn => 'تسجيل الدخول';

  @override
  String get signupEmailInUse =>
      'يوجد حساب بهذا البريد بالفعل. جرّب تسجيل الدخول.';

  @override
  String get signupWeakPassword =>
      'كلمة المرور هذه ضعيفة جداً. اختر كلمة مرور أقوى.';

  @override
  String signupAgree(String terms, String privacy) {
    return 'أوافق على $terms و$privacy';
  }

  @override
  String get loginTitle => 'مرحباً بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لمتابعة رحلتك الصحية';

  @override
  String get loginEmailHint => 'البريد الإلكتروني';

  @override
  String get loginPasswordHint => 'كلمة المرور';

  @override
  String get loginEmailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get loginPasswordRequired => 'أدخل كلمة المرور.';

  @override
  String get loginForgot => 'هل نسيت كلمة المرور؟';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loginLoggingIn => 'جارٍ تسجيل الدخول...';

  @override
  String get loginNoAccount => 'ليس لديك حساب؟';

  @override
  String get loginSignUp => 'إنشاء حساب';

  @override
  String get loginWelcomeBack => 'أهلاً بعودتك!';

  @override
  String get loginBadCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get loginNotVerified =>
      'لم يتم التحقق من بريدك الإلكتروني بعد. تحقق من صندوق الوارد.';

  @override
  String get loginTooManyAttempts =>
      'محاولات كثيرة. انتظر بضع دقائق ثم حاول مرة أخرى.';

  @override
  String get loginAccountDisabled =>
      'تم تعطيل هذا الحساب. يرجى التواصل مع الدعم.';

  @override
  String get loginResendAction => 'إعادة إرسال البريد';

  @override
  String get resendTitle => 'إعادة إرسال بريد التحقق';

  @override
  String get resendBody => 'سنعيد إرسال رابط التحقق إلى:';

  @override
  String get resendPasswordPrompt => 'أدخل كلمة المرور للتأكيد:';

  @override
  String get resendCancel => 'إلغاء';

  @override
  String get resendConfirm => 'إعادة الإرسال';

  @override
  String get resendSent => 'تم إرسال بريد التحقق! تحقق من صندوق الوارد.';

  @override
  String get alarmSoundStop => 'إيقاف الصوت';

  @override
  String get notifChannelDoseAppSound => 'منبهات الأدوية (صوت من التطبيق)';

  @override
  String get alarmSoundRinging => 'منبه الدواء يرن';

  @override
  String get notifChannelAlarmSound => 'صوت المنبه';

  @override
  String get schedEditTime => 'تغيير الوقت';

  @override
  String get schedEditTimeHint => 'اضغط على وقت لتغييره.';

  @override
  String get pillColorWhite => 'أبيض';

  @override
  String get pillColorYellow => 'أصفر';

  @override
  String get pillColorPink => 'وردي';

  @override
  String get pillColorBlue => 'أزرق';

  @override
  String get pillColorOrange => 'برتقالي';

  @override
  String get pillColorRed => 'أحمر';

  @override
  String get pillColorGreen => 'أخضر';

  @override
  String get addMedStepDetails => 'الخطوة 2 من 3 · التفاصيل';

  @override
  String get addMedStepReview => 'الخطوة 3 من 3 · المراجعة';

  @override
  String get addMedDetailsSection => 'تفاصيل الدواء';

  @override
  String get addMedCatalogBadge => 'في الكتالوج';

  @override
  String get addMedCatalogMatch => 'يطابق كتالوج الأدوية';

  @override
  String addMedAlsoKnownAs(String names) {
    return 'يُعرف أيضًا باسم $names';
  }

  @override
  String get addMedNameLabel => 'اسم الدواء';

  @override
  String get addMedUnitMenu => 'وحدة التركيز';

  @override
  String get addMedFormTitle => 'شكل الدواء';

  @override
  String get addMedColorTitle => 'اللون (اختياري)';

  @override
  String get addMedOptional => 'اختياري';

  @override
  String get addMedInstructionsHint => 'مثال: يؤخذ مع الطعام بعد الإفطار';

  @override
  String get addMedSafetyTitle => 'فحص أمان تلقائي';

  @override
  String get addMedSafetyBody =>
      'عند الحفظ، تتم مقارنة هذا الدواء بالأدوية الأخرى والحساسية المسجلة في هذا الملف.';

  @override
  String get addMedContinueSchedule => 'المتابعة إلى الجدول';

  @override
  String get addMedSaveMedicine => 'حفظ الدواء';

  @override
  String get familySomeone => 'شخص ما';

  @override
  String get familyChannelName => 'تحديثات العائلة';

  @override
  String get familyChannelDesc => 'عندما ينضم شخص إلى ملف تشاركه';

  @override
  String get familyJoinedTitle => 'فرد جديد في العائلة';

  @override
  String familyJoinedBody(String name, String profile) {
    return 'انضم $name إلى ملف $profile باستخدام رمز الدعوة الخاص بك.';
  }

  @override
  String profilesSharedWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت المشاركة مع $count أشخاص',
      one: 'تمت المشاركة مع شخص واحد',
    );
    return '$_temp0';
  }

  @override
  String get accessReadOnly =>
      'يمكنك عرض هذا الملف الشخصي، لكن لا يمكنك تغييره.';

  @override
  String get authOr => 'أو';

  @override
  String get authContinueGoogle => 'المتابعة باستخدام Google';

  @override
  String get verifyTitle => 'تحقّق من بريدك الإلكتروني';

  @override
  String verifyBody(String email) {
    return 'أرسلنا رابط التحقق إلى $email. افتح الرسالة واضغط على الرابط ثم عد إلى هنا.';
  }

  @override
  String verifyBodyNotSent(String email) {
    return 'تم إنشاء حسابك لكن تعذّر إرسال رابط التحقق إلى $email. اضغط على \"إعادة إرسال الرابط\".';
  }

  @override
  String get verifySpamHint =>
      'لا تجده؟ تحقق من مجلد الرسائل غير المرغوب فيها.';

  @override
  String get verifyCheckButton => 'لقد تحققت';

  @override
  String get verifyNotYet => 'لم يتم التحقق بعد. افتح الرابط في الرسالة أولاً.';

  @override
  String get verifyResend => 'إعادة إرسال الرابط';

  @override
  String verifyResendWait(int seconds) {
    return 'إعادة الإرسال بعد $seconds ثانية';
  }

  @override
  String get verifyBackToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get verifyDone => 'تم التحقق من البريد. سجّل الدخول للمتابعة.';

  @override
  String get resendAlreadyVerified =>
      'تم التحقق من هذا البريد بالفعل. يمكنك تسجيل الدخول.';

  @override
  String get resetTitle => 'إعادة تعيين كلمة المرور';

  @override
  String get resetSubtitle =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابطاً آمناً لإعادة التعيين.';

  @override
  String get resetEmailLabel => 'البريد الإلكتروني';

  @override
  String get resetEmailHint => 'your@email.com';

  @override
  String get resetEmailInvalid => 'أدخل بريداً إلكترونياً صالحاً.';

  @override
  String get resetSendButton => 'إرسال رابط إعادة التعيين';

  @override
  String get resetSending => 'جارٍ الإرسال...';

  @override
  String get resetSentTitle => 'تم إرسال الرابط!';

  @override
  String get resetSentBody =>
      'إذا كان هناك حساب بهذا البريد، فتحقق من صندوق الوارد (والرسائل غير المرغوبة).';

  @override
  String get resetBackToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get resetBackTooltip => 'رجوع';

  @override
  String get homeStatusMissed => 'فائتة';

  @override
  String get inboxTitle => 'الإشعارات';

  @override
  String get inboxChipApp => 'التطبيق';

  @override
  String get inboxChipMedicine => 'الدواء';

  @override
  String get inboxEmptyApp => 'لا توجد إشعارات للتطبيق. كل شيء على ما يرام.';

  @override
  String get inboxEmptyMedicine =>
      'لا توجد تنبيهات للأدوية. المخزون والآثار الجانبية بحالة جيدة.';

  @override
  String inboxMissedDose(String name) {
    return 'فاتتك جرعة $name';
  }

  @override
  String inboxMissedDoseBody(String time) {
    return 'كان موعدها الساعة $time.';
  }

  @override
  String inboxCaregiverTaken(String name) {
    return 'قام شخص آخر بتحديد $name كمأخوذة';
  }

  @override
  String inboxCaregiverSkipped(String name) {
    return 'قام شخص آخر بتخطي $name';
  }

  @override
  String inboxLoggedAt(String time) {
    return 'سُجّلت الساعة $time';
  }

  @override
  String inboxAppointmentTitle(String type) {
    return 'موعد: $type';
  }

  @override
  String inboxOutOfStock(String name) {
    return 'نفد مخزون $name';
  }

  @override
  String get inboxOutOfStockBody => 'أعد تعبئته في أقرب وقت.';

  @override
  String inboxLowStock(String name) {
    return 'مخزون $name قليل';
  }

  @override
  String inboxLowStockBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي حوالي $count أيام',
      one: 'بقي حوالي يوم واحد',
      zero: 'بقي أقل من يوم',
    );
    return '$_temp0';
  }

  @override
  String inboxSideEffect(String symptom) {
    return 'أثر جانبي: $symptom';
  }

  @override
  String inboxSideEffectBody(int severity) {
    return 'الشدة $severity/5';
  }

  @override
  String inboxSideEffectBodyWithMed(int severity, String medicine) {
    return 'الشدة $severity/5 · $medicine';
  }

  @override
  String get inboxPartial =>
      'تعذر تحميل بعض العناصر. اسحب للأسفل للمحاولة مرة أخرى.';

  @override
  String get inboxBellLabel => 'الإشعارات';

  @override
  String get homeSheetMarkTaken => 'تحديد كمأخوذة';

  @override
  String homeSheetSnooze(int minutes) {
    return 'تأجيل $minutes دقائق';
  }

  @override
  String get homeSheetUndo => 'تراجع';

  @override
  String get homeNoDosesToday => 'لا توجد جرعات مجدولة لهذا اليوم.';

  @override
  String get skipSheetTitle => 'لماذا تتخطى هذه الجرعة؟';

  @override
  String get skipSheetNoReason => 'تخطي بدون سبب';

  @override
  String get skipSheetSave => 'حفظ';

  @override
  String get skipSheetOther => 'أخرى';

  @override
  String get skipSheetOtherHint => 'أخبرنا لماذا (اختياري)';

  @override
  String get skipReasonForgot => 'نسيت';

  @override
  String get skipReasonSideEffect => 'أثر جانبي';

  @override
  String get skipReasonFeltBetter => 'شعرت بتحسن';

  @override
  String get skipReasonFeltWorse => 'شعرت بتدهور';

  @override
  String get skipReasonOutOfStock => 'نفد المخزون';

  @override
  String get skipReasonAway => 'بعيد عن المنزل';

  @override
  String get reminderSetupCardTitle => 'قد لا تعمل التذكيرات في وقتها';

  @override
  String get reminderSetupCardBody =>
      'اسمح ببعض إعدادات الهاتف حتى تعمل تذكيرات الجرعات في وقتها.';

  @override
  String get reminderSetupCardButton => 'إصلاح الآن';

  @override
  String get reminderSetupTitle => 'اجعل التذكيرات موثوقة';

  @override
  String get reminderSetupIntro =>
      'يقرر هاتفك ما إذا كان يمكن للتذكير أن يعمل. اضغط «سماح» في كل سطر ثم اختر «سماح» على شاشة الهاتف.';

  @override
  String get reminderStepNotifications => 'عرض الإشعارات';

  @override
  String get reminderStepNotificationsDesc => 'بدون ذلك لا يمكن ظهور أي تذكير.';

  @override
  String get reminderStepExact => 'المنبهات والتذكيرات';

  @override
  String get reminderStepExactDesc =>
      'تجعل التذكيرات تعمل في الدقيقة المحددة دون تأخير.';

  @override
  String get reminderStepFullScreen => 'منبه بملء الشاشة';

  @override
  String get reminderStepFullScreenDesc =>
      'يتيح للمنبه الظهور فوق شاشة القفل. بدونه يصلك إشعار بصوت.';

  @override
  String get reminderStepLockScreen => 'شاومي: شاشة القفل والنوافذ المنبثقة';

  @override
  String get reminderStepLockScreenDesc =>
      'على هواتف شاومي وريدمي وبوكو، افتح الأذونات الأخرى واسمح بالعرض على شاشة القفل وعرض النوافذ المنبثقة أثناء التشغيل في الخلفية. بدونهما لا يمكن للمنبّه أن يفتح على هاتف مقفل.';

  @override
  String get reminderStepOverlay => 'العرض فوق التطبيقات الأخرى';

  @override
  String get reminderStepOverlayDesc =>
      'يسمح للمنبّه بالظهور فوق التطبيق الذي تستخدمه. بدونه ستحصل على إشعار في أعلى الشاشة فقط.';

  @override
  String get reminderStepSilence => 'عدم الإزعاج: صمت تام';

  @override
  String get reminderStepSilenceDesc =>
      'هاتفك على وضع الصمت التام، وهذا يمنع المنبهات أيضاً. غيّره إلى «المنبهات فقط» أو أوقفه.';

  @override
  String get reminderStepOpen => 'فتح الإعدادات';

  @override
  String get reminderStepBattery => 'العمل في الخلفية';

  @override
  String get reminderStepBatteryDesc =>
      'يمنع توفير البطارية من تأخير التذكيرات أو حظرها.';

  @override
  String get reminderStepAutostart => 'التشغيل التلقائي / التطبيقات في الخلفية';

  @override
  String get reminderStepAutostartDesc =>
      'قد تغلق شركة هاتفك التطبيقات. فعّل MedRemind في الصفحة التي ستفتح.';

  @override
  String get reminderStepAllow => 'سماح';

  @override
  String get reminderStepDone => 'تم';

  @override
  String get reminderSetupAllDone => 'كل شيء جاهز. إعدادات الهاتف هذه مضبوطة.';

  @override
  String get reminderSetupClose => 'إغلاق';

  @override
  String get reminderSetupLater => 'لاحقًا';

  @override
  String comingSoon(String title) {
    return '$title — قريبًا';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navMeds => 'الأدوية';

  @override
  String get navCalendar => 'التقويم';

  @override
  String get navReports => 'التقارير';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsGroupPreferences => 'التفضيلات';

  @override
  String get settingsGroupAccountPlan => 'الحساب والخطة';

  @override
  String get settingsGroupSupportLegal => 'الدعم والقانون';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsAccessibility => 'إمكانية الوصول';

  @override
  String get settingsPrivacySecurity => 'الخصوصية والأمان';

  @override
  String get settingsSubscription => 'الاشتراك';

  @override
  String get settingsDataExport => 'تصدير البيانات';

  @override
  String get settingsDataExportTrailing => 'ZIP';

  @override
  String get settingsHelpSupport => 'المساعدة والدعم';

  @override
  String get settingsAbout => 'حول';

  @override
  String get settingsAboutTrailing => 'v1.2.0';

  @override
  String get settingsPro => 'احترافي';

  @override
  String get settingsLogoutTitle => 'تسجيل الخروج؟';

  @override
  String get settingsLogoutMessage =>
      'ستتوقف التذكيرات على هذا الهاتف إلى أن تسجّل الدخول مرة أخرى.';

  @override
  String get settingsSignOutFailed => 'تعذّر تسجيل الخروج. حاول مرة أخرى.';

  @override
  String get subPlanFree => 'مجاني';

  @override
  String get subStatusNone => 'لا يوجد اشتراك نشط';

  @override
  String get subStatusActive => 'نشط';

  @override
  String get subStatusTrial => 'فترة تجريبية مجانية';

  @override
  String get subStatusCanceled =>
      'تم الإلغاء: يستمر الوصول حتى نهاية الفترة المدفوعة';

  @override
  String get subStatusExpired => 'منتهي';

  @override
  String get subStatusGrace =>
      'مشكلة في الدفع: يرجى مراجعة طريقة الدفع في المتجر';

  @override
  String get subRenewsOn => 'يتجدد في';

  @override
  String get subAccessUntil => 'الوصول حتى';

  @override
  String get subExpiredOn => 'انتهى في';

  @override
  String get subRestore => 'استعادة المشتريات';

  @override
  String get subRestored => 'تمت استعادة المشتريات';

  @override
  String get subRestoreNone => 'لم يتم العثور على مشتريات سابقة.';

  @override
  String get subUnavailable => 'المشتريات غير متاحة حاليًا.';

  @override
  String get subRestoreFailed => 'تعذّرت استعادة المشتريات. حاول مرة أخرى.';

  @override
  String get subManage => 'إدارة الاشتراك أو إلغاؤه في المتجر';

  @override
  String get subManageTitle => 'إدارة اشتراكك؟';

  @override
  String get subManageBody =>
      'تتم إدارة اشتراكك من حسابك في المتجر (App Store أو Google Play). تبقى ميزات Pro فعّالة حتى نهاية الفترة المدفوعة.';

  @override
  String get subOpenStore => 'فتح المتجر';

  @override
  String get subManageFailed => 'تعذّر فتح المتجر. حاول مرة أخرى.';

  @override
  String get subFooter =>
      'تتجدد الاشتراكات تلقائيًا حتى تلغيها من إعدادات حسابك في المتجر.';

  @override
  String legalDocUnavailable(String email) {
    return 'النص الكامل لهذه الوثيقة غير متاح في التطبيق بعد. للحصول على نسخة، راسلنا على $email.';
  }

  @override
  String get legalDocPublished => 'النص الكامل منشور على الإنترنت.';

  @override
  String get legalDocOpen => 'فتح النص الكامل';

  @override
  String get legalDocOpenFailed => 'تعذّر فتح الرابط. حاول مرة أخرى.';

  @override
  String get a11yTextSize => 'حجم النص';

  @override
  String get a11ySmall => 'صغير';

  @override
  String get a11yMedium => 'متوسط';

  @override
  String get a11yLarge => 'كبير';

  @override
  String get a11yExtraLarge => 'كبير جدًا';

  @override
  String get a11yPreview => 'معاينة';

  @override
  String get a11yPreviewText => 'تناول مع العشاء لتقليل الانزعاج.';

  @override
  String get a11yNote => 'يُطبَّق حجم النص على التطبيق كله فورًا.';

  @override
  String get notifDoseTitle => 'تذكيرات الجرعات';

  @override
  String get notifDoseSubtitle => 'ذكّرني في وقت كل جرعة';

  @override
  String get privTitle => 'الخصوصية والأمان';

  @override
  String get privAppLockTitle => 'قفل التطبيق';

  @override
  String get privAppLockSubtitle =>
      'اطلب البصمة أو الوجه أو رمز الهاتف لفتح التطبيق';

  @override
  String get privPolicy => 'سياسة الخصوصية';

  @override
  String get privTerms => 'شروط الخدمة';

  @override
  String get accTitle => 'الحساب';

  @override
  String get accProfileInfo => 'معلومات الملف الشخصي';

  @override
  String get accFullName => 'الاسم الكامل';

  @override
  String get accEmail => 'البريد الإلكتروني';

  @override
  String get accVerified => 'تم التحقق';

  @override
  String get accNotVerified => 'لم يتم التحقق';

  @override
  String get accNoEmail => 'لا يوجد بريد إلكتروني مسجّل';

  @override
  String get accChangePhoto => 'تغيير الصورة';

  @override
  String get accSecurity => 'الأمان';

  @override
  String get accChangePassword => 'تغيير كلمة المرور';

  @override
  String get accChangePasswordHint =>
      'نرسل لك رابطًا بالبريد لاختيار كلمة مرور جديدة';

  @override
  String get accResetTitle => 'إعادة تعيين كلمة المرور';

  @override
  String accResetBody(String email) {
    return 'سيتم إرسال رابط إعادة تعيين كلمة المرور إلى $email.';
  }

  @override
  String get accSendLink => 'إرسال الرابط';

  @override
  String accResetSent(String email) {
    return 'تم إرسال رابط إعادة التعيين إلى $email';
  }

  @override
  String get accResetFailed => 'تعذّر إرسال البريد. حاول مرة أخرى.';

  @override
  String get accSignInMethods => 'طرق تسجيل الدخول';

  @override
  String get accMethodPassword => 'البريد وكلمة المرور';

  @override
  String get accMethodInUse => 'قيد الاستخدام';

  @override
  String get accSave => 'حفظ التغييرات';

  @override
  String get accSaving => 'جارٍ الحفظ...';

  @override
  String get accSaved => 'تم حفظ التغييرات';

  @override
  String get accSaveFailed => 'تعذّر الحفظ. حاول مرة أخرى.';

  @override
  String get accNameEmpty => 'يرجى إدخال اسمك';

  @override
  String get accDeletion => 'حذف الحساب';

  @override
  String get accExportData => 'تصدير البيانات';

  @override
  String get upgradeContinue => 'اشترك';

  @override
  String get upgradePriceNote =>
      'يعرض المتجر السعر الدقيق وأي فترة تجريبية مجانية قبل أن تؤكد.';

  @override
  String get upgradeSignInFirst => 'يرجى تسجيل الدخول أولاً.';

  @override
  String get upgradePurchaseFailed =>
      'تعذّر إتمام عملية الشراء. حاول مرة أخرى.';

  @override
  String get upgradePlanUnavailable => 'هذه الباقة غير متاحة حاليًا.';

  @override
  String get settingsLogOut => 'تسجيل الخروج';

  @override
  String get settingsLogoutComingSoon => 'تسجيل الخروج — قريبًا';

  @override
  String settingsFooterVersion(String version, String build) {
    return 'MedRemind Care Health Suite • إصدار $version ($build)';
  }

  @override
  String get languageTitle => 'اللغة';

  @override
  String get languageNote => 'يتم تحديث التطبيق فورًا بعد اختيار اللغة.';

  @override
  String get homeGreetingMorning => 'صباح الخير';

  @override
  String get homeGreetingAfternoon => 'طاب مساؤك';

  @override
  String get homeGreetingEvening => 'مساء الخير';

  @override
  String homeGreetingWithName(String greeting, String name) {
    return '$greeting، $name 👋';
  }

  @override
  String homeDayStreak(int days) {
    return 'سلسلة $days يومًا';
  }

  @override
  String get homeAdd => 'إضافة';

  @override
  String get homeTodaySchedule => 'جدول اليوم';

  @override
  String get homeFilterAll => 'الكل';

  @override
  String get homeFilterPending => 'قيد الانتظار';

  @override
  String get homeFilterTaken => 'تم أخذها';

  @override
  String get homeDaily => 'يومي';

  @override
  String homeStatTaken(int count) {
    return '$count تم أخذها';
  }

  @override
  String homeStatPending(int count) {
    return '$count قيد الانتظار';
  }

  @override
  String homeStatMissed(int count) {
    return '$count فائتة';
  }

  @override
  String get homeQuickAccess => 'وصول سريع';

  @override
  String get homeQuickVitals => 'العلامات';

  @override
  String get homeQuickDoctors => 'الأطباء';

  @override
  String get homeQuickAI => 'مساعد AI';

  @override
  String get homeQuickFamily => 'العائلة';

  @override
  String homeScreenComingSoon(String name) {
    return 'شاشة $name قادمة قريبًا.';
  }

  @override
  String homeMarkedTaken(String name) {
    return 'تم وضع علامة تم أخذ $name ✓';
  }

  @override
  String homeMarkedUntaken(String name) {
    return 'تم إرجاع $name إلى غير مأخوذة 🔄';
  }

  @override
  String homeSkipped(String name) {
    return 'تم تخطي $name';
  }

  @override
  String homeSkippedReason(String name, String reason) {
    return 'تم تخطي $name — $reason';
  }

  @override
  String homeSnoozed(String name, int minutes) {
    return 'تم تأجيل $name — التذكير مرة أخرى خلال $minutes دقيقة';
  }

  @override
  String homeSwitchedMember(String name) {
    return 'تم التبديل إلى أدوية $name';
  }

  @override
  String get homeActionTaken => 'تم الأخذ';

  @override
  String get homeActionSkip => 'تخطٍّ';

  @override
  String get homeActionSnooze => 'تأجيل';

  @override
  String get homeStatusPending => 'قيد الانتظار';

  @override
  String get homeStatusTaken => 'تم الأخذ';

  @override
  String get homeStatusUpcoming => 'قادم';

  @override
  String get homeStatusSkipped => 'متخطّى';

  @override
  String homeRunningLow(String name, int days) {
    return '$name على وشك النفاد · تبقى $days أيام';
  }

  @override
  String get homeRefill => 'إعادة التعبئة →';

  @override
  String get homeSkippedNote => 'تم التخطي — سيعود التذكير غدًا';

  @override
  String get doseFormTablet => 'قرص';

  @override
  String get doseFormLiquid => 'سائل';

  @override
  String get doseScheduleDaily => 'مرة يوميًا';

  @override
  String get doseScheduleBeforeBreakfast => 'قبل الفطور';

  @override
  String get doseScheduleAfterBreakfast => 'بعد الفطور';

  @override
  String get doseScheduleWithDinner => 'مع العشاء';

  @override
  String doseDueSoon(String time) {
    return '$time · قريبًا';
  }

  @override
  String get doseMarkTaken => 'وضع علامة تم الأخذ';

  @override
  String get doseMarkUntaken => 'وضع علامة لم يُؤخذ';

  @override
  String get doseHideReason => 'إخفاء السبب';

  @override
  String get doseSkipDose => 'تخطي الجرعة';

  @override
  String get doseSnoozeFor => 'تأجيل لمدة';

  @override
  String get doseReasonLabel => 'السبب (اختياري)';

  @override
  String get doseReasonHint => 'مثال: غثيان';

  @override
  String get doseConfirmSkip => 'تأكيد التخطي';

  @override
  String get dataExportTitle => 'تصدير البيانات';

  @override
  String get dataExportHeroTitle => 'تصدير كل بياناتي';

  @override
  String get dataExportHeroSubtitle =>
      'احصل على نسخة كاملة من كل ما هو مخزّن في حسابك.';

  @override
  String get dataExportBadge => 'يُنشأ على هذا الجهاز فقط';

  @override
  String get dataExportIncludedTitle => 'ما الذي يشمله';

  @override
  String get dataExportModules => '4 وحدات';

  @override
  String get dataExportIncludedProfiles => 'جميع الملفات والأدوية';

  @override
  String get dataExportIncludedDoses => 'السجل الكامل للجرعات والالتزام';

  @override
  String get dataExportIncludedVitals => 'العلامات الحيوية والأعراض والملاحظات';

  @override
  String get dataExportIncludedPrescribers => 'الأطباء والمواعيد والصيدليات';

  @override
  String dataExportFormatNote(String formats) {
    return 'يتم إنشاء ملف ZIP ($formats) على هذا الجهاز. أنت تختار مكان حفظه أو مشاركته.';
  }

  @override
  String get dataExportFormats => 'JSON + CSV';

  @override
  String dataExportSentTo(String email) {
    return 'بيانات الحساب $email';
  }

  @override
  String get dataExportRequest => 'إنشاء التصدير';

  @override
  String get dataExportGenerating => 'جارٍ تجهيز بياناتك...';

  @override
  String get dataExportSuccessTitle => 'التصدير جاهز!';

  @override
  String get dataExportSuccessMessage =>
      'تم إنشاء ملف ZIP. يحتوي على بياناتك الصحية، لذا احتفظ به في مكان آمن.';

  @override
  String get dataExportQueued => 'لا يحتفظ به التطبيق بعد المشاركة';

  @override
  String get dataExportShareAgain => 'إنشاء مرة أخرى';

  @override
  String get dataExportFailed =>
      'تعذّر إنشاء التصدير. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get accountDeleteSheetTitle => 'حذف الحساب؟';

  @override
  String get accountDeleteButton => 'حذف الحساب';

  @override
  String accountDeleteSheetBody(int days) {
    return 'سيتم جدولة حذف حسابك بعد $days أيام. يمكنك الإلغاء من هذه الشاشة حتى ذلك الحين. بعدها ستُحذف ملفاتك الشخصية وأدويتك وسجل الجرعات نهائيًا.';
  }

  @override
  String get accountDeleteExportTitle => 'احفظ بياناتك أولًا';

  @override
  String get accountDeleteExportHint => 'أنشئ ملف ZIP بكل بياناتك قبل الحذف.';

  @override
  String get accountDeleteExportButton => 'تصدير';

  @override
  String get accountDeleteConfirm => 'جدولة الحذف';

  @override
  String get accountDeleteKeep => 'الإبقاء على الحساب';

  @override
  String get accountDeleteScheduledTitle => 'تمت جدولة الحذف';

  @override
  String accountDeleteScheduledBody(int days) {
    return 'سيتم حذف حسابك بعد $days أيام. يمكنك الإلغاء الآن.';
  }

  @override
  String get accountDeleteDueBody => 'انتهت فترة الانتظار. حسابك جاهز للحذف.';

  @override
  String get accountDeleteCancel => 'إلغاء الحذف';

  @override
  String get accountDeleteRequested => 'تمت جدولة الحذف.';

  @override
  String get accountDeleteCancelled => 'تم إلغاء الحذف. حسابك لا يزال نشطًا.';

  @override
  String get accountDeleteFailed =>
      'تعذّر تحديث طلبك. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get accountDeleteFooter => 'نوصي بتصدير بياناتك أولًا.';

  @override
  String get accountPurgeRunning => 'جارٍ حذف حسابك...';

  @override
  String get accountPurgeRunningHint => 'أبقِ التطبيق مفتوحًا حتى ينتهي الحذف.';

  @override
  String get accountPurgeNeedsLogin =>
      'لأمانك، سجّل الدخول مرة أخرى لإكمال حذف حسابك. لم يتم حذف أي شيء بعد.';

  @override
  String get accountPurgeLoginButton => 'تسجيل الدخول مرة أخرى';

  @override
  String get accountPurgeFailed =>
      'تعذّر إكمال الحذف. ما تم حذفه يبقى محذوفًا. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get accountPurgeRetry => 'إعادة المحاولة';

  @override
  String get accountDeleteSummaryTitle => 'ما الذي سيتم حذفه';

  @override
  String accountDeleteOthersLose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيفقد $count أشخاص آخرين الوصول',
      one: 'سيفقد شخص آخر الوصول',
    );
    return '$_temp0';
  }

  @override
  String accountDeleteMemberOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'ستتم إزالتك أيضًا من $count ملفات شخصية تمت مشاركتها معك. تبقى بياناتها لدى مالكيها.',
      one: 'ستتم إزالتك أيضًا من ملف شخصي واحد تمت مشاركته معك. تبقى بياناته لدى مالكه.',
    );
    return '$_temp0';
  }

  @override
  String get accountDeleteSubscriptionNote =>
      'حذف حسابك لا يلغي الاشتراك المدفوع. ألغِه من المتجر لتجنب أي رسوم إضافية.';

  @override
  String get accountDeleteSubscriptionButton => 'إدارة الاشتراك';

  @override
  String get vitalsErrEmpty => 'يرجى إدخال قيمة.';

  @override
  String get vitalsErrNotNumber => 'يرجى إدخال رقم صحيح.';

  @override
  String vitalsErrRange(String min, String max, String unit) {
    return 'يجب أن تكون القيمة بين $min و$max $unit.';
  }

  @override
  String get vitalsErrDiastolicMissing =>
      'يرجى إدخال قيمة الانبساطي (الرقم السفلي).';

  @override
  String vitalsErrDiastolicRange(String min, String max) {
    return 'يجب أن يكون الانبساطي بين $min و$max ملم زئبق.';
  }

  @override
  String get vitalsErrDiastolicNotLower =>
      'يجب أن يكون الانبساطي أقل من الانقباضي.';

  @override
  String vitalsErrPulseRange(String min, String max) {
    return 'يجب أن يكون النبض بين $min و$max نبضة/د.';
  }

  @override
  String get vitalsErrFuture => 'لا يمكن أن يكون الوقت في المستقبل.';

  @override
  String get vitalsErrNoProfile =>
      'لم يتم اختيار ملف شخصي. ارجع وحاول مرة أخرى.';

  @override
  String get vitalsSaveFailed =>
      'تعذّر حفظ القراءة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get vitalsSavePermission =>
      'ليس لديك صلاحية إضافة قراءات لهذا الملف الشخصي.';

  @override
  String get vitalsOptional => 'اختياري';

  @override
  String vitalsLast(String value, String unit, String when) {
    return 'الأخيرة: $value $unit ($when)';
  }

  @override
  String get vitalsNoReadings => 'لا توجد قراءات بعد. اضغط + لتسجيل أول قراءة.';

  @override
  String get vitalsLoadFailed =>
      'تعذّر تحميل القراءات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get vitalsRetry => 'إعادة المحاولة';

  @override
  String vitalsLoggedToday(int count, int total) {
    return 'تم تسجيل $count من $total مؤشرات اليوم';
  }

  @override
  String get symptomNoMedication => 'لا يوجد دواء مرتبط';

  @override
  String get symptomPrivacyNote =>
      'مرئي فقط للأشخاص الذين لديهم صلاحية الوصول إلى البيانات الصحية لهذا الملف الشخصي';

  @override
  String get healthSyncTitle => 'مزامنة البيانات الصحية';

  @override
  String healthSyncSubtitle(String app) {
    return 'استورد ضغط الدم والجلوكوز والوزن ومعدل ضربات القلب من $app.';
  }

  @override
  String get healthSyncButton => 'مزامنة الآن';

  @override
  String healthSyncLast(String when) {
    return 'آخر مزامنة: $when';
  }

  @override
  String get healthSyncNever => 'لم تتم المزامنة بعد';

  @override
  String healthSyncDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استيراد $count قراءات جديدة',
      one: 'تم استيراد قراءة جديدة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNothingNew => 'محدّث بالفعل';

  @override
  String get healthSyncProOnly => 'مزامنة البيانات الصحية جزء من خطة Pro.';

  @override
  String get healthSyncSeePlans => 'عرض الخطط';

  @override
  String healthSyncDenied(String app) {
    return 'لم يتم منح الإذن. يمكنك السماح بالوصول من $app.';
  }

  @override
  String healthSyncUnavailable(String app) {
    return '$app غير متاح على هذا الجهاز.';
  }

  @override
  String get healthSyncFailed =>
      'فشلت المزامنة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get symptomSelectMedication => 'اختر الدواء (اختياري)';

  @override
  String get symptomNoMedicationsFound =>
      'لم يتم العثور على أدوية لهذا الملف الشخصي.';

  @override
  String get symptomErrNameEmpty => 'يرجى إدخال اسم العرض.';

  @override
  String symptomErrNameTooLong(int max) {
    return 'اسم العرض طويل جدًا (الحد الأقصى $max حرفًا).';
  }

  @override
  String symptomErrNotesTooLong(int max) {
    return 'الملاحظات طويلة جدًا (الحد الأقصى $max حرفًا).';
  }

  @override
  String get symptomSaveFailed =>
      'تعذّر حفظ العرض. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get symptomSavePermission =>
      'ليس لديك صلاحية إضافة أعراض لهذا الملف الشخصي.';

  @override
  String get symptomRecorded => 'تم تسجيل العرض';

  @override
  String symptomRecordedFor(String name) {
    return 'تم تسجيل العرض لـ $name';
  }

  @override
  String dataExportLastExportNow(String timestamp) {
    return 'آخر تصدير: الآن ($timestamp)';
  }

  @override
  String get helpSupportTitle => 'المساعدة والدعم';

  @override
  String get helpSupportSearchHint => 'ابحث في الأسئلة الشائعة...';

  @override
  String get helpSupportNoResults => 'لا توجد مقالات مطابقة.';

  @override
  String get helpSupportBannerTitle => 'مكتب مقدّمي الرعاية والمرضى';

  @override
  String get helpSupportBannerSubtitle => 'نحن هنا للحفاظ على مواعيد روتينك.';

  @override
  String get helpSupportFaqHeader => 'الأسئلة الشائعة';

  @override
  String helpSupportFaqCount(int count) {
    return '$count مقالات';
  }

  @override
  String get helpSupportStillNeedHelp => 'ما زلت بحاجة إلى مساعدة؟';

  @override
  String get helpSupportEmailSupport => 'الدعم عبر البريد';

  @override
  String get helpSupportEmailAction => 'بريد';

  @override
  String get helpSupportSubmitRequest => 'إرسال طلب';

  @override
  String get helpSupportResponseTime => 'نردّ عبر البريد الإلكتروني';

  @override
  String helpSupportVersion(String version, String build) {
    return 'MedRemind v$version (إصدار $build)';
  }

  @override
  String helpSupportEmailClipped(String email) {
    return 'راسلنا على $email';
  }

  @override
  String get faqQ1 => 'كيف أغيّر وقت الجرعة؟';

  @override
  String get faqA1 =>
      'افتح تبويب الجدول أو الأدوية، وانقر على بطاقة الدواء المحددة، واختر تعديل الجدول، ثم اضبط تنبيهات الجرعة. تتم المزامنة فورًا بين أجهزة مقدّمي الرعاية.';

  @override
  String get faqQ2 => 'لماذا لم أستلم تذكيرًا؟';

  @override
  String get faqA2 =>
      'تأكد من تعطيل تحسين البطارية لتطبيق MedRemind في إعدادات الهاتف. تحقق أيضًا من منح أذونات التنبيهات الحرجة والإشعارات في إعدادات نظام التشغيل.';

  @override
  String get faqQ3 => 'كيف أحصل على نسخة من بياناتي؟';

  @override
  String get faqA3 =>
      'افتح الإعدادات ثم تصدير البيانات واضغط إنشاء التصدير. تحصل على ملف ZIP يُنشأ على هاتفك وتختار أين تحفظه أو تشاركه.';

  @override
  String get faqQ4 => 'كيف أضيف فردًا من العائلة؟';

  @override
  String get faqA4 =>
      'انتقل إلى الملفات، وانقر على إضافة، ثم أرسل دعوة عبر البريد أو الهاتف. سيقبلون الرابط للاتصال.';

  @override
  String get aboutTitle => 'حول';

  @override
  String get aboutAppName => 'MedRemind';

  @override
  String aboutVersion(String version, String build) {
    return 'الإصدار $version (إصدار $build)';
  }

  @override
  String get aboutTerms => 'شروط الخدمة';

  @override
  String get aboutPrivacy => 'سياسة الخصوصية';

  @override
  String get aboutLicenses => 'تراخيص المصادر المفتوحة';

  @override
  String get aboutCredits => 'الاعتمادات';

  @override
  String get aboutCreditsDesign => 'التصميم';

  @override
  String get aboutCreditsDesignValue => 'فريق MedRemind';

  @override
  String get aboutCreditsDrugData => 'بيانات الأدوية';

  @override
  String get aboutCreditsDrugDataValue => 'openFDA';

  @override
  String get aboutCreditsIcons => 'الأيقونات';

  @override
  String get aboutCreditsIconsValue => 'مجموعات مفتوحة المصدر';

  @override
  String get aboutFooter => 'صُنع بعناية للعائلات التي تدير صحتها معًا.';

  @override
  String get aboutDone => 'تم';

  @override
  String get upgradeTitle => 'ترقية';

  @override
  String get upgradeHeroTitle => 'افتح كامل إمكانات MedRemind';

  @override
  String get upgradeHeroSubtitle =>
      'التفاعلات، إعادة التعبئة، التقارير والمشاركة العائلية';

  @override
  String get upgradeUnlockHeader => 'ما ستحصل عليه';

  @override
  String get upgradeUnlockInteractions => 'فحص التفاعلات الدوائية والحساسية';

  @override
  String get upgradeUnlockRefills => 'تتبّع المخزون وتنبيهات إعادة التعبئة';

  @override
  String get upgradeUnlockReports => 'تقارير PDF/CSV لطبيبك';

  @override
  String get upgradeUnlockFamily => 'ربط أفراد الأسرة';

  @override
  String get upgradeSeeComparison => 'عرض المقارنة الكاملة';

  @override
  String get upgradeChoosePlan => 'اختر خطتك';

  @override
  String get upgradeMonthly => 'شهري';

  @override
  String get upgradeAnnual => 'سنوي';

  @override
  String get upgradePlanSoloName => 'Solo Pro';

  @override
  String get upgradePlanSoloSubtitle => 'كل شيء لشخص واحد';

  @override
  String get upgradePlanFamilyName => 'Family Pro';

  @override
  String get upgradePlanFamilySubtitle =>
      'ملفات مرتبطة + تنبيهات مقدمي الرعاية';

  @override
  String get upgradeSelected => 'محدّد';

  @override
  String upgradePriceAnnual(String price) {
    return '$price/سنة';
  }

  @override
  String upgradePriceMonthly(String price) {
    return '$price/شهر';
  }

  @override
  String get upgradeCompareAll => 'قارن كل الميزات والخطط';

  @override
  String get upgradeRestorePurchase => 'استعادة الشراء';

  @override
  String get compareTitle => 'مقارنة الخطط';

  @override
  String get compareColFeatures => 'الميزات';

  @override
  String get compareColFree => 'مجاني';

  @override
  String get compareFreeSubtitle => 'المبتدئ';

  @override
  String get compareColSolo => 'فردي';

  @override
  String get compareSoloSubtitle => 'شخص واحد';

  @override
  String get compareColFamily => 'عائلي';

  @override
  String get compareFamilySubtitle => 'الأسرة كلها';

  @override
  String get compareGroupDaily => 'أدوات الأدوية اليومية';

  @override
  String get compareGroupClinical => 'السلامة السريرية والتتبّع';

  @override
  String get compareGroupFamily => 'دائرة العائلة ومقدّمي الرعاية';

  @override
  String get compareFeatUnlimitedMeds => 'أدوية وتذكيرات غير محدودة';

  @override
  String get compareFeatAdherence => 'تقويم الالتزام والسلاسل';

  @override
  String get compareFeatInteractions => 'فحص التفاعلات والحساسية';

  @override
  String get compareFeatInventory => 'المخزون وتنبيهات إعادة التعبئة';

  @override
  String get compareFeatDoctorTools => 'أدوات الطبيب والمواعيد';

  @override
  String get compareFeatReports => 'تقارير صحية PDF/CSV';

  @override
  String get compareFeatHealthSync => 'مزامنة Apple Health و Fit';

  @override
  String get compareFeatFamilyLinking => 'ربط أفراد الأسرة';

  @override
  String get compareFeatMissedDose => 'تنبيه مقدّم الرعاية عند تفويت جرعة';

  @override
  String get compareFeatFamilyDashboard => 'لوحة العائلة الموحّدة';

  @override
  String get compareChooseSolo => 'اختر Solo Pro';

  @override
  String get compareChooseFamily => 'اختر Family Pro';

  @override
  String get compareContinueFree => 'المتابعة بالخطة المجانية الأساسية';

  @override
  String get paymentTitle => 'تم الدفع بنجاح';

  @override
  String get paymentProNowTitle => 'أنت الآن Pro!';

  @override
  String paymentWelcome(String plan, String name) {
    return 'مرحبًا بك في $plan، $name. جميع ميزات Pro مفتوحة.';
  }

  @override
  String get paymentStartPro => 'ابدأ استخدام Pro';

  @override
  String get paymentUnlockNote =>
      'فحوصات التفاعلات وتنبيهات إعادة التعبئة والتقارير أصبحت نشطة';

  @override
  String get doctorsTitle => 'الأطباء';

  @override
  String get doctorsAdd => 'إضافة طبيب';

  @override
  String get doctorsAdded => 'تمت إضافة الطبيب بنجاح';

  @override
  String doctorsCountOnFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أطباء مسجّلون',
      one: 'طبيب واحد مسجّل',
    );
    return '$_temp0';
  }

  @override
  String get doctorsEmptyTitle => 'لا يوجد أطباء مسجّلون';

  @override
  String get doctorsEmptySubtitle => 'أضف طبيبًا لربط الوصفات الطبية';

  @override
  String get doctorsUpcomingVisits => 'الزيارات القادمة';

  @override
  String doctorsAppointmentsScheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مواعيد مجدولة',
      one: 'موعد واحد مجدول',
    );
    return '$_temp0';
  }

  @override
  String get doctorsView => 'عرض →';

  @override
  String get doctorsHint => 'اضغط على طبيب لعرض التفاصيل أو التعديل';

  @override
  String doctorsMedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أدوية',
      one: 'دواء واحد',
    );
    return '$_temp0';
  }

  @override
  String get doctorsDetailsSection => 'بيانات الطبيب';

  @override
  String get doctorsFieldFullName => 'الاسم الكامل *';

  @override
  String get doctorsHintFullName => 'أدخل الاسم الكامل';

  @override
  String get doctorsFieldSpecialty => 'التخصص';

  @override
  String get doctorsHintSpecialty => 'أدخل التخصص';

  @override
  String get doctorsFieldPhone => 'رقم الهاتف';

  @override
  String get doctorsHintPhone => 'أدخل رقم الهاتف';

  @override
  String get doctorsFieldClinic => 'العيادة / العنوان (اختياري)';

  @override
  String get doctorsHintClinic => 'أدخل العيادة أو العنوان';

  @override
  String get doctorsLinkMedications => 'ربط بالأدوية';

  @override
  String get doctorsLinkPrompt => 'ما الأدوية التي يصفها هذا الطبيب؟';

  @override
  String get doctorsSave => 'حفظ الطبيب';

  @override
  String get doctorsNameRequired => 'يرجى إدخال الاسم الكامل للطبيب.';

  @override
  String get doctorsErrNameTooLong => 'يجب ألا يتجاوز الاسم 80 حرفًا.';

  @override
  String get doctorsErrPhone => 'أدخل رقم هاتف صالحًا (من 7 إلى 15 رقمًا).';

  @override
  String get doctorsErrTooLong => 'أحد الحقول طويل جدًا.';

  @override
  String get doctorsFieldClinicOnly => 'العيادة (اختياري)';

  @override
  String get doctorsHintClinicOnly => 'أدخل اسم العيادة';

  @override
  String get doctorsFieldAddress => 'العنوان (اختياري)';

  @override
  String get doctorsHintAddress => 'أدخل العنوان';

  @override
  String get doctorsEditTitle => 'تعديل الطبيب';

  @override
  String get doctorsUpdated => 'تم تحديث الطبيب';

  @override
  String get doctorsSaveFailed =>
      'تعذّر حفظ الطبيب. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get doctorsLoadFailed =>
      'تعذّر تحميل الأطباء. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get doctorsRetry => 'حاول مرة أخرى';

  @override
  String get doctorsDeleteAction => 'حذف الطبيب';

  @override
  String get doctorsDeleteTitle => 'حذف هذا الطبيب؟';

  @override
  String doctorsDeleteBody(String name) {
    return 'سيتم حذف $name. تبقى المواعيد والأدوية، لكنها لن تشير إلى هذا الطبيب بعد الآن.';
  }

  @override
  String get doctorsDeleted => 'تم حذف الطبيب';

  @override
  String get doctorsDeleteFailed =>
      'تعذّر حذف الطبيب. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get doctorsNoMeds => 'لا توجد أدوية نشطة للربط بعد.';

  @override
  String get doctorsMedsLoadFailed => 'تعذّر تحميل الأدوية.';

  @override
  String get doctorsNoMedsLinked => 'لا توجد أدوية مرتبطة';

  @override
  String get doctorsLinkFailed =>
      'تم حفظ الطبيب، لكن تعذّر ربط الأدوية. افتح الطبيب للمحاولة مرة أخرى.';

  @override
  String get doctorsReplacesOtherDoctor =>
      'ربط دواء هنا يستبدل الطبيب الذي كان مرتبطًا به من قبل.';

  @override
  String get apptTitle => 'المواعيد';

  @override
  String get apptUpcoming => 'القادمة';

  @override
  String get apptPast => 'السابقة';

  @override
  String get apptStatusUpcoming => 'قادم';

  @override
  String get apptStatusPast => 'سابق';

  @override
  String get apptNoUpcoming => 'لا توجد مواعيد قادمة';

  @override
  String get apptNoPast => 'لا توجد مواعيد سابقة';

  @override
  String get apptListHint => 'اضغط على موعد لعرضه أو تعديله';

  @override
  String get apptResources => 'موارد سريرية';

  @override
  String get apptMyPrescribers => 'أطبائي';

  @override
  String get apptQuestionsForDoctor => 'أسئلة لطبيبي';

  @override
  String get apptQuestionsSubtitle => 'احتفظ بقائمة لتسأل عنها في زيارتك';

  @override
  String get apptLoadFailed =>
      'تعذّر تحميل المواعيد. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get apptRetry => 'حاول مرة أخرى';

  @override
  String get apptAddTitle => 'إضافة موعد';

  @override
  String get apptEditTitle => 'تعديل الموعد';

  @override
  String get apptDetailsSection => 'تفاصيل الموعد';

  @override
  String get apptDateTime => 'التاريخ والوقت';

  @override
  String get apptDateTimeHint => 'اضغط للتغيير';

  @override
  String get apptDoctor => 'الطبيب';

  @override
  String get apptSelectDoctor => 'اختر الطبيب';

  @override
  String get apptNoDoctor => 'بدون طبيب';

  @override
  String get apptPickDoctorTitle => 'اختر الطبيب';

  @override
  String get apptNoDoctorsOnFile =>
      'لا يوجد أطباء بعد. يمكنك إضافة طبيب من قسم الأطباء.';

  @override
  String get apptType => 'نوع الموعد';

  @override
  String get apptTypeFollowUp => 'متابعة';

  @override
  String get apptTypeCheckup => 'فحص';

  @override
  String get apptTypeLabReview => 'مراجعة التحاليل';

  @override
  String get apptTypeOther => 'أخرى';

  @override
  String get apptLocation => 'المكان (اختياري)';

  @override
  String get apptLocationHint => 'مثال: عيادة سيتي كير، جناح 4';

  @override
  String get apptNotes => 'ملاحظات';

  @override
  String get apptOptional => 'اختياري';

  @override
  String get apptNotesHint =>
      'مثال: إحضار آخر نتائج التحاليل، السؤال عن تغيير الجرعة...';

  @override
  String get apptRemindersTitle => 'التذكيرات';

  @override
  String get apptRemindersSubtitle =>
      'احصل على إشعار على هذا الهاتف قبل الموعد.';

  @override
  String get apptOffsetWeek => 'قبل أسبوع';

  @override
  String get apptOffsetDay => 'قبل يوم';

  @override
  String get apptOffsetHours2 => 'قبل ساعتين';

  @override
  String get apptOffsetHour => 'قبل ساعة';

  @override
  String get apptOffsetMinutes30 => 'قبل 30 دقيقة';

  @override
  String apptOffsetCustom(int minutes) {
    return 'قبل $minutes دقيقة';
  }

  @override
  String get apptReminderNoteTitle => 'تذكيرات الهاتف';

  @override
  String get apptReminderNote =>
      'تُضبط التذكيرات على هذا الهاتف، وتُضبط من جديد عند فتح التطبيق على هاتف جديد.';

  @override
  String get apptSave => 'حفظ الموعد';

  @override
  String get apptSaved => 'تمت إضافة الموعد';

  @override
  String get apptUpdated => 'تم تحديث الموعد';

  @override
  String get apptDeleted => 'تم حذف الموعد';

  @override
  String get apptSaveFailed =>
      'تعذّر حفظ الموعد. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get apptDeleteFailed =>
      'تعذّر حذف الموعد. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get apptDeleteTitle => 'حذف هذا الموعد؟';

  @override
  String get apptDeleteBody => 'سيتم حذف الموعد وتذكيراته.';

  @override
  String get apptDeleteAction => 'حذف الموعد';

  @override
  String get apptErrFuture => 'يرجى اختيار تاريخ ووقت في المستقبل.';

  @override
  String get apptErrTooLong => 'المكان أو الملاحظات طويلة جدًا.';

  @override
  String get apptErrReminders => 'يرجى اختيار 5 تذكيرات على الأكثر.';

  @override
  String apptNotifTitle(String doctor) {
    return 'موعد مع $doctor';
  }

  @override
  String get apptNotifTitleNoDoctor => 'موعد قادم';

  @override
  String apptNotifBody(String type, String when) {
    return '$type · $when';
  }

  @override
  String get apptChannelName => 'تذكيرات المواعيد';

  @override
  String get apptChannelDesc => 'تذكيرات بمواعيد الأطباء القادمة';

  @override
  String get notesTitle => 'ملاحظات للطبيب';

  @override
  String get notesBanner =>
      'تنتقل هذه الملاحظات إلى موعدك القادم — ضع علامة عليها بعد مناقشتها.';

  @override
  String get notesAddHint => 'أضف سؤالاً أو ملاحظة...';

  @override
  String notesLinkSwitch(String when) {
    return 'ربط بالموعد القادم ($when)';
  }

  @override
  String notesLinkedTag(String when) {
    return 'الموعد: $when';
  }

  @override
  String get notesDiscussed => 'تمت المناقشة';

  @override
  String notesSummary(int open, int done) {
    return '$open مفتوحة · $done تمت مناقشتها';
  }

  @override
  String get notesClearDiscussed => 'مسح ما تمت مناقشته';

  @override
  String get notesClearTitle => 'مسح الملاحظات التي تمت مناقشتها؟';

  @override
  String notesClearBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيتم حذف $count ملاحظات تمت مناقشتها.',
      one: 'سيتم حذف ملاحظة واحدة تمت مناقشتها.',
    );
    return '$_temp0';
  }

  @override
  String get notesCleared => 'تم مسح الملاحظات التي تمت مناقشتها';

  @override
  String get notesEditTitle => 'تعديل الملاحظة';

  @override
  String get notesEditHint => 'أدخل سؤالاً أو ملاحظة...';

  @override
  String get notesSave => 'حفظ';

  @override
  String get notesNextAppointment => 'الموعد القادم';

  @override
  String get notesEmptyTitle => 'لا توجد ملاحظات بعد';

  @override
  String get notesEmptySubtitle => 'أضف سؤالاً لمناقشته في موعدك القادم.';

  @override
  String get notesDeleted => 'تم حذف الملاحظة';

  @override
  String get notesDeleteTitle => 'حذف هذه الملاحظة؟';

  @override
  String get notesDeleteAction => 'حذف';

  @override
  String get notesErrEmpty => 'يرجى إدخال سؤال أو ملاحظة.';

  @override
  String get notesErrTooLong => 'يمكن أن تصل الملاحظة إلى 500 حرف.';

  @override
  String get notesSaveFailed =>
      'تعذّر حفظ الملاحظة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get notesLoadFailed =>
      'تعذّر تحميل الملاحظات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get notesRetry => 'حاول مرة أخرى';

  @override
  String notesToday(String time) {
    return 'اليوم، $time';
  }

  @override
  String notesYesterday(String time) {
    return 'أمس · $time';
  }

  @override
  String notesDateTime(String date, String time) {
    return '$date · $time';
  }

  @override
  String apptQuestionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أسئلة مفتوحة',
      one: 'سؤال مفتوح واحد',
      zero: 'لا توجد أسئلة مفتوحة',
    );
    return '$_temp0';
  }

  @override
  String get proGateTitle => 'ميزة Solo Pro';

  @override
  String get proGateBody =>
      'الأطباء والمواعيد والملاحظات للطبيب جزء من خطة Solo Pro. ما حفظته سابقًا يبقى هنا ويمكنك عرضه أو حذفه.';

  @override
  String get proGateSeePlans => 'عرض الخطط';

  @override
  String get proReadOnlyBanner =>
      'للقراءة فقط في الخطة المجانية. انتقل إلى Solo Pro للإضافة أو التعديل.';

  @override
  String get medsTitle => 'الأدوية';

  @override
  String medsMemberMedications(String name) {
    return 'أدوية $name';
  }

  @override
  String medsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أدوية نشطة',
      one: 'دواء نشط واحد',
    );
    return '$_temp0';
  }

  @override
  String get medsManageHeader => 'إدارة';

  @override
  String get medsInventory => 'المخزون';

  @override
  String medsLowBadge(int count) {
    return '$count منخفض';
  }

  @override
  String get medsAllergies => 'الحساسية';

  @override
  String get medsSideEffects => 'الآثار الجانبية';

  @override
  String get medsPharmacy => 'الصيدلية';

  @override
  String get medsSearchHint => 'ابحث عن الأدوية...';

  @override
  String medsTabActive(int count) {
    return 'النشطة ($count)';
  }

  @override
  String medsTabArchived(int count) {
    return 'المؤرشفة ($count)';
  }

  @override
  String get medsEmptyArchived => 'لا توجد أدوية مؤرشفة';

  @override
  String get medsEmpty => 'لم يتم العثور على أدوية';

  @override
  String medsMovedToArchived(String name) {
    return 'تم نقل $name إلى الأرشيف';
  }

  @override
  String get medsDiscontinueError => 'تعذّر إيقاف الدواء. حاول مرة أخرى.';

  @override
  String get medsDiscontinueBarrierLabel => 'إغلاق إيقاف الدواء';

  @override
  String get medsDiscontinue => 'إيقاف';

  @override
  String get medsLowStock => 'مخزون منخفض';

  @override
  String get medsBadgeActive => 'نشط';

  @override
  String get medsScheduleNotSet => 'لم يتم ضبط الجدول';

  @override
  String get medsFrequencyAsNeeded => 'عند الحاجة';

  @override
  String medsFrequencySelectedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count× في الأيام المحددة',
      one: '1× في الأيام المحددة',
    );
    return '$_temp0';
  }

  @override
  String medsFrequencyCyclical(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count× دوري',
      one: '1× دوري',
    );
    return '$_temp0';
  }

  @override
  String get medsFrequencyTapering => 'جدول تدريجي';

  @override
  String medsFrequencyDaily(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count× يوميًا',
      one: '1× يوميًا',
    );
    return '$_temp0';
  }

  @override
  String medsNextDoseTomorrow(String time) {
    return 'غدًا $time';
  }

  @override
  String medsNextDoseWeekday(String day, String time) {
    return '$day $time';
  }

  @override
  String medsEnds(String date) {
    return 'ينتهي في $date';
  }

  @override
  String medsNext(String time) {
    return 'التالي: $time';
  }

  @override
  String get medsWeekdayMon => 'الإثنين';

  @override
  String get medsWeekdayTue => 'الثلاثاء';

  @override
  String get medsWeekdayWed => 'الأربعاء';

  @override
  String get medsWeekdayThu => 'الخميس';

  @override
  String get medsWeekdayFri => 'الجمعة';

  @override
  String get medsWeekdaySat => 'السبت';

  @override
  String get medsWeekdaySun => 'الأحد';

  @override
  String get medsFormCapsule => 'كبسولة';

  @override
  String get medsFormDrops => 'قطرات';

  @override
  String get medsFormInjection => 'حقنة';

  @override
  String medsDayOf(int day, int total) {
    return 'اليوم $day من $total';
  }

  @override
  String medsDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقيت $count أيام',
      one: 'بقي يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String medsUnitTablet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أقراص',
      one: 'قرص',
    );
    return '$_temp0';
  }

  @override
  String medsUnitCapsule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كبسولات',
      one: 'كبسولة',
    );
    return '$_temp0';
  }

  @override
  String medsUnitBottle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'زجاجات',
      one: 'زجاجة',
    );
    return '$_temp0';
  }

  @override
  String medsUnitDose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'جرعات',
      one: 'جرعة',
    );
    return '$_temp0';
  }

  @override
  String get inventoryTitle => 'المخزون';

  @override
  String inventoryMedicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أدوية',
      one: 'دواء واحد',
    );
    return '$_temp0';
  }

  @override
  String get inventoryTrackedSupply => 'المخزون المتتبَّع';

  @override
  String inventoryLowStockCount(int count) {
    return '$count مخزون منخفض';
  }

  @override
  String get inventoryFilterAll => 'الكل';

  @override
  String get inventoryFilterLow => 'مخزون منخفض';

  @override
  String get inventoryFilterOk => 'جيد';

  @override
  String get inventoryEmptyFilter => 'لا توجد أدوية في هذا الفلتر';

  @override
  String get inventoryStatusLow => 'منخفض';

  @override
  String get inventoryStatusOk => 'جيد';

  @override
  String get inventoryRunningLow => 'على وشك النفاد — اطلب إعادة التعبئة';

  @override
  String get inventoryRefill => 'إعادة تعبئة →';

  @override
  String get inventoryAdjustCount => 'ضبط العدد';

  @override
  String get inventorySufficient => 'كمية كافية';

  @override
  String get inventoryEdit => 'تعديل';

  @override
  String inventoryCountUpdated(String name, int count) {
    return 'تم تحديث $name إلى $count';
  }

  @override
  String inventorySupplyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$count أيام',
      one: '~1 يوم',
    );
    return '$_temp0';
  }

  @override
  String get inventoryAdjustSave => 'حفظ العدد';

  @override
  String inventoryCurrentOnHand(int quantity, String unit) {
    return 'المتوفر حاليًا: $quantity $unit';
  }

  @override
  String inventoryAfterRefill(int quantity) {
    return 'بعد إعادة التعبئة: $quantity';
  }

  @override
  String inventoryFullBottle(int quantity) {
    return 'زجاجة كاملة: $quantity';
  }

  @override
  String inventoryHalfPack(int quantity) {
    return 'نصف عبوة: $quantity';
  }

  @override
  String get addManualColorWhite => 'أبيض';

  @override
  String get addManualColorYellow => 'أصفر';

  @override
  String get addManualColorPink => 'وردي';

  @override
  String get addManualColorBlue => 'أزرق';

  @override
  String get addManualColorOrange => 'برتقالي';

  @override
  String get addManualColorPeach => 'خوخي';

  @override
  String get addManualColorGreen => 'أخضر';

  @override
  String get addManualDraftSaved => 'تم حفظ المسودة — أكملها لاحقًا!';

  @override
  String get addMedTitle => 'إضافة دواء';

  @override
  String get addManualRxVerified => 'وصفة موثّقة';

  @override
  String get medsMedicationDetails => 'تفاصيل الدواء';

  @override
  String get medsFieldName => 'اسم الدواء';

  @override
  String get medsFieldStrength => 'التركيز';

  @override
  String get medsFieldForm => 'شكل الدواء';

  @override
  String get addManualSelectForm => 'اختر الشكل';

  @override
  String get addManualColorOptional => 'اللون (اختياري)';

  @override
  String get medsFieldInstructions => 'تعليمات خاصة';

  @override
  String get addManualOptional => 'اختياري';

  @override
  String get addManualInstructionsHint =>
      'مثال: تناوله مع الطعام بعد الإفطار، تجنّب الجريب فروت...';

  @override
  String get addManualContinueToSchedule => 'المتابعة إلى الجدول ←';

  @override
  String get addManualSaveDraft => 'حفظ كمسودة';

  @override
  String get addManualNameHint => 'أدخل اسم الدواء';

  @override
  String get addManualMatchesIndex => 'مطابق للفهرس السريري';

  @override
  String get addManualStrengthHint => 'مثال: 500';

  @override
  String get addManualFormOther => 'أخرى';

  @override
  String get addManualFormOtherSubtitle => 'أدخل شكل دواء آخر';

  @override
  String get addManualCustomForm => 'شكل دواء مخصص';

  @override
  String get addManualCustomFormHint => 'مثال: كريم، بخاخ، لاصقة، سبراي...';

  @override
  String get addManualCustomFormRequired => 'يرجى إدخال شكل الدواء';

  @override
  String get addManualInteractionTitle => 'فحوصات التفاعل التلقائية';

  @override
  String get addManualInteractionBody =>
      'سنقارن هذه الجرعة بأدويتك المسجلة مسبقًا في الخطوة التالية.';

  @override
  String get addMedScanLabel => 'مسح الملصق';

  @override
  String get addMedSearch => 'بحث';

  @override
  String get addMedManualEntry => 'إدخال يدوي';

  @override
  String addMedMatchingCount(int count) {
    return 'الأدوية المطابقة ($count)';
  }

  @override
  String get addMedTipTitle => 'نصيحة: تحقق من العبوة';

  @override
  String get addMedTipBody =>
      'اختر الخيار الذي يطابق الاسم والتركيز المطبوعين على عبوة دوائك.';

  @override
  String get addMedSearchFailed => 'تعذّر البحث. حاول مرة أخرى.';

  @override
  String get addMedCheckFailedTitle => 'تعذّر فحص التداخلات الدوائية';

  @override
  String get addMedCheckFailedBody =>
      'تعذّرت قراءة أدويتك الأخرى، لذا لم يُفحص هذا الدواء بحثًا عن التكرار أو التداخلات. حاول مرة أخرى أو تابع دون الفحص.';

  @override
  String get addMedCheckSkip => 'المتابعة دون فحص';

  @override
  String get addMedCantFind => 'لم تجد دواءك؟';

  @override
  String get addMedAddManually => 'إضافة يدوية';

  @override
  String get addMedEmptyTitle => 'ابحث عن دواء';

  @override
  String get addMedEmptySubtitle => 'أدخل اسم الدواء أعلاه أو امسح ملصقه';

  @override
  String get addMedNoResultsTitle => 'لم يتم العثور على أدوية';

  @override
  String addMedNoResultsFor(String query) {
    return 'لا نتائج لـ \"$query\"';
  }

  @override
  String get addMedSelectAction => 'اختر ‹';

  @override
  String get reviewScanNameRequired => 'يرجى إدخال اسم الدواء.';

  @override
  String get reviewScanStrengthRequired => 'يرجى إدخال تركيز الدواء.';

  @override
  String get reviewScanTitle => 'مراجعة المسح';

  @override
  String get scanCaptureFailed => 'فشل الالتقاط — حاول مجددًا.';

  @override
  String get scanCaptureError => 'تعذّر التقاط الصورة. حاول مجددًا.';

  @override
  String get scanGalleryError => 'تعذّر فتح الصورة. حاول مجددًا.';

  @override
  String scanDetectedOne(String name) {
    return '✓ تم اكتشاف: $name';
  }

  @override
  String scanDetectedCount(int count) {
    return '✓ تم اكتشاف $count من الأدوية';
  }

  @override
  String get scanTextNoMedicine =>
      'تم اكتشاف نص، لكن تعذّر التعرّف على تفاصيل الدواء.';

  @override
  String get scanNoText =>
      'لم يتم اكتشاف نص. اجعل المستند واضحًا ومسطحًا وجيد الإضاءة.';

  @override
  String get scanReadError => 'تعذّر قراءة الصورة. حاول مجددًا.';

  @override
  String get scanRescanAgain => 'يرجى مسح الدواء مرة أخرى.';

  @override
  String get scanFitFrameHint => 'ضع ملصق الدواء أو الوصفة كاملة داخل الإطار';

  @override
  String get scanEnterManually => 'إدخال الدواء يدويًا';

  @override
  String get scanRetakePhoto => 'إعادة التقاط الصورة';

  @override
  String get scanReadingPrescription => 'جارٍ قراءة الوصفة...';

  @override
  String get scanStatusReading => 'جارٍ القراءة';

  @override
  String get scanStatusFound => 'تم العثور';

  @override
  String get scanStatusInFrame => 'داخل الإطار';

  @override
  String get scanStatusReady => 'جاهز';

  @override
  String get scanCameraUnavailable => 'الكاميرا غير متاحة';

  @override
  String get scanStartingCamera => 'جارٍ تشغيل الكاميرا...';

  @override
  String get scanCapturingDocument => 'جارٍ التقاط المستند...';

  @override
  String get scanReadingMedicineText => 'جارٍ قراءة نص الدواء...';

  @override
  String get scanMedicineDetected => 'تم اكتشاف دواء';

  @override
  String scanMedicinesDetected(int count) {
    return 'تم اكتشاف $count من الأدوية';
  }

  @override
  String get scanImageCaptured => 'تم التقاط الصورة';

  @override
  String get scanMedicineOrRxDetected => 'تم اكتشاف دواء أو وصفة';

  @override
  String get scanPointCameraHint => 'وجّه الكاميرا نحو الدواء أو الوصفة';

  @override
  String get scanFlash => 'الفلاش';

  @override
  String get scanShutter => 'مسح';

  @override
  String get scanGallery => 'المعرض';

  @override
  String get scanTryAgain => 'حاول مجددًا';

  @override
  String scanMedicineBadgeNumber(int index) {
    return 'تم اكتشاف الدواء $index';
  }

  @override
  String get scanMedicineBadgeSingular => 'تم اكتشاف دواء';

  @override
  String get scanFieldStrength => 'التركيز';

  @override
  String get scanFieldForm => 'الشكل';

  @override
  String get scanFieldFrequency => 'التكرار';

  @override
  String get medsFieldInstructionsShort => 'التعليمات';

  @override
  String get scanReviewAdd => 'مراجعة وإضافة الدواء';

  @override
  String get stepSchedule => 'الجدول';

  @override
  String get reviewScanScanned => 'تم المسح';

  @override
  String get reviewScanReadSuccess =>
      'قرأنا هذه التفاصيل من ملصقك — تحقق منها وصحّح إذا لزم الأمر!';

  @override
  String get reviewScanInstructionsHint => 'أدخل تعليمات الدواء';

  @override
  String get reviewScanStrengthUnclear =>
      'كان حقل التركيز غير واضح في الصورة — يرجى التحقق يدويًا.';

  @override
  String get reviewScanRequired => 'مطلوب';

  @override
  String get reviewScanStrengthHint => 'أدخل التركيز، مثال: 500mg';

  @override
  String get reviewScanConfirmContinue => 'تأكيد ومتابعة ←';

  @override
  String get couldNotLoadSettings => 'تعذّر تحميل الإعدادات';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get sectionAlertTypes => 'أنواع التنبيهات';

  @override
  String get sectionEscalationTiming => 'توقيت إعادة التذكير';

  @override
  String get sectionQuietHours => 'ساعات الهدوء';

  @override
  String get escalationLabel => 'أعد التذكير بعد';

  @override
  String get escalationMinutesDesc => 'إذا لم تُؤكَّد الجرعة، أعد التذكير';

  @override
  String get quietHoursLabel => 'ساعات الهدوء';

  @override
  String get quietHoursDoseNote =>
      'تؤخر ساعات الهدوء تنبيهات إعادة التعبئة والمواعيد فقط. تذكيرات جرعاتك تعمل دائمًا في وقتها.';

  @override
  String get btnSavePreferences => 'حفظ التفضيلات';

  @override
  String get snackbarSaved => 'تم حفظ التفضيلات';

  @override
  String get snackbarSavedDone => 'تم حفظ التفضيلات!';

  @override
  String minutesFormat(int minutes) {
    return '$minutes دقائق';
  }

  @override
  String get appBlockedUpdateTitle => 'التحديث مطلوب';

  @override
  String get appBlockedUpdateBody =>
      'لم يعد هذا الإصدار من MedRemind مدعومًا. يرجى التحديث للمتابعة. ستستمر التذكيرات المجدولة مسبقًا على هذا الجهاز في الرنين.';

  @override
  String get appBlockedUpdateButton => 'حدّث الآن';

  @override
  String get appBlockedMaintenanceTitle => 'قيد الصيانة';

  @override
  String get appBlockedMaintenanceBody =>
      'MedRemind غير متاح مؤقتًا أثناء إجراء تحسينات. ستظل التذكيرات المجدولة بالفعل على هذا الجهاز تعمل. يرجى المحاولة مرة أخرى قريبًا.';

  @override
  String get appBlockedRetryButton => 'حاول مرة أخرى';

  @override
  String get legalReconsentTitle => 'يرجى قبول شروطنا';

  @override
  String get legalReconsentBody =>
      'لمواصلة استخدام MedRemind، يرجى مراجعة شروط الخدمة وسياسة الخصوصية وقبولهما. ستستمر التذكيرات المجدولة مسبقًا على هذا الجهاز في الرنين.';

  @override
  String get legalReconsentAgree =>
      'لقد قرأت شروط الخدمة وسياسة الخصوصية وأوافق عليهما';

  @override
  String get legalReconsentAccept => 'موافقة ومتابعة';

  @override
  String get legalReconsentSignOut => 'تسجيل الخروج';

  @override
  String get legalReconsentError =>
      'تعذّر حفظ اختيارك. يرجى المحاولة مرة أخرى.';

  @override
  String get supportRequestTitle => 'إرسال طلب';

  @override
  String get supportRequestIntro =>
      'أخبرنا بما حدث أو بما تحتاجه. سيردّ عليك فريقنا عبر البريد الإلكتروني.';

  @override
  String get supportRequestSubjectLabel => 'الموضوع';

  @override
  String get supportRequestSubjectHint => 'مثال: التذكيرات لا ترنّ';

  @override
  String get supportRequestBodyLabel => 'التفاصيل';

  @override
  String get supportRequestBodyHint => 'صف المشكلة وما كنت تتوقع حدوثه';

  @override
  String get supportRequestSend => 'إرسال الطلب';

  @override
  String get supportRequestSubjectRequired => 'يرجى إدخال الموضوع';

  @override
  String get supportRequestBodyRequired => 'يرجى وصف طلبك';

  @override
  String get supportRequestSent =>
      'تم إرسال الطلب. شكرًا لك، سنردّ عبر البريد الإلكتروني.';

  @override
  String get supportRequestQueued =>
      'لا يوجد اتصال. تم حفظ طلبك وسيُرسل تلقائيًا عند عودة الاتصال.';

  @override
  String get supportRequestError => 'تعذّر إرسال طلبك. يرجى المحاولة مرة أخرى.';

  @override
  String get supportRequestSignIn => 'يرجى تسجيل الدخول لإرسال طلب.';

  @override
  String helpSupportEmailOpenFailed(String email) {
    return 'تعذّر فتح تطبيق البريد. راسلنا على $email';
  }

  @override
  String get appLockTitle => 'MedRemind مقفل';

  @override
  String get appLockSubtitle =>
      'افتح القفل ببصمتك أو وجهك أو رمز PIN الخاص بالهاتف للمتابعة.';

  @override
  String get appLockUnlock => 'فتح القفل';

  @override
  String get appLockSignOut => 'تسجيل الخروج';

  @override
  String get appLockReasonUnlock => 'فتح قفل MedRemind';

  @override
  String get appLockReasonEnable => 'أكّد لتفعيل قفل التطبيق';

  @override
  String get appLockReasonDisable => 'أكّد لإيقاف قفل التطبيق';

  @override
  String get appLockUnsupported =>
      'قم أولًا بإعداد قفل الشاشة أو البصمة على هذا الهاتف لاستخدام قفل التطبيق.';

  @override
  String get appLockNotVerified =>
      'تعذّر التحقق من هويتك. يرجى المحاولة مرة أخرى.';

  @override
  String get rptTitle => 'إنشاء تقرير';

  @override
  String get rptProfile => 'الملف الشخصي';

  @override
  String get rptProfileHelp => 'التقرير خاص بالملف الشخصي الذي تعرضه.';

  @override
  String get rptDateRange => 'الفترة';

  @override
  String rptDaysTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أيام',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get rptPreset7 => 'آخر 7 أيام';

  @override
  String get rptPreset30 => 'آخر 30 يومًا';

  @override
  String get rptPreset90 => 'آخر 90 يومًا';

  @override
  String get rptPresetCustom => 'مخصص';

  @override
  String get rptFrom => 'من';

  @override
  String get rptTo => 'إلى';

  @override
  String get rptErrFromAfterTo =>
      'يجب أن يكون تاريخ البداية قبل تاريخ النهاية.';

  @override
  String get rptErrTooLong => 'يمكن أن يغطي التقرير 365 يومًا كحد أقصى.';

  @override
  String get rptErrFuture => 'لا يمكن أن يكون تاريخ النهاية في المستقبل.';

  @override
  String get rptData => 'البيانات المراد تضمينها';

  @override
  String rptSelectedCount(int count) {
    return 'تم اختيار $count';
  }

  @override
  String get rptOptAdherence => 'الالتزام بالدواء';

  @override
  String get rptOptVitals => 'العلامات الحيوية';

  @override
  String get rptOptSideEffects => 'الآثار الجانبية';

  @override
  String get rptOptAdherenceDesc =>
      'الجرعات المأخوذة والفائتة والمتخطاة حسب اليوم والدواء';

  @override
  String get rptOptVitalsDesc => 'ضغط الدم والجلوكوز والوزن ومعدل ضربات القلب';

  @override
  String get rptOptSideEffectsDesc => 'الأعراض وشدتها والملاحظات';

  @override
  String get rptHealthAccessNote =>
      'العلامات الحيوية والآثار الجانبية تتطلب صلاحية الاطلاع على الصحة لهذا الملف.';

  @override
  String get rptSelectOne => 'اختر نوعًا واحدًا على الأقل من البيانات.';

  @override
  String get rptSummaryTitle => 'سيحتوي تقريرك على';

  @override
  String get rptLargeNote =>
      'قد تستغرق الفترة الطويلة وقتًا أطول قليلًا للتحضير.';

  @override
  String get rptGenerate => 'إنشاء التقرير';

  @override
  String get rptLoadingData => 'جارٍ تحميل بياناتك…';

  @override
  String get rptBuilding => 'جارٍ تجهيز ملفي PDF وCSV…';

  @override
  String get rptPrivacyNote =>
      'يتم إنشاء التقرير على هذا الهاتف. لا يُرسل شيء إلى خادم.';

  @override
  String get rptReadyTitle => 'التقرير جاهز';

  @override
  String rptSectionNotIncluded(String section) {
    return 'غير مضمّن: $section';
  }

  @override
  String rptSectionTruncated(String section) {
    return 'تم تضمين أحدث الإدخالات فقط: $section';
  }

  @override
  String rptFileInfo(String pdf, String csv) {
    return 'PDF $pdf · CSV $csv';
  }

  @override
  String get rptNoDataTitle => 'لا توجد بيانات في هذه الفترة';

  @override
  String get rptNoDataBody =>
      'لا يوجد ما يمكن الإبلاغ عنه في هذه التواريخ. جرّب فترة أطول.';

  @override
  String get rptTooLargeTitle => 'هذه الفترة كبيرة جدًا';

  @override
  String get rptTooLargeBody => 'يرجى اختيار فترة أقصر والمحاولة مرة أخرى.';

  @override
  String get rptErrorTitle => 'تعذّر إنشاء التقرير';

  @override
  String get rptErrorBody => 'تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get rptTryAgain => 'حاول مرة أخرى';

  @override
  String get rptChangeOptions => 'تغيير الفترة أو الخيارات';

  @override
  String get rptLTitle => 'تقرير MedRemind الصحي';

  @override
  String get rptLSubtitle => 'تقرير الالتزام بالأدوية';

  @override
  String get rptLProfile => 'الملف الشخصي';

  @override
  String get rptLDateRange => 'الفترة';

  @override
  String get rptLGeneratedAt => 'تاريخ الإنشاء';

  @override
  String get rptLDisclaimerLabel => 'إخلاء مسؤولية';

  @override
  String get rptLDisclaimer =>
      'تم إنشاء هذا التقرير من المعلومات المُدخلة في التطبيق. وهو ليس تشخيصًا طبيًا. يرجى مناقشته مع طبيبك.';

  @override
  String get rptLAdherenceSummary => 'ملخص الالتزام';

  @override
  String get rptLAdherenceByDay => 'الالتزام حسب اليوم';

  @override
  String get rptLAdherenceByMedication => 'الالتزام حسب الدواء';

  @override
  String get rptLMissedReasons => 'الجرعات الفائتة والمتخطاة حسب السبب';

  @override
  String get rptLVitals => 'العلامات الحيوية (ملخص يومي)';

  @override
  String get rptLSideEffects => 'الآثار الجانبية';

  @override
  String get rptLDate => 'التاريخ';

  @override
  String get rptLDateTime => 'التاريخ والوقت';

  @override
  String get rptLMedication => 'الدواء';

  @override
  String get rptLTaken => 'مأخوذة';

  @override
  String get rptLMissed => 'فائتة';

  @override
  String get rptLSkipped => 'متخطاة';

  @override
  String get rptLPending => 'قيد الانتظار';

  @override
  String get rptLAdherencePercent => 'نسبة الالتزام %';

  @override
  String get rptLReason => 'السبب';

  @override
  String get rptLCount => 'العدد';

  @override
  String get rptLType => 'النوع';

  @override
  String get rptLReadings => 'القراءات';

  @override
  String get rptLAverage => 'المتوسط';

  @override
  String get rptLMin => 'الأدنى';

  @override
  String get rptLMax => 'الأعلى';

  @override
  String get rptLUnit => 'الوحدة';

  @override
  String get rptLSymptom => 'العرض';

  @override
  String get rptLSeverity => 'الشدة (1-5)';

  @override
  String get rptLNotes => 'ملاحظات';

  @override
  String get rptLReasonForgot => 'نسيت';

  @override
  String get rptLReasonSideEffect => 'أثر جانبي';

  @override
  String get rptLReasonRanOut => 'نفد الدواء';

  @override
  String get rptLReasonOther => 'أخرى';

  @override
  String get rptLReasonUnspecified => 'لم يُذكر سبب';

  @override
  String get rptLVitalBloodPressure => 'ضغط الدم';

  @override
  String get rptLVitalGlucose => 'الجلوكوز';

  @override
  String get rptLVitalWeight => 'الوزن';

  @override
  String get rptLVitalHeartRate => 'معدل ضربات القلب';

  @override
  String get rptLNoData => 'لا توجد بيانات في هذه الفترة';

  @override
  String get rptLNotAvailable => 'غير متاح (لا توجد صلاحية، أو تعذّر التحميل)';

  @override
  String get rptLTruncated => 'تُعرض أحدث الإدخالات فقط (تم بلوغ الحد)';

  @override
  String get rptLOverallAdherence => 'الالتزام العام';

  @override
  String get rptLDecidedDoses => 'جرعات لها نتيجة';

  @override
  String get rptLDayOverview => 'يومًا بيوم';

  @override
  String get rptLLegendAllTaken => 'كلها مأخوذة';

  @override
  String get rptLLegendMissed => 'فائتة';

  @override
  String get rptLLegendSkipped => 'متخطاة';

  @override
  String get rptLLegendPending => 'قيد الانتظار';

  @override
  String get rptLLegendNoDoses => 'لا جرعات';

  @override
  String rptLPage(int page, int pages) {
    return 'صفحة $page من $pages';
  }

  @override
  String get rptPreviewPdf => 'معاينة PDF';

  @override
  String get rptSharePdf => 'مشاركة PDF';

  @override
  String get rptShareCsv => 'مشاركة CSV';

  @override
  String get rptShareFailed => 'تعذرت مشاركة الملف. حاول مرة أخرى.';

  @override
  String get rptViewerTitle => 'معاينة PDF';

  @override
  String get rptShareSubject => 'تقرير MedRemind الصحي';

  @override
  String get rptViewerError => 'تعذر عرض ملف PDF.';

  @override
  String get rptProTitle => 'التقارير الأطول ميزة Pro';

  @override
  String get rptProBody =>
      'التقارير المجانية تغطي آخر 7 أيام. مع Solo Pro يمكنك إنشاء تقرير لمدة 30 يومًا أو 90 يومًا أو أي نطاق حتى سنة.';

  @override
  String get rptProBadge => 'Pro';

  @override
  String get aiConsentTitle => 'قبل استخدام مساعد الذكاء الاصطناعي';

  @override
  String get aiConsentIntro =>
      'يعرض المساعد إرشادات آمنة ومعلومات من النشرات الدوائية الرسمية لأدويتك. الإجابات المكتوبة بالذكاء الاصطناعي غير متاحة بعد، لذلك لا يُرسل أي شيء إلى خدمة ذكاء اصطناعي.';

  @override
  String get aiConsentSentTitle => 'ما يتم حفظه ومشاركته';

  @override
  String get aiConsentSentBody =>
      'تُحفظ محادثاتك في حسابك في MedRemind إلى أن تحذفها. للبحث عن نشرة دواء، يُرسل اسم الدواء إلى خدمة النشرات العامة التابعة لإدارة الغذاء والدواء الأمريكية (openFDA).';

  @override
  String get aiConsentNeverTitle => 'ما لا يُرسل مع البحث';

  @override
  String get aiConsentNeverBody =>
      'اسمك أو تاريخ ميلادك أو بريدك أو رقم هاتفك أو أي تفاصيل أخرى عنك.';

  @override
  String get aiConsentLimits =>
      'المساعد ليس طبيبًا. لا يغيّر جرعاتك أبدًا، ولا يشخّص، ويحيل الأسئلة الطبية دائمًا إلى طبيبك أو الصيدلي. يمكنك إيقافه في أي وقت من الإعدادات > الخصوصية والأمان.';

  @override
  String get aiConsentAgree => 'أوافق';

  @override
  String get aiConsentNotNow => 'ليس الآن';

  @override
  String get aiConsentSaveFailed =>
      'تعذر حفظ اختيارك. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get aiSettingTitle => 'مساعد الذكاء الاصطناعي';

  @override
  String get aiSettingSubtitle => 'استخدام المساعد وحفظ محادثاته في حسابك';

  @override
  String get aiSettingWithdrawn => 'تم إيقاف مساعد الذكاء الاصطناعي';

  @override
  String get aiSafetyEmergency =>
      'قد تكون هذه حالة طارئة. اتصل الآن برقم الطوارئ في بلدك أو اطلب المساعدة ممن حولك. لا أستطيع المساعدة في الحالات الطارئة.';

  @override
  String get aiSafetyDoseChange =>
      'لا أستطيع إعطاء نصيحة بتغيير أي دواء أو تخطيه أو إيقافه أو تناول جرعة إضافية منه. الطبيب أو الصيدلي هو من يقرر ذلك. يرجى استشارته أولًا.';

  @override
  String get aiSafetyDiagnosis =>
      'لا أستطيع تشخيص الأعراض أو شرح معنى طفح أو ألم أو نتيجة فحص. يرجى مراجعة طبيب يستطيع فحصك.';

  @override
  String get aiReplyBlocked =>
      'لا أستطيع الإجابة عن ذلك بأمان. يرجى سؤال طبيبك أو الصيدلي.';

  @override
  String get aiDisclaimer => 'معلومات عامة فقط وليست نصيحة طبية.';

  @override
  String get aiChatTitle => 'مساعد الذكاء الاصطناعي';

  @override
  String get aiChatStatus => 'معلومات رسمية من النشرات وإرشادات آمنة';

  @override
  String get aiChatInputHint => 'اسأل عن دوائك...';

  @override
  String get aiChatFooter => 'ليست نصيحة طبية. اسأل طبيبك أو الصيدلي دائمًا.';

  @override
  String get aiChatCaution =>
      'تعتمد الإجابات على قائمة أدويتك ونشرات الأدوية الرسمية لإدارة الغذاء والدواء الأمريكية.';

  @override
  String get aiChatUnavailable =>
      'الإجابات المكتوبة بالذكاء الاصطناعي غير متاحة بعد. يمكنك مع ذلك أن تسأل عن استخدام أحد أدويتك أو آثاره الجانبية أو تحذيراته أو تفاعلاته، وسأعرض لك النشرة الرسمية.';

  @override
  String aiChatLabelNotFound(String name) {
    return 'لم أجد نشرة رسمية لـ $name. يرجى سؤال الصيدلي.';
  }

  @override
  String get aiChatLabelUnavailable =>
      'تعذر تحميل النشرة الآن. تحقق من الاتصال وحاول مرة أخرى.';

  @override
  String get aiChatSaveFailed => 'تعذر حفظ هذه الرسالة في سجلك.';

  @override
  String get aiChatFull => 'هذه المحادثة ممتلئة. يرجى بدء محادثة جديدة.';

  @override
  String get aiChatNewChat => 'محادثة جديدة';

  @override
  String get aiChatLoadFailed => 'تعذر فتح هذه المحادثة.';

  @override
  String aiChatAskSideEffects(String name) {
    return 'ما هي الآثار الجانبية لـ $name؟';
  }

  @override
  String aiChatAskUsedFor(String name) {
    return 'ما استخدام $name؟';
  }

  @override
  String aiChatAskWarnings(String name) {
    return 'ما هي تحذيرات $name؟';
  }

  @override
  String get aiChatSuggested => 'أسئلة مقترحة';

  @override
  String get aiChatEmptyHint => 'اسأل عن أحد أدويتك. يمكنني عرض نشرته الرسمية.';

  @override
  String get aiHistoryTitle => 'سجل المحادثات';

  @override
  String get aiHistoryNew => 'بدء محادثة جديدة';

  @override
  String get aiHistoryPast => 'المحادثات السابقة';

  @override
  String get aiHistoryHint => 'اضغط على محادثة لمتابعتها';

  @override
  String get aiHistorySaved =>
      'تُحفظ المحادثات في حسابك. يمكنك حذفها في أي وقت.';

  @override
  String get aiHistoryEmpty => 'لا توجد محادثات بعد';

  @override
  String get aiHistoryEmptyBody => 'ستظهر هنا محادثاتك مع المساعد.';

  @override
  String get aiHistoryError => 'تعذر تحميل محادثاتك.';

  @override
  String get aiHistoryDeleteTitle => 'حذف هذه المحادثة؟';

  @override
  String get aiHistoryDeleteBody =>
      'سيتم حذف المحادثة وجميع رسائلها. لا يمكن التراجع.';

  @override
  String get aiHistoryDelete => 'حذف';

  @override
  String get aiHistoryDeleted => 'تم حذف المحادثة';

  @override
  String get aiHistoryDeleteFailed => 'تعذر حذف المحادثة.';

  @override
  String get aiHistoryToday => 'اليوم';

  @override
  String get aiHistoryYesterday => 'أمس';

  @override
  String get communityTitle => 'المجتمع';

  @override
  String get communityCreateTitle => 'أنشئ ملفك في المجتمع';

  @override
  String get communityEditTitle => 'تعديل الملف';

  @override
  String get communityPrivacyNote =>
      'هذا الاسم عام. لا تستخدم اسمك الحقيقي أو بريدك الإلكتروني أو رقم هاتفك. لا يستطيع أحد هنا رؤية أدويتك أو بياناتك الصحية.';

  @override
  String get communityPseudonymLabel => 'الاسم المستعار';

  @override
  String get communityPseudonymHint => 'مثال: calm_river';

  @override
  String get communitySuggest => 'اقتراح اسم';

  @override
  String get communityAvatarLabel => 'اختر صورة رمزية';

  @override
  String get communityBioLabel => 'نبذة عنك (اختياري)';

  @override
  String get communityJoin => 'انضم إلى المجتمع';

  @override
  String get communitySave => 'حفظ';

  @override
  String get communitySaveFailed =>
      'تعذر الحفظ. يرجى التحقق من الاتصال والمحاولة مرة أخرى.';

  @override
  String get communityLoadFailed => 'تعذر فتح المجتمع. يرجى التحقق من الاتصال.';

  @override
  String get communityRetry => 'حاول مرة أخرى';

  @override
  String get communityYourProfile => 'ملفك في المجتمع';

  @override
  String get communityEditAction => 'تعديل الملف';

  @override
  String get communityProfileSaved => 'تم حفظ الملف';

  @override
  String get communityErrEmpty => 'يرجى إدخال اسم.';

  @override
  String get communityErrTooShort => 'استخدم 3 أحرف على الأقل.';

  @override
  String get communityErrTooLong => 'هذا طويل جدًا.';

  @override
  String get communityErrChars =>
      'استخدم الأحرف والأرقام والنقطة والشرطة والشرطة السفلية فقط.';

  @override
  String get communityErrContact =>
      'يرجى عدم إدراج بريد إلكتروني أو رقم هاتف أو رابط ويب.';

  @override
  String get communityGroupsTitle => 'المجموعات';

  @override
  String get communityGroupsEmpty => 'لا توجد مجموعات بعد.';

  @override
  String get communityFeedEmpty => 'لا توجد منشورات في هذه المجموعة بعد.';

  @override
  String get communityDeletedAuthor => '[محذوف]';

  @override
  String get communityEdited => 'معدّل';

  @override
  String get communityAgoNow => 'الآن';

  @override
  String communityAgoMinutes(int n) {
    return 'منذ $n د';
  }

  @override
  String communityAgoHours(int n) {
    return 'منذ $n س';
  }

  @override
  String communityAgoDays(int n) {
    return 'منذ $n ي';
  }

  @override
  String get communityLoadMoreFailed =>
      'تعذر تحميل المزيد. اضغط للمحاولة مرة أخرى.';

  @override
  String communityVotesLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n صوت',
      many: '$n صوتًا',
      few: '$n أصوات',
      two: 'صوتان',
      one: 'صوت واحد',
      zero: 'لا أصوات',
    );
    return '$_temp0';
  }

  @override
  String get communityNewPost => 'منشور جديد';

  @override
  String get communityEditPost => 'تعديل المنشور';

  @override
  String get communityPostHint => 'شارك شيئًا مع المجموعة…';

  @override
  String get communityPostButton => 'نشر';

  @override
  String get communityPostSafety =>
      'يرجى عدم طلب أو تقديم نصائح طبية هنا. تحدث مع طبيبك أو الصيدلي.';

  @override
  String get communityDenied => 'تعذر الحفظ. ربما لم يعد المنشور متاحًا.';

  @override
  String get communityNoProfile => 'أنشئ ملفك في المجتمع أولًا.';

  @override
  String get communityDeletePostTitle => 'حذف هذا المنشور؟';

  @override
  String get communityDeleteCommentTitle => 'حذف هذا التعليق؟';

  @override
  String get communityDeleteBody => 'لا يمكن التراجع عن هذا.';

  @override
  String get communityDelete => 'حذف';

  @override
  String get communityEdit => 'تعديل';

  @override
  String get communityCommentsTitle => 'التعليقات';

  @override
  String communityCommentsCount(int n) {
    return '$n تعليقات';
  }

  @override
  String get communityNoComments => 'لا توجد تعليقات بعد. كن الأول.';

  @override
  String get communityCommentHint => 'اكتب تعليقًا…';

  @override
  String get communitySend => 'إرسال';

  @override
  String get communityEditComment => 'تعديل التعليق';

  @override
  String get communityPostGone => 'لم يعد هذا المنشور متاحًا.';

  @override
  String get communityErrBodyEmpty => 'يرجى كتابة شيء.';

  @override
  String communityErrBodyTooLong(int max) {
    return 'هذا طويل جدًا (الحد الأقصى $max حرفًا).';
  }

  @override
  String get communitySavedTitle => 'المنشورات المحفوظة';

  @override
  String get communitySavedEmpty => 'لم تحفظ أي منشورات بعد.';

  @override
  String get communitySavePost => 'حفظ المنشور';

  @override
  String get communityUnsavePost => 'إزالة من المحفوظات';

  @override
  String get communityUpvote => 'تصويت إيجابي';

  @override
  String get communityRemoveUpvote => 'إزالة التصويت';

  @override
  String get communityVoteFailed =>
      'تعذر تحديث تصويتك. يرجى المحاولة مرة أخرى.';

  @override
  String get communityRemoveFromSaved => 'إزالة من القائمة';

  @override
  String get communitySavedButton => 'المحفوظات';

  @override
  String get communityErrInappropriate =>
      'يرجى الحفاظ على اللطف. هذه الصياغة غير مسموحة.';

  @override
  String get communityErrContactPost =>
      'يرجى عدم مشاركة عناوين البريد الإلكتروني أو الروابط.';

  @override
  String get communityReport => 'إبلاغ';

  @override
  String get communityBlock => 'حظر';

  @override
  String get communityReportTitle => 'الإبلاغ عن هذا';

  @override
  String get communityReasonSpam => 'رسائل مزعجة';

  @override
  String get communityReasonAbuse => 'إساءة أو تنمر';

  @override
  String get communityReasonMedical => 'نصيحة طبية خاطئة';

  @override
  String get communityReasonOther => 'سبب آخر';

  @override
  String get communityReportSend => 'إرسال البلاغ';

  @override
  String get communityReportThanks => 'شكرًا لك. سنراجعه.';

  @override
  String get communityReportDenied => 'تعذر الإرسال. ربما أبلغت عنه من قبل.';

  @override
  String communityBlockTitle(String name) {
    return 'حظر $name؟';
  }

  @override
  String get communityBlockBody =>
      'لن ترى منشوراته وتعليقاته بعد الآن. يمكنك إلغاء الحظر من قائمة المحظورين.';

  @override
  String get communityBlockedDone => 'تم الحظر.';

  @override
  String get communityBlockFailed => 'تعذر الحظر. يرجى المحاولة مرة أخرى.';

  @override
  String get communityBlockedTitle => 'المحظورون';

  @override
  String get communityBlockedEmpty => 'لم تحظر أحدًا.';

  @override
  String get communityUnblock => 'إلغاء الحظر';

  @override
  String get communityBlockedButton => 'المحظورون';

  @override
  String get communityWarnSelfHarmTitle => 'لست وحدك';

  @override
  String get communityWarnSelfHarmBody =>
      'إذا كنت تفكر في إيذاء نفسك، تحدث إلى شخص تثق به أو اتصل الآن بخط مساعدة محلي أو بالطوارئ. لا يزال بإمكانك النشر إذا أردت.';

  @override
  String get communityWarnMedicalTitle => 'استشر طبيبك';

  @override
  String get communityWarnMedicalBody =>
      'قد يكون إيقاف الأدوية أو تغييرها بنصيحة أحدهم خطيرًا. يرجى اقتراح التحدث إلى طبيب أو صيدلي. هل تريد النشر على أي حال؟';

  @override
  String get communityPostAnyway => 'انشر على أي حال';

  @override
  String get communityGoBack => 'رجوع';

  @override
  String get communityModerationButton => 'الإشراف';

  @override
  String get communityModerationTitle => 'البلاغات';

  @override
  String get communityModerationEmpty => 'لا توجد بلاغات. كل شيء على ما يرام.';

  @override
  String communityReportsCount(int n) {
    return '$n بلاغات';
  }

  @override
  String get communityHidePost => 'إخفاء المنشور';

  @override
  String get communityUnhidePost => 'إظهار المنشور مرة أخرى';

  @override
  String get communityDismissReports => 'تجاهل البلاغات';

  @override
  String get communityHiddenChip => 'مخفي';

  @override
  String get communityAlreadyRemoved => 'تمت إزالته بالفعل.';

  @override
  String get communityModerationFailed =>
      'تعذر تنفيذ ذلك. يرجى المحاولة مرة أخرى.';

  @override
  String get communityReportedPost => 'منشور مُبلَّغ عنه';

  @override
  String get communityReportedComment => 'تعليق مُبلَّغ عنه';

  @override
  String get appErrorNetwork =>
      'لا يوجد اتصال بالإنترنت. يرجى التحقق منه والمحاولة مرة أخرى.';

  @override
  String get appErrorPermission =>
      'ليس لديك صلاحية الوصول إلى هذا. إذا تغيّر شيء، ارجع وسجّل الدخول مرة أخرى.';

  @override
  String get appErrorNotFound => 'تعذر العثور على هذا. ربما تمت إزالته.';

  @override
  String get appErrorValidation =>
      'هناك خطأ ما. يرجى التحقق والمحاولة مرة أخرى.';

  @override
  String get appErrorServer =>
      'حدث خطأ من جانبنا. يرجى المحاولة مرة أخرى بعد قليل.';

  @override
  String get appErrorUnknown => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get appErrorSessionExpired =>
      'انتهت جلستك. يرجى تسجيل الدخول مرة أخرى.';

  @override
  String get appErrorRetry => 'إعادة المحاولة';

  @override
  String get offlineBannerText =>
      'غير متصل: ستتم مزامنة التغييرات عند عودة الاتصال.';

  @override
  String get offlineBackOnline => 'عاد الاتصال';

  @override
  String get savedQueuedNotice =>
      'تم الحفظ على هذا الهاتف. ستتم المزامنة عند عودة الاتصال.';

  @override
  String get appErrorSignInAgain => 'تسجيل الدخول مرة أخرى';

  @override
  String get queuedWriteRejected => 'تعذّر حفظ تغيير أجريته أثناء عدم الاتصال.';

  @override
  String get accessLostNotice =>
      'لم يعد لديك صلاحية الوصول إلى هذا الملف. يتم عرض ملفك الشخصي.';

  @override
  String get alarmScreenTitle => 'حان وقت دوائك';

  @override
  String alarmHiddenItem(int number) {
    return 'الدواء $number';
  }

  @override
  String get alarmActionFailed => 'تعذّر الحفظ. يرجى المحاولة مرة أخرى.';

  @override
  String get alarmOpenApp => 'فتح التطبيق';

  @override
  String get alarmStyleSection => 'طريقة رنين التذكيرات';

  @override
  String get alarmStyleAlarm => 'منبه';

  @override
  String get alarmStyleAlarmDesc =>
      'يرنّ مثل المنبه لمدة تصل إلى دقيقتين ويمكن أن يظهر فوق شاشة القفل.';

  @override
  String get alarmStyleNotify => 'إشعار فقط';

  @override
  String get alarmStyleNotifyDesc => 'صوت واحد وإشعار مثل التطبيقات الأخرى.';

  @override
  String get alarmStylePhoneOnly =>
      'ينطبق هذا الاختيار على هذا الهاتف ويُحفظ فورًا.';

  @override
  String get alarmTestButton => 'إرسال تجربة';

  @override
  String get alarmTestSent =>
      'تصل التجربة بعد 10 ثوانٍ. اقفل هاتفك لتراها كما ستظهر حينها.';

  @override
  String get alarmTestNotAllowed =>
      'الإشعارات متوقفة لهذا التطبيق فلن يرنّ شيء. اسمح بها من إعدادات الهاتف.';

  @override
  String get alarmTestFailed => 'تعذّر ضبط التجربة. حاول مرة أخرى.';

  @override
  String get alarmTestName => 'تذكير تجريبي';

  @override
  String get notifChannelDosePlain => 'إشعارات الجرعات';

  @override
  String get sharedAlarmsTitle => 'تذكيرات الأشخاص الذين ترعاهم';

  @override
  String get sharedAlarmsBody =>
      'ملفاتك الخاصة تذكّرك دائمًا. فعّل ملفًا مشتركًا لتصلك تذكيرات جرعاته على هذا الهاتف أيضًا.';

  @override
  String get reminderGenericTitle => 'تذكير بالدواء';

  @override
  String get reminderGenericBody => 'حان وقت تناول دوائك';

  @override
  String get apptNotifBodyHidden => 'لديك موعد قادم';

  @override
  String get notifPrivacyTitle => 'إخفاء التفاصيل على شاشة القفل';

  @override
  String get notifPrivacyBody =>
      'تعرض التذكيرات «تذكير بالدواء» بدلاً من اسم الدواء أو الطبيب.';

  @override
  String get dailyLimitReached =>
      'لقد وصلت إلى حد اليوم لهذا الإجراء. يرجى المحاولة غدًا.';

  @override
  String get streaksTitle => 'السلاسل والإحصاءات';

  @override
  String get streaksShareTooltip => 'مشاركة';

  @override
  String streaksBannerKeepUp(String name) {
    return '🔥 واصل، $name!';
  }

  @override
  String get streaksBannerKeepUpNoName => '🔥 واصل هكذا!';

  @override
  String get streaksBannerKeepUpBody => 'أنت تبني روتينًا جيدًا لتناول أدويتك.';

  @override
  String streaksBannerStart(String name) {
    return 'كل جرعة مهمة، $name';
  }

  @override
  String get streaksBannerStartNoName => 'كل جرعة مهمة';

  @override
  String get streaksBannerStartBody =>
      'تناول جرعتك القادمة في موعدها لتبدأ سلسلة جديدة.';

  @override
  String get streaksCurrent => 'السلسلة الحالية';

  @override
  String streaksDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String streaksGoal(int days) {
    return 'الهدف: $days يومًا';
  }

  @override
  String streaksMoreToGoal(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days يوم فقط للوصول إلى هدفك! 🎉',
      many: '$days يومًا فقط للوصول إلى هدفك! 🎉',
      few: '$days أيام فقط للوصول إلى هدفك! 🎉',
      two: 'يومان فقط للوصول إلى هدفك! 🎉',
      one: 'يوم واحد فقط للوصول إلى هدفك! 🎉',
    );
    return '$_temp0';
  }

  @override
  String get streaksGoalReached => 'تم بلوغ الهدف — حافظ على السلسلة! 🎉';

  @override
  String get streaksBest => 'أفضل سلسلة';

  @override
  String get streaksBestFooter => 'أفضل رقم لك 🏆';

  @override
  String get streaksNoStreakYet => 'لا توجد سلسلة بعد';

  @override
  String get streaksThisMonth => 'هذا الشهر';

  @override
  String get streaksAdherenceRate => 'نسبة الالتزام';

  @override
  String get streaksTrendTitle => 'اتجاه الالتزام';

  @override
  String get streaksRange30 => '30 ي';

  @override
  String get streaksRange90 => '90 ي';

  @override
  String get streaksTrendNoData => 'لا توجد بيانات اتجاه';

  @override
  String streaksTarget(int percent) {
    return 'الهدف $percent%';
  }

  @override
  String streaksTrendSemantics(int percent) {
    return 'مخطط اتجاه الالتزام، آخر قيمة $percent%';
  }

  @override
  String get streaksAchievements => 'الإنجازات';

  @override
  String get streaksAchievementsEmpty => 'واصل لفتح الإنجازات';

  @override
  String streaksAchStreakTitle(int days) {
    return 'سلسلة $days يومًا';
  }

  @override
  String get streaksAchStreak3Sub => 'تكسب الزخم — واصل!';

  @override
  String get streaksAchStreak7Sub => 'أسبوع كامل من تناول الأدوية في موعدها!';

  @override
  String get streaksAchStreak14Sub => 'أسبوعان متتاليان — واصل!';

  @override
  String get streaksAchStreak30Sub => 'شهر كامل من الانتظام — رائع! 🔥';

  @override
  String get streaksAchPerfectWeekTitle => 'أسبوع مثالي';

  @override
  String get streaksAchPerfectWeekSub => '7 أيام دون أي جرعة فائتة 🌟';

  @override
  String get streaksAchConsistencyTitle => 'بطل الانتظام';

  @override
  String get streaksAchConsistencySub => '30 جرعة مأخوذة — أنت تكوّن عادة!';

  @override
  String get streaksAchFirstStepsTitle => 'الخطوات الأولى';

  @override
  String get streaksAchFirstStepsSub => 'بدأت رحلتك مع الأدوية 💊';

  @override
  String get streaksNoProfile => 'لم يتم اختيار أي ملف شخصي.';

  @override
  String streaksShareText(String current, String best, int percent) {
    return '🔥 سلسلتي في MedRemind: $current متتالية. الأفضل: $best. هذا الشهر: $percent% من الجرعات تم تناولها.';
  }

  @override
  String get streaksShareFailed => 'تعذّر فتح المشاركة. حاول مرة أخرى.';

  @override
  String get vitalsChartTitleBp => 'اتجاه ضغط الدم';

  @override
  String get vitalsChartTitleGlucose => 'اتجاه سكر الدم';

  @override
  String get vitalsChartTitleWeight => 'اتجاه الوزن';

  @override
  String get vitalsChartTitleHr => 'اتجاه معدل ضربات القلب';

  @override
  String get vitalsChartSeriesBp => 'الانقباضي / الانبساطي';

  @override
  String get vitalsChartSeriesGlucose => 'سكر الدم';

  @override
  String get vitalsChartSeriesWeight => 'الوزن';

  @override
  String get vitalsChartSeriesHr => 'معدل ضربات القلب';

  @override
  String get vitalsChartSystolic => 'الانقباضي';

  @override
  String get vitalsChartDiastolic => 'الانبساطي';

  @override
  String get vitalsChartRefBp => 'المستهدف <120/80';

  @override
  String get vitalsChartRefGlucose => 'المرجع 70–140';

  @override
  String get vitalsChartRefHr => 'في الراحة 60–100';

  @override
  String vitalsChartRange(int days) {
    return '$days ي';
  }

  @override
  String vitalsChartAvg(String value) {
    return 'المتوسط $value';
  }

  @override
  String get vitalsChartNoReadings => 'لا توجد قراءات في هذه الفترة.';

  @override
  String get vitalsChartTapHint => 'المس أي نقطة لعرض كل قراءة';

  @override
  String get vitalsChartLatest => 'آخر قراءة';

  @override
  String get vitalsChartNoLatest => 'لا توجد قراءة حديثة.';

  @override
  String vitalsChartPulse(String value) {
    return 'النبض $value نبضة/د';
  }

  @override
  String vitalsChartToday(String time) {
    return 'اليوم، $time';
  }

  @override
  String get vitalsChartStatusNormal => 'طبيعي';

  @override
  String get vitalsChartStatusElevated => 'مرتفع قليلًا';

  @override
  String get vitalsChartStatusReview => 'للمراجعة';

  @override
  String get vitalsChartStatusRecorded => 'مسجّل';

  @override
  String get vitalsChartTrendNotEnough =>
      'أضف المزيد من القراءات لتظهر الاتجاه.';

  @override
  String get vitalsChartTrendNotEnoughDetail =>
      'واصل تسجيل القراءات لترى كيف تتغير.';

  @override
  String vitalsChartTrendStable(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'مستقر خلال آخر $days يومًا',
      few: 'مستقر خلال آخر $days أيام',
    );
    return '$_temp0';
  }

  @override
  String vitalsChartTrendUp(String metric, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$metric في ارتفاع خلال آخر $days يومًا',
      few: '$metric في ارتفاع خلال آخر $days أيام',
    );
    return '$_temp0';
  }

  @override
  String vitalsChartTrendDown(String metric, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$metric في انخفاض خلال آخر $days يومًا',
      few: '$metric في انخفاض خلال آخر $days أيام',
    );
    return '$_temp0';
  }

  @override
  String get vitalsChartMetricBp => 'ضغط الدم';

  @override
  String get vitalsChartMetricGlucose => 'سكر الدم';

  @override
  String get vitalsChartMetricWeight => 'الوزن';

  @override
  String get vitalsChartMetricHr => 'معدل ضربات القلب';

  @override
  String get vitalsChartDetailInRange =>
      'آخر قراءة لك ضمن النطاق المرجعي الظاهر في المخطط.';

  @override
  String get vitalsChartDetailOutRange =>
      'آخر قراءة لك خارج النطاق المرجعي الظاهر في المخطط. إذا كنت قلقًا، تحدث إلى طبيبك.';

  @override
  String get vitalsChartDetailNoRange =>
      'واصل التسجيل بانتظام لترى التغيّرات على المدى الطويل.';

  @override
  String get vitalsChartLogNew => 'تسجيل قراءة جديدة';

  @override
  String get vitalsChartBack => 'العودة إلى العلامات الحيوية';

  @override
  String get vitalsChartSaved => 'تم حفظ القراءة ✓';

  @override
  String vitalsChartSemantics(String title, String value, String unit) {
    return '$title، آخر قيمة $value $unit';
  }

  @override
  String get vitalsListTitle => 'قائمة العلامات الحيوية';

  @override
  String get vitalsListProfile => 'الملف الشخصي';

  @override
  String vitalsListTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قياس مُتابَع',
      many: '$count قياسًا مُتابَعًا',
      few: '$count قياسات مُتابَعة',
      two: 'قياسان مُتابَعان',
      one: 'قياس واحد مُتابَع',
    );
    return '$_temp0';
  }

  @override
  String get vitalsListNoneLogged => 'لا توجد علامات حيوية مسجّلة بعد';

  @override
  String vitalsListLastUpdated(String when) {
    return 'آخر تحديث: $when';
  }

  @override
  String vitalsWhenToday(String time) {
    return 'اليوم، $time';
  }

  @override
  String vitalsWhenYesterday(String time) {
    return 'أمس، $time';
  }

  @override
  String vitalsCardYesterday(String time) {
    return 'أمس، $time';
  }

  @override
  String get vitalsListHint => 'المس أي بطاقة لاستعراض السجل';

  @override
  String get vitalsDetailBp => 'المستهدف: <120/80';

  @override
  String get vitalsDetailGlucose => 'المرجع: 70–140 mg/dL';

  @override
  String get vitalsDetailHr => 'في الراحة: 60–100 نبضة/د';

  @override
  String get vitalsDetailFirst => 'أول قراءة';

  @override
  String get vitalsDetailNoChange => 'لا تغيير منذ آخر قراءة';

  @override
  String vitalsDetailChange(String change) {
    return '$change كغ منذ آخر قراءة';
  }

  @override
  String get vitalsNameBp => 'ضغط الدم';

  @override
  String get vitalsNameGlucose => 'سكر الدم';

  @override
  String get vitalsNameWeight => 'الوزن';

  @override
  String get vitalsNameHr => 'معدل ضربات القلب';

  @override
  String get vitalsAddTitle => 'تسجيل العلامات الحيوية';

  @override
  String get vitalsAddType => 'نوع العلامة الحيوية';

  @override
  String get vitalsAddValuesBp => 'قيم ضغط الدم';

  @override
  String vitalsAddValue(String name) {
    return 'قيمة $name';
  }

  @override
  String vitalsAddTarget(String target) {
    return 'المستهدف: $target';
  }

  @override
  String get vitalsAddSystolic => 'الانقباضي (العلوي)';

  @override
  String get vitalsAddDiastolic => 'الانبساطي (السفلي)';

  @override
  String get vitalsAddPulse => 'النبض في الوقت نفسه';

  @override
  String get vitalsAddWhen => 'الوقت';

  @override
  String get vitalsAddTime => 'وقت القياس';

  @override
  String get vitalsAddChange => 'تغيير';

  @override
  String get vitalsAddTimeNote => 'يبدأ بالوقت الحالي في هاتفك';

  @override
  String get vitalsAddTip =>
      'قس في الوقت نفسه تقريبًا كل يوم ليسهل مقارنة قراءاتك.';

  @override
  String get vitalsAddTipBp =>
      'لقياس ضغط الدم، اجلس واسترح نحو 5 دقائق قبل القياس.';

  @override
  String get vitalsAddSave => 'حفظ القراءة';

  @override
  String get schedTitle => 'الجدول';

  @override
  String get schedSave => 'حفظ';

  @override
  String get schedTypeTitle => 'نوع الجدول';

  @override
  String get schedTypeDaily => 'يومي';

  @override
  String get schedTypeWeekdays => 'أيام محددة';

  @override
  String get schedTypeCyclical => 'دوري (أيام تناول وأيام راحة)';

  @override
  String get schedTypePrn => 'عند الحاجة (PRN)';

  @override
  String get schedTypeTaper => 'تخفيض تدريجي';

  @override
  String get schedDescDaily => 'كل يوم في أوقات ثابتة';

  @override
  String get schedDescWeekdays => 'أيام محددة من الأسبوع';

  @override
  String get schedDescCyclical => 'أيام تناول ثم أيام راحة';

  @override
  String get schedDescPrn => 'تُؤخذ عند الحاجة فقط';

  @override
  String get schedDescTaper => 'تقليل الجرعة تدريجيًا';

  @override
  String get schedTimes => 'الأوقات';

  @override
  String get schedAddTime => 'إضافة وقت';

  @override
  String get schedNoTimes =>
      'لم تُضف أوقات. اضغط «إضافة وقت» لإضافة وقت للجرعة.';

  @override
  String get schedPickTimeHelp => 'اختر وقت الجرعة';

  @override
  String get schedDaysOfWeek => 'أيام الأسبوع';

  @override
  String get schedCycleTitle => 'إعدادات الدورة';

  @override
  String get schedDaysOn => 'أيام التناول';

  @override
  String get schedDaysOff => 'أيام الراحة';

  @override
  String get schedCycleStart => 'تاريخ بدء الدورة';

  @override
  String schedExample(String value) {
    return 'مثال: $value';
  }

  @override
  String get schedPrnBody =>
      'يُؤخذ هذا الدواء عند الحاجة فقط، فلا حاجة لتحديد أوقات. أضف الإرشادات في تفاصيل الدواء.';

  @override
  String get schedTaperTitle => 'مراحل التخفيض';

  @override
  String get schedAddStep => 'إضافة مرحلة';

  @override
  String get schedNoSteps => 'لا توجد مراحل. أضف مراحل لتقليل الجرعة تدريجيًا.';

  @override
  String schedStepN(int n) {
    return 'المرحلة $n';
  }

  @override
  String get schedStepDays => 'الأيام';

  @override
  String get schedStepDose => 'كمية الجرعة';

  @override
  String get schedAddStepTime => '+ وقت';

  @override
  String schedDeleteStep(int n) {
    return 'حذف المرحلة $n';
  }

  @override
  String get schedMealTitle => 'العلاقة بالطعام';

  @override
  String get schedMealBefore => 'قبل الأكل';

  @override
  String get schedMealAfter => 'بعد الأكل';

  @override
  String get schedMealWith => 'مع الأكل';

  @override
  String get schedMealNone => 'لا علاقة محددة';

  @override
  String get schedDuration => 'المدة';

  @override
  String get schedStartDate => 'تاريخ البدء';

  @override
  String get schedEndDate => 'تاريخ الانتهاء (اختياري)';

  @override
  String get schedSelectDate => 'اختر تاريخًا';

  @override
  String get schedClearDate => 'مسح التاريخ';

  @override
  String get schedErrNeedTime => 'أضف وقتًا واحدًا للجرعة على الأقل.';

  @override
  String get schedErrNeedDay => 'اختر يومًا واحدًا على الأقل من الأسبوع.';

  @override
  String get schedErrNeedCycle =>
      'أدخل أيام التناول وأيام الراحة وتاريخ بدء الدورة.';

  @override
  String get schedErrCycleNotPositive =>
      'يجب أن تكون أيام التناول وأيام الراحة أكبر من صفر.';

  @override
  String get schedErrNeedStep => 'أضف مرحلة تخفيض واحدة على الأقل.';

  @override
  String get schedErrStepDays => 'تحتاج كل مرحلة إلى أكثر من صفر يوم.';

  @override
  String get schedErrStepDose => 'تحتاج كل مرحلة إلى جرعة أكبر من صفر.';

  @override
  String get schedErrStepTime => 'تحتاج كل مرحلة إلى وقت واحد على الأقل.';

  @override
  String get schedErrEndBeforeStart =>
      'لا يمكن أن يسبق تاريخ الانتهاء تاريخ البدء.';

  @override
  String get schedErrInvalid => 'هذا الجدول غير صالح.';

  @override
  String get medFormEditTitle => 'تعديل الدواء';

  @override
  String get medFormSave => 'حفظ';

  @override
  String get medFormDrug => 'الدواء';

  @override
  String get medFormDrugName => 'اسم الدواء *';

  @override
  String get medFormStrength => 'التركيز';

  @override
  String get medFormForm => 'الشكل';

  @override
  String get medFormDose => 'الجرعة';

  @override
  String get medFormAmount => 'الكمية';

  @override
  String get medFormUnit => 'الوحدة';

  @override
  String get medFormInstructions => 'الإرشادات';

  @override
  String get medFormDirections => 'طريقة الاستخدام';

  @override
  String get medFormDirectionsHint => 'مثال: يُؤخذ مع الطعام مرتين يوميًا';

  @override
  String get medFormExampleForm => 'قرص';

  @override
  String get medFormExampleUnit => 'قرص';

  @override
  String get medFormSetSchedule => 'اضغط لتحديد الجدول';

  @override
  String get medFormSearchTooltip => 'البحث في كتالوج الأدوية';

  @override
  String get medFormSourceSearch => 'من كتالوج الأدوية';

  @override
  String get medFormSourceScan => 'من مسح ملصق';

  @override
  String get medFormNameRequired => 'أدخل اسم الدواء.';

  @override
  String get medFormScheduleRequired => 'حدّد جدولًا قبل الحفظ.';

  @override
  String get medFormAmountInvalid => 'أدخل الكمية كرقم، مثل 1 أو 0.5.';

  @override
  String get medFormSaved => 'تم حفظ الدواء.';

  @override
  String get medFormUpdated => 'تم تحديث الدواء.';

  @override
  String get medFormNotFound => 'لم يُعثر على هذا الدواء.';

  @override
  String get medFormEditNote =>
      'لتغيير الدواء، أوقف هذا الدواء وأضف دواءً جديدًا.';

  @override
  String schedSumCycle(int on, int off) {
    return '$on أيام تناول، $off أيام راحة';
  }

  @override
  String schedSumTaper(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرحلة',
      few: '$count مراحل',
      two: 'مرحلتان',
      one: 'مرحلة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get medSearchTitle => 'البحث عن دواء';

  @override
  String get medSearchStart => 'ابدأ بكتابة اسم الدواء لعرض النتائج';

  @override
  String get medSearchTryOther => 'جرّب اسمًا أو تهجئة أخرى';

  @override
  String get warnTitleInteraction => 'تحذير من تداخل دوائي';

  @override
  String get warnTitleDuplicate => 'مُضاف مسبقًا';

  @override
  String get warnCardInteraction => 'تداخل دوائي محتمل';

  @override
  String get warnCardDuplicate => 'هذا الدواء موجود بالفعل في قائمتك';

  @override
  String get warnSeverityModerate => 'تداخل متوسط';

  @override
  String get warnSeveritySevere => 'تداخل شديد';

  @override
  String warnExplainInteraction(String drug, String others) {
    return 'قد يتداخل $drug مع $others. قد يسبب تناولهما معًا آثارًا جانبية غير متوقعة.';
  }

  @override
  String warnExplainDuplicate(String drug) {
    return '$drug موجود بالفعل في هذا الملف. إضافته مرة أخرى قد تؤدي إلى تناوله مرتين.';
  }

  @override
  String get warnDisclaimer =>
      'هذه ليست نصيحة طبية، وهذا الفحص يغطي بعض التداخلات المعروفة فقط: عدم ظهور تحذير لا يعني انعدام الخطر. استشر طبيبك أو الصيدلي قبل تغيير طريقة تناول أدويتك.';

  @override
  String get warnProceed => 'فهمت، تابع على أي حال';

  @override
  String get warnProceedDuplicate => 'أضفه على أي حال';

  @override
  String get warnGoBack => 'رجوع';

  @override
  String get medDetActive => 'نشط';

  @override
  String get medDetArchived => 'مؤرشف';

  @override
  String get medDetEdit => 'تعديل';

  @override
  String get medDetSecMedicine => 'الدواء';

  @override
  String get medDetSecSchedule => 'الجدول';

  @override
  String get medDetSecSafety => 'السلامة';

  @override
  String get medDetName => 'الاسم';

  @override
  String get medDetStrength => 'التركيز';

  @override
  String get medDetForm => 'الشكل';

  @override
  String get medDetDose => 'الجرعة';

  @override
  String get medDetInstructions => 'التعليمات';

  @override
  String get medDetSource => 'طريقة الإضافة';

  @override
  String get medDetType => 'النوع';

  @override
  String get medDetSummary => 'الملخص';

  @override
  String get medDetMeal => 'الوجبات';

  @override
  String get medDetStarts => 'تاريخ البدء';

  @override
  String get medDetEnds => 'تاريخ الانتهاء';

  @override
  String get medDetNextDose => 'الجرعة القادمة';

  @override
  String medDetNextToday(String time) {
    return 'اليوم $time';
  }

  @override
  String get medDetNextPrn => 'يؤخذ عند الحاجة فقط';

  @override
  String get medDetNextNone => 'لا توجد جرعة خلال الأسابيع الخمسة القادمة';

  @override
  String get medDetSafetyAllergyTitle => 'حساسية مسجلة';

  @override
  String medDetSafetyAllergyBody(String name, String allergens) {
    return '$name يطابق حساسية مسجلة: $allergens.';
  }

  @override
  String get medDetSafetyInteractionTitle => 'تداخل محتمل';

  @override
  String medDetSafetyInteractionBody(String name, String others) {
    return 'قد يتداخل $name مع: $others.';
  }

  @override
  String get medDetSafetyLowTitle => 'مخزون منخفض';

  @override
  String get medDetSafetyLowBody =>
      'الكمية المتبقية قليلة. خطّط لإعادة التعبئة.';

  @override
  String get medDetSafetyNone => 'لم يُعثر على حساسية أو تداخل أو مخزون منخفض.';

  @override
  String get medDetSafetyFailedTitle => 'فحص السلامة غير متاح';

  @override
  String get medDetSafetyFailedBody =>
      'تعذّرت قراءة الحساسية والأدوية الأخرى. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get medDetNotFoundTitle => 'الدواء غير موجود';

  @override
  String get medDetNotFoundBody =>
      'ربما أُزيل هذا الدواء أو ليس لديك صلاحية الوصول إليه.';

  @override
  String get inventoryDecrease => 'تقليل الكمية';

  @override
  String get inventoryIncrease => 'زيادة الكمية';

  @override
  String get inventoryCountField => 'الكمية الحالية';

  @override
  String get inventoryReasonLabel => 'لماذا تغيّر الكمية؟';

  @override
  String get inventoryReasonRefill => 'تمت إعادة التعبئة';

  @override
  String get inventoryReasonCorrection => 'تصحيح الكمية';

  @override
  String get inventoryReasonLost => 'فُقد أو تلف';

  @override
  String inventoryEnoughFor(String days) {
    return 'تكفي لمدة $days';
  }

  @override
  String get inventoryNoEstimate =>
      'تعذّر حساب الأيام المتبقية: الاستخدام اليومي غير معروف.';

  @override
  String get refillTitle => 'تفاصيل تنبيه إعادة التعبئة';

  @override
  String refillUnitsRemaining(String unit) {
    return '$unit متبقية';
  }

  @override
  String get refillRunsOut => 'يُقدَّر نفاده في';

  @override
  String get refillRunOutUnknown => 'تعذّر الحساب: الاستخدام اليومي غير معروف';

  @override
  String get refillStatusLow => 'الكمية المتبقية قليلة';

  @override
  String get refillStatusOk => 'الكمية متوفرة';

  @override
  String get refillYourPharmacy => 'صيدليتك';

  @override
  String get refillMarkRefilled => 'تحديد كمُعاد تعبئته';

  @override
  String get refillCallPharmacy => 'اتصل بالصيدلية';

  @override
  String get pharmacyTitle => 'تفاصيل الصيدلية';

  @override
  String get pharmacyOpenNowBadge => 'مفتوحة الآن';

  @override
  String get pharmacyClosedBadge => 'مغلقة';

  @override
  String pharmacyOpenUntil(String time) {
    return 'مفتوحة حتى $time';
  }

  @override
  String get pharmacyOpenNowText => 'مفتوحة الآن';

  @override
  String get pharmacyClosedText => 'مغلقة';

  @override
  String get pharmacyContact => 'التواصل';

  @override
  String get pharmacyPrimary => 'الصيدلية الرئيسية';

  @override
  String get pharmacyCall => 'اتصال';

  @override
  String get pharmacyDirections => 'الاتجاهات';

  @override
  String get pharmacyLinkedTitle => 'الأدوية المرتبطة';

  @override
  String pharmacyLinkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دواءً',
      few: '$count أدوية',
      two: 'دواءان',
      one: 'دواء واحد',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyNoneLinked => 'لا توجد أدوية مرتبطة';

  @override
  String pharmacyLowIn(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومين',
      one: 'يوم واحد',
    );
    return 'يحتاج $name إلى إعادة تعبئة خلال $_temp0.';
  }

  @override
  String pharmacyLowNow(String name) {
    return '$name على وشك النفاد.';
  }

  @override
  String get pharmacyHoursTitle => 'ساعات العمل';

  @override
  String get pharmacyEditDetails => 'تعديل بيانات الصيدلية';

  @override
  String get pharmacyAddAnother => 'إضافة صيدلية أخرى';

  @override
  String get pharmacyFormEditTitle => 'تعديل الصيدلية';

  @override
  String get pharmacyFormSectionDetails => 'بيانات الصيدلية';

  @override
  String get pharmacyFormName => 'اسم الصيدلية';

  @override
  String get pharmacyFormNameHint => 'مثال: صيدلية النور';

  @override
  String get pharmacyFormPhone => 'رقم الهاتف';

  @override
  String get pharmacyFormPhoneHint => 'مثال: ‎+966 50 123 4567';

  @override
  String get pharmacyFormAddress => 'العنوان (اختياري)';

  @override
  String get pharmacyFormAddressHint => 'الشارع، المدينة';

  @override
  String get pharmacyFormErrNameEmpty => 'أدخل اسم الصيدلية';

  @override
  String get pharmacyFormErrNameShort => 'الاسم قصير جدًا';

  @override
  String get pharmacyFormErrPhoneEmpty => 'أدخل رقم هاتف';

  @override
  String get pharmacyFormErrPhoneShort =>
      'أدخل رقم هاتف صالحًا (7 أرقام على الأقل)';

  @override
  String get pharmacyFormPrimary => 'الصيدلية الرئيسية';

  @override
  String get pharmacyFormPrimaryHelp =>
      'تظهر أولًا وتُستخدم للأدوية غير المرتبطة بصيدلية أخرى.';

  @override
  String get pharmacyFormPrimaryLocked =>
      'هذه هي الصيدلية الرئيسية. لتغييرها، اجعل صيدلية أخرى رئيسية.';

  @override
  String get pharmacyFormLinkTitle => 'الأدوية التي توفرها هذه الصيدلية';

  @override
  String get pharmacyFormLinkHelp =>
      'اختر الأدوية التي تحصل عليها من هذه الصيدلية.';

  @override
  String pharmacyFormSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محددًا',
      few: '$count محددة',
      two: 'محدّدان',
      one: 'محدد 1',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyFormNoMedicines => 'لا توجد أدوية نشطة لربطها بعد';

  @override
  String get pharmacyFormSharedNote =>
      'الأشخاص الذين يمكنهم رؤية هذا الملف يرون هذه البيانات أيضًا.';

  @override
  String get pharmacyFormSave => 'حفظ الصيدلية';

  @override
  String get pharmacyFormSaving => 'جارٍ الحفظ…';

  @override
  String get warnTitleAllergy => 'تحذير من حساسية';

  @override
  String get warnCardAllergy => 'هذا الدواء يطابق حساسية مسجلة';

  @override
  String warnExplainAllergy(String drug, String allergens) {
    return '$drug يطابق حساسية مسجلة: $allergens. قد يسبب تناوله ردّ فعل تحسسيًا.';
  }

  @override
  String get warnDisclaimerAllergy =>
      'هذا الفحص يقارن الأسماء فقط ولا يعرف الأدوية المرتبطة، لذا عدم ظهور تحذير لا يعني انعدام الخطر. استشر طبيبك أو الصيدلي.';

  @override
  String addAllergyDuplicate(String name) {
    return '$name موجود بالفعل في قائمة الحساسية لديك.';
  }

  @override
  String get sideEffectsMedicineUnknown => 'الدواء المرتبط غير موجود';

  @override
  String get sideEffectsDelete => 'حذف السجل';

  @override
  String sideEffectsDeleteTitle(String symptom) {
    return 'حذف $symptom؟';
  }

  @override
  String get sideEffectsDeleteBody =>
      'تُزال من الآثار الجانبية لهذا الملف ولن تظهر في التقارير التي تُنشأ لاحقًا.';

  @override
  String get sideEffectsDeleteConfirm => 'حذف';

  @override
  String get sideEffectsDeleted => 'تم حذف السجل';

  @override
  String get sideEffectsEditNote => 'تعديل الملاحظة';

  @override
  String get sideEffectsNoteHint => 'أضف ملاحظة (اختياري)';

  @override
  String get sideEffectsSaveNote => 'حفظ الملاحظة';

  @override
  String get sideEffectsNoteSaved => 'تم حفظ الملاحظة';

  @override
  String get addSymptomMedsLoadFailed =>
      'تعذّر تحميل أدويتك. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String doctorsCall(String name) {
    return 'الاتصال بـ $name';
  }

  @override
  String get doctorsAppointmentsUnknown => 'افتح القائمة لعرض مواعيدك';

  @override
  String get apptRemindersOff =>
      'تم حفظ الموعد، لكن الإشعارات متوقفة على هذا الهاتف، لذا لن تصدر تذكيراته أي صوت. فعّلها من إعدادات الهاتف.';

  @override
  String get apptRemindersFailed =>
      'تم حفظ الموعد، لكن تعذّر ضبط تذكيراته على هذا الهاتف.';

  @override
  String get apptRemindersPassed =>
      'تم حفظ الموعد. أوقات التذكير التي اخترتها انقضت بالفعل، لذا لم يُضبط أي تذكير.';

  @override
  String get notesDeleteFailed => 'تعذّر الحذف. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get profilesTitle => 'الملفات الشخصية';

  @override
  String profilesManagedTitle(int count) {
    return 'الملفات المُدارة ($count)';
  }

  @override
  String get profilesHint => 'اضغط على ملف للتبديل إليه وإدارة أدويته.';

  @override
  String get profilesEmptyTitle => 'لا توجد ملفات بعد';

  @override
  String get profilesEmptyMessage => 'ستظهر ملفاتك هنا.';

  @override
  String get profilesActive => 'نشط';

  @override
  String profilesMedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دواءً نشطًا',
      few: '$count أدوية نشطة',
      two: 'دواءان نشطان',
      one: 'دواء نشط واحد',
    );
    return '$_temp0';
  }

  @override
  String profilesPermissionsFor(String name) {
    return 'أذونات $name';
  }

  @override
  String get profilesAddInvite => 'إضافة / دعوة فرد من العائلة';

  @override
  String get profilesAccessNote =>
      'ما يمكن لكل شخص رؤيته أو تغييره يعتمد على الأذونات التي تمنحها له. افتح الأذونات في أي ملف لمراجعتها.';

  @override
  String get relSelf => 'أنا';

  @override
  String get relMember => 'فرد من العائلة';

  @override
  String get relMother => 'الأم';

  @override
  String get relFather => 'الأب';

  @override
  String get relSon => 'الابن';

  @override
  String get relDaughter => 'الابنة';

  @override
  String get relOther => 'آخر';

  @override
  String obStepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get obSkip => 'تخطي';

  @override
  String get hpTitle => 'ملفك الصحي';

  @override
  String get hpSubtitle =>
      'اختياري. تُفحص الحساسيات التي تضيفها هنا عند إضافة دواء.';

  @override
  String get hpCommonConditions => 'حالات شائعة';

  @override
  String get hpKnownAllergies => 'الحساسيات المعروفة';

  @override
  String get hpAddOther => 'إضافة حالة أخرى';

  @override
  String get hpAddConditionTitle => 'إضافة حالة';

  @override
  String get hpConditionName => 'اسم الحالة';

  @override
  String get hpConditionHint => 'مثال: التهاب المفاصل';

  @override
  String get hpConditionEmpty => 'الرجاء كتابة اسم الحالة.';

  @override
  String get hpAllergyHint => 'اكتب حساسية (مثال: البنسلين)';

  @override
  String get hpAddAllergy => 'إضافة حساسية';

  @override
  String hpRemoveAllergy(String name) {
    return 'إزالة $name';
  }

  @override
  String hpAllergyDuplicate(String name) {
    return '$name موجودة بالفعل في قائمتك.';
  }

  @override
  String get hpAllergyEmpty => 'اكتب اسم الحساسية أولاً.';

  @override
  String get hpAllergyNote =>
      'يمكنك تحديد النوع والشدة ورد الفعل لاحقًا من شاشة الحساسيات.';

  @override
  String get hpContinue => 'متابعة';

  @override
  String get hpSaving => 'جارٍ الحفظ...';

  @override
  String get hpRetry => 'إعادة المحاولة';

  @override
  String get hpLoadFailed =>
      'تعذّر تحميل بياناتك الصحية. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get hpSaveFailed =>
      'تعذّر حفظ ملفك الصحي. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get hpNoProfile => 'لم يُعثر على ملف لحسابك.';

  @override
  String get hpCondDiabetes => 'السكري';

  @override
  String get hpCondHypertension => 'ارتفاع ضغط الدم';

  @override
  String get hpCondHeartDisease => 'أمراض القلب';

  @override
  String get hpCondThyroid => 'الغدة الدرقية';

  @override
  String get hpCondAsthma => 'الربو';

  @override
  String get hpCondDepression => 'الاكتئاب';

  @override
  String get nsTitle => 'التزم بجدولك';

  @override
  String get nsSubtitle =>
      'اسمح بالإشعارات حتى يذكّرك MedRemind بجرعاتك ومواعيدك.';

  @override
  String get nsBenefitDose => 'تذكيرات الجرعات في أوقاتها المحددة';

  @override
  String get nsBenefitAppointment => 'تذكيرات قبل مواعيدك الطبية';

  @override
  String get nsBenefitRepeat => 'تذكيرات متكررة إذا لم تستجب';

  @override
  String get nsHint =>
      'ليس الآن؟ يمكنك السماح بالإشعارات لاحقًا من إعدادات الهاتف.';

  @override
  String get nsAllow => 'السماح بالإشعارات';

  @override
  String get nsNotNow => 'ليس الآن';

  @override
  String get nsDenied =>
      'الإشعارات متوقفة، لذا لن تصدر تذكيراتك أي صوت. يمكنك تفعيلها لاحقًا من إعدادات الهاتف.';

  @override
  String get nsFailed =>
      'تعذّر طلب إذن الإشعارات. يمكنك السماح بها لاحقًا من إعدادات الهاتف.';

  @override
  String get invTitle => 'دعوة عضو';

  @override
  String get invTypeSection => 'من تريد إضافته؟';

  @override
  String get invTypeAdult => 'دعوة شخص بالغ';

  @override
  String get invTypeAdultSub => 'يستخدم حسابه الخاص ويرى هذا الملف على هاتفه';

  @override
  String get invTypeDependent => 'إنشاء ملف لشخص تعتني به';

  @override
  String get invTypeDependentSub =>
      'لشخص تعتني به، مثل طفل. أنت تدير كل شيء له';

  @override
  String invSharing(String name) {
    return 'المشاركة: $name';
  }

  @override
  String invOnlyOwner(String name) {
    return 'فقط مالك $name يمكنه دعوة أشخاص إليه.';
  }

  @override
  String get invNoProfile => 'اختر ملفًا أولاً.';

  @override
  String get invAccessSection => 'ماذا يمكنه أن يفعل؟';

  @override
  String get invViewer => 'مشاهد';

  @override
  String get invViewerSub =>
      'يمكنه رؤية أدوية وجرعات هذا الملف. لا يمكنه تغيير أي شيء';

  @override
  String get invCaregiver => 'مقدّم رعاية';

  @override
  String get invCaregiverSub =>
      'يمكنه المساعدة في رعاية هذا الملف وفق ما هو مسموح أدناه';

  @override
  String get invPermEdit => 'إضافة الأدوية وتغييرها';

  @override
  String get invPermLog => 'تسجيل الجرعات المأخوذة أو المتخطاة';

  @override
  String get invPermHealth =>
      'رؤية البيانات الصحية (القياسات، الأعراض، الأطباء)';

  @override
  String get invRelationship => 'صلة القرابة (اختياري)';

  @override
  String get invCreate => 'إنشاء رمز دعوة';

  @override
  String get invCreating => 'جارٍ الإنشاء...';

  @override
  String get invCodeTitle => 'رمز الدعوة';

  @override
  String invCodeNote(int days) {
    return 'صالح لمدة $days أيام ولشخص واحد. يمكن لأي شخص يملك هذا الرمز الانضمام حتى يُستخدم، لذا شاركه فقط مع الشخص المقصود.';
  }

  @override
  String get invCopy => 'نسخ الرمز';

  @override
  String get invShare => 'مشاركة';

  @override
  String get invCopied => 'تم نسخ الرمز';

  @override
  String invShareText(String profile, String code) {
    return 'انضم إلى $profile على MedRemind. افتح MedRemind، اذهب إلى الملفات الشخصية، اختر \"الانضمام برمز\" وأدخل: $code';
  }

  @override
  String get invAnother => 'إنشاء رمز آخر';

  @override
  String get invOpenSection => 'الدعوات المفتوحة';

  @override
  String invOpenItem(String role, String date) {
    return '$role · حتى $date';
  }

  @override
  String get invRevoke => 'إلغاء';

  @override
  String invRevokeCode(String code) {
    return 'إلغاء الدعوة $code';
  }

  @override
  String get invRevokeTitle => 'إلغاء هذه الدعوة؟';

  @override
  String get invRevokeBody =>
      'يتوقف الرمز عن العمل. يحتفظ من انضموا بالفعل بوصولهم.';

  @override
  String get invRevoked => 'تم إلغاء الدعوة';

  @override
  String get invFailed => 'تعذّر إنشاء الدعوة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get invRevokeFailed =>
      'تعذّر إلغاء الدعوة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get invLoadFailed => 'تعذّر تحميل دعواتك المفتوحة.';

  @override
  String get invDepName => 'الاسم';

  @override
  String get invDepNameHint => 'مثال: سارة';

  @override
  String get invDepNameEmpty => 'الرجاء إدخال اسم.';

  @override
  String get invDepNote =>
      'الشخص المُعال لا يملك تسجيل دخول. ترى أدويته وتديرها من حسابك.';

  @override
  String get invDepCreate => 'إنشاء الملف';

  @override
  String invDepCreated(String name) {
    return 'تم إنشاء ملف $name';
  }

  @override
  String get invDepFailed =>
      'تعذّر إنشاء الملف. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get profilesJoin => 'الانضمام برمز';

  @override
  String get profilesJoinSub => 'هل دعاك أحد؟ أدخل رمزه';

  @override
  String get joinTitle => 'الانضمام برمز';

  @override
  String get joinHint => 'أدخل رمز الدعوة الذي وصلك.';

  @override
  String get joinCodeLabel => 'رمز الدعوة';

  @override
  String get joinLookUp => 'التحقق من الرمز';

  @override
  String get joinChecking => 'جارٍ التحقق...';

  @override
  String get joinBadCode => 'هذا الرمز غير صالح. يتكون من 12 حرفًا ورقمًا.';

  @override
  String get joinNotFound =>
      'لم يُعثر على دعوة لهذا الرمز. تحقق منه وحاول مرة أخرى.';

  @override
  String get joinOwnInvite =>
      'هذه دعوتك أنت. أرسل الرمز إلى الشخص الذي تريد دعوته.';

  @override
  String get joinUsed => 'تم استخدام هذه الدعوة بالفعل.';

  @override
  String get joinRevoked => 'ألغى المالك هذه الدعوة.';

  @override
  String get joinExpired =>
      'انتهت صلاحية هذه الدعوة. اطلب من المالك دعوة جديدة.';

  @override
  String get joinAlready => 'لديك وصول إلى هذا الملف بالفعل.';

  @override
  String get joinLookupFailed =>
      'تعذّر التحقق من الرمز. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String joinFrom(String name, String profile) {
    return 'دعاك $name إلى ملف $profile';
  }

  @override
  String joinFromUnknown(String profile) {
    return 'تمت دعوتك إلى ملف $profile';
  }

  @override
  String get joinYouCan => 'ستتمكن من:';

  @override
  String get joinCanView => 'رؤية أدوية وجرعات هذا الملف';

  @override
  String get joinCannotChange => 'لن تتمكن من تغيير أي شيء';

  @override
  String joinUntil(String date) {
    return 'صالحة حتى $date';
  }

  @override
  String get joinAccept => 'قبول والانضمام';

  @override
  String get joinJoining => 'جارٍ الانضمام...';

  @override
  String get joinFailed =>
      'تعذّر الانضمام. ربما استُخدمت الدعوة للتو أو أن الملف ممتلئ. حاول مرة أخرى أو اطلب رمزًا جديدًا.';

  @override
  String joinDone(String profile) {
    return 'انضممت إلى ملف $profile';
  }

  @override
  String get joinOpen => 'فتح هذا الملف';

  @override
  String get joinDoneButton => 'تم';

  @override
  String get mpTitle => 'الأذونات';

  @override
  String mpSubtitle(String name) {
    return 'الأشخاص الذين لديهم وصول إلى $name';
  }

  @override
  String mpEmpty(String name) {
    return 'لا أحد آخر لديه وصول إلى $name بعد.';
  }

  @override
  String get mpEmptyHint => 'ادعُ شخصًا لمشاركة هذا الملف.';

  @override
  String get mpInvite => 'دعوة شخص';

  @override
  String get mpMemberFallback => 'عضو';

  @override
  String mpJoined(String date) {
    return 'انضم في $date';
  }

  @override
  String get mpReadOnly => 'للقراءة فقط';

  @override
  String mpOnlyOwner(String name) {
    return 'فقط مالك $name يمكنه تغيير من لديه وصول.';
  }

  @override
  String get mpLoadFailed =>
      'تعذّر تحميل الأشخاص الذين لديهم وصول. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String mpEditTitle(String name) {
    return 'وصول $name';
  }

  @override
  String get mpSave => 'حفظ التغييرات';

  @override
  String get mpSaving => 'جارٍ الحفظ...';

  @override
  String get mpSaved => 'تم تحديث الوصول';

  @override
  String get mpSaveFailed =>
      'تعذّر حفظ التغييرات. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get mpRemove => 'إزالة الوصول';

  @override
  String mpRemoveTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String mpRemoveBody(String name, String profile) {
    return 'سيفقد $name الوصول إلى $profile فورًا. ما سجّله يبقى في الملف.';
  }

  @override
  String mpRemoved(String name) {
    return 'لم يعد $name يملك وصولًا';
  }

  @override
  String get mpRemoveFailed =>
      'تعذّرت إزالة الوصول. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get leaveAction => 'مغادرة الملف';

  @override
  String leaveTooltip(String name) {
    return 'مغادرة $name';
  }

  @override
  String leaveTitle(String name) {
    return 'مغادرة $name؟';
  }

  @override
  String leaveBody(String name) {
    return 'ستفقد الوصول إلى $name فورًا. للعودة، يجب أن يدعوك المالك مرة أخرى.';
  }

  @override
  String leaveDone(String name) {
    return 'غادرت $name';
  }

  @override
  String get leaveFailed =>
      'تعذّرت مغادرة الملف. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get fsTitle => 'تواصل مع عائلتك';

  @override
  String get fsSubtitle =>
      'شارك أدويتك مع أحد أفراد العائلة أو مقدّم رعاية، أو انضم إلى ملف شخص آخر. يمكنك فعل ذلك لاحقًا من الملفات الشخصية.';

  @override
  String get fsInviteTitle => 'دعوة مقدّم رعاية أو فرد من العائلة';

  @override
  String get fsInviteSub => 'تحصل على رمز لتعطيه لهم. يُدخلونه على هاتفهم';

  @override
  String get fsFinish => 'إنهاء الإعداد';

  @override
  String communityAvatarOption(int n) {
    return 'الصورة الرمزية $n';
  }

  @override
  String get communityRulesNote =>
      'كن لطيفًا. لا تقدّم نصيحة طبية ولا تطلبها. يمكن الإبلاغ عن المنشورات، وقد يزيل المشرفون ما يخالف هذه القواعد.';

  @override
  String get communityLoadMore => 'تحميل المزيد';

  @override
  String get communityRefreshFailed =>
      'تعذر التحديث. تظهر المنشورات التي حُمّلت سابقًا.';

  @override
  String get communityAllBlocked => 'المنشورات هنا من أشخاص حظرتهم.';

  @override
  String get communityPostUnconfirmed =>
      'لم نتمكن من تأكيد منشورك. قد يُرسل عند عودة الاتصال، لذا تحقق من المجموعة قبل النشر مرة أخرى.';

  @override
  String get communityDiscardTitle => 'تجاهل ما كتبته؟';

  @override
  String get communityDiscard => 'تجاهل';

  @override
  String get communityKeepWriting => 'متابعة الكتابة';

  @override
  String get communityMoreOptions => 'خيارات إضافية';

  @override
  String get communityCommentUnconfirmed =>
      'لم نتمكن من تأكيد تعليقك. قد يُرسل عند عودة الاتصال، لذا تحقق من التعليقات قبل إرساله مرة أخرى.';

  @override
  String get communityCommentsAllBlocked => 'التعليقات هنا من أشخاص حظرتهم.';

  @override
  String get communitySavedAllBlocked => 'منشوراتك المحفوظة من أشخاص حظرتهم.';

  @override
  String get communityDismissTitle => 'تجاهل هذه البلاغات؟';

  @override
  String get communityDismissBody =>
      'يبقى المنشور أو التعليق. تُزال البلاغات ولا يمكن استعادتها.';

  @override
  String get communityDismissHiddenBody =>
      'سيبقى هذا المنشور مخفيًا. دون بلاغ لن يمكنك إظهاره من هنا مجددًا. لإظهاره، ألغِ ثم اختر إظهاره أولًا.';

  @override
  String get splashTagline => 'صحتك. عائلتك. في الوقت المحدد.';

  @override
  String get splashFooter => '© 2026 MedRemind · آمن وخاص';

  @override
  String get onboardTitle1 => 'لا تفوّت أي جرعة';

  @override
  String get onboardBody1 => 'تذكيرات لكل دواء، لك ولعائلتك.';

  @override
  String get onboardTitle2 => 'ابقَ على المسار';

  @override
  String get onboardBody2 => 'جدول أدوية بسيط وواضح، كل يوم.';

  @override
  String get onboardTitle3 => 'اعتنِ بعائلتك';

  @override
  String get onboardBody3 => 'أدر تذكيرات أحبائك من مكان واحد.';

  @override
  String get onboardTitle4 => 'صحتك بشكل أبسط';

  @override
  String get onboardBody4 => 'ابنِ عادات صحية بتذكيرات تناسب روتينك.';

  @override
  String get onboardNext => 'التالي';

  @override
  String get onboardStart => 'ابدأ الآن';

  @override
  String get onboardSkip => 'تخطٍّ';

  @override
  String onboardPage(int page, int total) {
    return 'الصفحة $page من $total';
  }

  @override
  String get appBlockedStoreError =>
      'تعذر فتح المتجر. افتح متجر التطبيقات وحدّث MedRemind.';

  @override
  String get appBlockedStillBlocked =>
      'لم يتغير شيء بعد. يرجى المحاولة لاحقًا.';

  @override
  String get aiConsentLater =>
      'إذا أضيفت إجابات مكتوبة بالذكاء الاصطناعي لاحقًا، فسنطلب موافقتك مرة أخرى أولًا.';

  @override
  String get aiChatSend => 'إرسال';

  @override
  String get aiLabelBoxed => 'تحذير مؤطر';

  @override
  String get aiLabelUses => 'دواعي الاستعمال';

  @override
  String get aiLabelDoNotUse => 'لا تستخدمه إذا';

  @override
  String get aiLabelWarnings => 'تحذيرات';

  @override
  String get aiLabelSideEffects => 'الآثار الجانبية';

  @override
  String get aiLabelInteractions => 'التفاعلات الدوائية';

  @override
  String get aiLabelStorage => 'التخزين';

  @override
  String get aiLabelEnglish => 'نص النشرة الرسمية باللغة الإنجليزية.';

  @override
  String get aiHistoryDeleteUnconfirmed =>
      'تعذر تأكيد الحذف. تحقق من اتصالك وافتح هذه القائمة مرة أخرى.';

  @override
  String aiChatAssumedMedicine(String name) {
    return 'هذه المعلومات عن $name، الدواء الموجود في قائمتك. لدواء آخر، اسأل الصيدلي.';
  }

  @override
  String get notifActionTaken => 'تم أخذها';

  @override
  String get notifActionSkip => 'تخطي';

  @override
  String get notifActionSnooze => 'غفوة';

  @override
  String get notifChannelDoseQuiet => 'تذكيرات المنبهات دون رد';

  @override
  String get notifChannelDose => 'تذكيرات الجرعات';

  @override
  String get notifChannelDoseDesc => 'تذكيرات الأدوية المجدولة';

  @override
  String get accountPurgeLoginRemains =>
      'تم حذف بياناتك وتسجيل خروجك، لكن تعذّر حذف بيانات الدخول (البريد الإلكتروني وكلمة المرور). يرجى التواصل مع الدعم لإزالتها.';

  @override
  String get scanCameraDenied => 'الوصول إلى الكاميرا غير مسموح';

  @override
  String get scanOpenSettings => 'فتح الإعدادات';

  @override
  String get photoTitle => 'صورة الملف الشخصي';

  @override
  String get photoSubtitle => 'تُحفظ الصورة على هذا الهاتف.';

  @override
  String get photoGallery => 'اختيار من المعرض';

  @override
  String get photoGalleryHint => 'اختر صورة من هذا الهاتف';

  @override
  String get photoCamera => 'التقاط صورة';

  @override
  String get photoCameraHint => 'استخدام الكاميرا';

  @override
  String get photoRemove => 'إزالة الصورة';

  @override
  String get photoRemoveHint => 'عرض الأيقونة الافتراضية';

  @override
  String get photoUpdated => 'تم تحديث صورة الملف الشخصي';

  @override
  String get photoRemoved => 'تمت إزالة صورة الملف الشخصي';

  @override
  String get photoUpdateFailed => 'تعذر تحديث الصورة. حاول مرة أخرى.';

  @override
  String get photoRemoveFailed => 'تعذرت إزالة الصورة. حاول مرة أخرى.';

  @override
  String get photoAccessDenied =>
      'لم يُسمح بالوصول. يمكنك السماح به من إعدادات الهاتف.';

  @override
  String get passwordShow => 'إظهار كلمة المرور';

  @override
  String get passwordHide => 'إخفاء كلمة المرور';

  @override
  String get loadingLabel => 'جارٍ التحميل';
}
