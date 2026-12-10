// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get adherenceTitle => 'अनुपालन विवरण';

  @override
  String get adherenceExport => 'निर्यात';

  @override
  String get adherenceRange7 => '7 दिन';

  @override
  String get adherenceRange30 => '30 दिन';

  @override
  String get adherenceRange90 => '90 दिन';

  @override
  String get adherenceRangeCustom => 'कस्टम';

  @override
  String get adherenceOverall => 'कुल अनुपालन';

  @override
  String get adherenceLast7 => 'पिछले 7 दिन';

  @override
  String get adherenceLast30 => 'पिछले 30 दिन';

  @override
  String get adherenceLast90 => 'पिछले 90 दिन';

  @override
  String adherenceCustomRange(String from, String to) {
    return '$from - $to';
  }

  @override
  String get adherenceAllMedications => 'सभी दवाएँ';

  @override
  String adherenceVsPrevious(String change) {
    return 'पिछली अवधि की तुलना में $change';
  }

  @override
  String adherenceGoal(int percent) {
    return 'लक्ष्य $percent%';
  }

  @override
  String get adherenceTaken => 'ली गई';

  @override
  String get adherenceMissed => 'छूटी';

  @override
  String get adherenceSkipped => 'छोड़ी गई';

  @override
  String get adherencePerMedication => 'प्रति दवा';

  @override
  String get adherenceNoData => 'अनुपालन का कोई डेटा नहीं';

  @override
  String get adherenceFilterTooltip => 'दवा फ़िल्टर करें';

  @override
  String get adherenceAllMeds => 'सभी';

  @override
  String get adherenceExportView => 'इस दृश्य को रिपोर्ट में निर्यात करें';

  @override
  String adherenceTakenCount(int count) {
    return '$count ली गई';
  }

  @override
  String adherenceMissedCount(int count) {
    return '$count छूटी';
  }

  @override
  String adherenceSkippedCount(int count) {
    return '$count छोड़ी गई';
  }

  @override
  String get missedReasonTitle => 'छूटी खुराक';

  @override
  String get missedReasonQuestion => 'यह खुराक क्यों छूटी?';

  @override
  String get missedReasonHelp =>
      'इससे पैटर्न समझने और आपकी दिनचर्या सुधारने में मदद मिलती है।';

  @override
  String get missedReasonForgot => 'भूल गया';

  @override
  String get missedReasonSideEffect => 'साइड इफ़ेक्ट';

  @override
  String get missedReasonRanOut => 'दवा खत्म हो गई';

  @override
  String get missedReasonOther => 'अन्य';

  @override
  String get missedReasonOtherHint => 'लिखें कि यह खुराक क्यों छूटी...';

  @override
  String get missedReasonNotesLabel => 'अतिरिक्त नोट (वैकल्पिक)';

  @override
  String get missedReasonNotesHint =>
      'इस खुराक के छूटने के बारे में और जानकारी जोड़ें...';

  @override
  String get missedReasonSave => 'कारण सहेजें';

  @override
  String get missedReasonSkip => 'अभी छोड़ें';

  @override
  String get missedReasonPick => 'कोई कारण चुनें या अन्य चुनें।';

  @override
  String get missedReasonTypeIt => 'कृपया कारण लिखें।';

  @override
  String get missedReasonBarrier => 'छूटी खुराक का कारण बंद करें';

  @override
  String get missedReasonClose => 'बंद करें';

  @override
  String get calendarTitle => 'कैलेंडर';

  @override
  String get calendarMonth => 'महीना';

  @override
  String get calendarWeek => 'सप्ताह';

  @override
  String get calendarToday => 'आज';

  @override
  String get calendarLegendTaken => 'ली गई';

  @override
  String get calendarLegendPartial => 'आंशिक';

  @override
  String get calendarLegendMissed => 'छूटी';

  @override
  String calendarTodayDate(String date) {
    return 'आज · $date';
  }

  @override
  String calendarDoseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खुराकें',
      one: '1 खुराक',
    );
    return '$_temp0';
  }

  @override
  String get calendarViewReport => 'पूरी अनुपालन रिपोर्ट देखें';

  @override
  String get calendarNoDoses => 'इस दिन के लिए कोई खुराक निर्धारित नहीं है';

  @override
  String get calendarNoProfileTitle => 'कोई प्रोफ़ाइल नहीं मिली';

  @override
  String get calendarNoProfileBody =>
      'अपना कैलेंडर देखने के लिए लॉग इन करें या प्रोफ़ाइल चुनें।';

  @override
  String calendarReasonSaved(String reason) {
    return 'कारण सहेजा गया: $reason';
  }

  @override
  String get calendarTapAddReason =>
      'छूटी खुराक का कारण जोड़ने के लिए टैप करें';

  @override
  String get calendarTapUpdateReason =>
      'छूटी खुराक का कारण बदलने के लिए टैप करें';

  @override
  String get calendarStatusTaken => 'ली गई';

  @override
  String get calendarStatusMissed => 'छूटी';

  @override
  String get calendarStatusPending => 'बाकी';

  @override
  String get calendarStatusUpcoming => 'आगामी';

  @override
  String get calendarPreviousTooltip => 'पिछला';

  @override
  String get calendarNextTooltip => 'अगला';

  @override
  String get addSymptomTitle => 'लक्षण जोड़ें';

  @override
  String get addSymptomNameLabel => 'लक्षण का नाम';

  @override
  String get addSymptomNameHint => 'जैसे सिरदर्द, मतली, चक्कर';

  @override
  String get symptomChipNausea => 'मतली';

  @override
  String get symptomChipHeadache => 'सिरदर्द';

  @override
  String get symptomChipDizziness => 'चक्कर';

  @override
  String get symptomChipFatigue => 'थकान';

  @override
  String get symptomChipStomach => 'पेट की गड़बड़ी';

  @override
  String get addSymptomSeverityLabel => 'गंभीरता का स्तर';

  @override
  String addSymptomLevel(int level) {
    return 'स्तर $level / 5';
  }

  @override
  String get addSymptomSev1 => 'बहुत हल्का';

  @override
  String get addSymptomSev2 => 'हल्का';

  @override
  String get addSymptomSev3 => 'मध्यम';

  @override
  String get addSymptomSev4 => 'काफ़ी';

  @override
  String get addSymptomSev5 => 'गंभीर';

  @override
  String get addSymptomMedicationLabel => 'जुड़ी हुई दवा';

  @override
  String get addSymptomMedicationHelp =>
      'चुनें कि यह लक्षण किस दवा से जुड़ा है';

  @override
  String get addSymptomNotesLabel => 'नोट (वैकल्पिक)';

  @override
  String get addSymptomNotesHint =>
      'इस लक्षण के बारे में कोई और जानकारी (जैसे शुरुआत, खाने के साथ)...';

  @override
  String get addSymptomSave => 'लक्षण सहेजें';

  @override
  String get addAllergyThisAllergen => 'इस चीज़';

  @override
  String get addAllergyTitle => 'एलर्जी जोड़ें';

  @override
  String get addAllergyCritical => 'गंभीर सुरक्षा रिकॉर्ड';

  @override
  String get addAllergyRequired => 'आवश्यक';

  @override
  String get addAllergySearchHint => 'कोई एलर्जी-कारक लिखें, या दवाएँ खोजें…';

  @override
  String addAllergySubBrandGeneric(String generic) {
    return 'ब्रांड • जेनेरिक: $generic';
  }

  @override
  String get addAllergySubIngredient => 'सक्रिय घटक';

  @override
  String get addAllergySubMedication => 'दवा';

  @override
  String get addAllergyReactionLabel => 'प्रतिक्रिया का विवरण';

  @override
  String get addAllergyOptional => 'वैकल्पिक';

  @override
  String get addAllergyReactionHint =>
      'लक्षण, पहले की घटनाएँ या शुरुआत का समय बताएँ...';

  @override
  String get addAllergySeverityLabel => 'गंभीरता का स्तर';

  @override
  String get addAllergyTypeLabel => 'एलर्जी का प्रकार';

  @override
  String get allergyCategoryMedication => 'दवा';

  @override
  String get allergyCategoryFood => 'खाना';

  @override
  String get allergyCategoryEnvironmental => 'वातावरण';

  @override
  String get allergyCategoryOther => 'अन्य';

  @override
  String get addAllergyGuardTitle => 'एलर्जी जाँच';

  @override
  String addAllergyGuardBody(String allergen) {
    return 'दवा का नाम $allergen से मिलाया जाता है, जब आप उसे जोड़ते हैं और जब खोलते हैं।';
  }

  @override
  String get addAllergySave => 'एलर्जी सहेजें';

  @override
  String get addAllergyCancel => 'रद्द करें';

  @override
  String addAllergySaved(String name) {
    return '$name आपकी एलर्जी सूची में सहेजी गई';
  }

  @override
  String get sideEffectsTitle => 'साइड इफ़ेक्ट';

  @override
  String sideEffectsThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'इस महीने $count प्रविष्टियाँ',
      one: 'इस महीने 1 प्रविष्टि',
    );
    return '$_temp0';
  }

  @override
  String get sideEffectsSeverityTitle => 'गंभीरता';

  @override
  String get sideEffectSeverityMild => 'हल्का';

  @override
  String get sideEffectSeverityModerate => 'मध्यम';

  @override
  String get sideEffectSeveritySevere => 'गंभीर';

  @override
  String sideEffectSeverityLabel(String name, int level) {
    return '$name ($level/5)';
  }

  @override
  String sideEffectsToday(String time) {
    return 'आज, $time';
  }

  @override
  String sideEffectsYesterday(String time) {
    return 'कल, $time';
  }

  @override
  String get sideEffectsEmpty => 'कोई साइड इफ़ेक्ट दर्ज नहीं है';

  @override
  String get sideEffectsAddTooltip => 'साइड इफ़ेक्ट जोड़ें';

  @override
  String get sideEffectsTapHint =>
      'विवरण देखने के लिए किसी प्रविष्टि पर टैप करें';

  @override
  String get sideEffectsExportTitle => 'डॉक्टर के लिए सारांश निर्यात करें';

  @override
  String get sideEffectsExportBody =>
      'अपने साइड इफ़ेक्ट की PDF रिपोर्ट बनाएँ और डॉक्टर के साथ साझा करें।';

  @override
  String get sideEffectsExportButton => 'निर्यात';

  @override
  String get sideEffectsDetailMedicine => 'दवा';

  @override
  String get sideEffectsDetailWhen => 'कब';

  @override
  String get sideEffectsDetailNote => 'नोट';

  @override
  String get sideEffectsDetailNoNote => 'कोई नोट नहीं';

  @override
  String allergiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एलर्जी दर्ज हैं',
      one: '1 एलर्जी दर्ज है',
    );
    return '$_temp0';
  }

  @override
  String get allergiesEmpty => 'कोई एलर्जी दर्ज नहीं है';

  @override
  String get allergiesSafetyNote =>
      'दवा का नाम इस सूची से मिलाया जाता है, जब आप उसे जोड़ते हैं और जब खोलते हैं। संबंधित दवाएँ (जैसे उसी परिवार की कोई और एंटीबायोटिक) पहचानी नहीं जातीं: अपने डॉक्टर या फ़ार्मासिस्ट से पूछें।';

  @override
  String allergiesAdded(String date) {
    return '$date को जोड़ी गई';
  }

  @override
  String get allergySeverityMild => 'हल्की';

  @override
  String get allergySeverityModerate => 'मध्यम';

  @override
  String get allergySeverityHigh => 'गंभीर';

  @override
  String allergiesSeverityLine(String severity) {
    return 'गंभीरता: $severity';
  }

  @override
  String allergiesSeverityWithSymptoms(String severity, String symptoms) {
    return 'गंभीरता: $severity — $symptoms';
  }

  @override
  String get allergiesOtherTitle =>
      'क्या आपको दवा के अलावा किसी चीज़ से एलर्जी है?';

  @override
  String get allergiesOtherBody =>
      'आप यहाँ खाने, वातावरण और अन्य चीज़ों की संवेदनशीलता भी दर्ज कर सकते हैं।';

  @override
  String get allergiesAddNew => 'नई एलर्जी जोड़ें';

  @override
  String get allergiesTapHint =>
      'बदलने या हटाने के लिए किसी एलर्जी पर टैप करें';

  @override
  String get allergySheetEditTitle => 'एलर्जी बदलें';

  @override
  String get allergySheetAddTitle => 'एलर्जी जोड़ें';

  @override
  String get allergySheetNote =>
      'इस नाम की दवा जोड़ते या खोलते समय चेतावनी दी जाती है।';

  @override
  String get allergySheetNameLabel => 'एलर्जी पैदा करने वाली चीज़ का नाम';

  @override
  String get allergySheetSeverityLabel => 'प्रतिक्रिया की गंभीरता';

  @override
  String get allergySheetSymptomsLabel => 'देखे गए लक्षण';

  @override
  String get allergySheetNameHint => 'जैसे पेनिसिलिन, मूँगफली, लेटेक्स';

  @override
  String get allergySheetSymptomsHint =>
      'जैसे चकत्ते, सूजन, साँस लेने में कठिनाई';

  @override
  String get allergySheetNameRequired =>
      'कृपया एलर्जी पैदा करने वाली चीज़ का नाम लिखें।';

  @override
  String get allergySheetSave => 'बदलाव सहेजें';

  @override
  String get allergySheetSaveNew => 'एलर्जी सहेजें';

  @override
  String get allergySheetRemove => 'यह एलर्जी हटाएँ';

  @override
  String allergyRemoveTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get allergyRemoveBody => 'यह इस प्रोफ़ाइल की एलर्जी सूची से हट जाएगी।';

  @override
  String get allergyRemoveConfirm => 'हटाएँ';

  @override
  String medsDiscontinueTitle(String name) {
    return '$name बंद करें?';
  }

  @override
  String get medsDiscontinueBody =>
      'यह संग्रहीत में चली जाएगी। आप इसे वहाँ देख सकते हैं, लेकिन यह अब याद नहीं दिलाएगी और सक्रिय दवाओं में नहीं दिखेगी।';

  @override
  String get medsDiscontinueReasonLabel => 'कारण (वैकल्पिक)';

  @override
  String get medsDiscontinueReasonHint => 'जैसे: कोर्स पूरा हुआ, दवा बदली गई';

  @override
  String get medsDiscontinuedByUser => 'आपने बंद किया';

  @override
  String get medsClearSearch => 'खोज साफ़ करें';

  @override
  String medsNextTomorrow(String time) {
    return 'अगली: कल, $time';
  }

  @override
  String medsNextOn(String day, String time) {
    return 'अगली: $day, $time';
  }

  @override
  String get inventoryCountNotSet => 'मात्रा सेट नहीं है';

  @override
  String get inventoryCountNotSetHelp =>
      'अपनी आपूर्ति देखने के लिए बताएँ कितनी हैं।';

  @override
  String get inventorySetCount => 'सेट करें';

  @override
  String get medsNoMatches => 'आपकी खोज से कोई दवा मेल नहीं खाती।';

  @override
  String get medsNoProfile =>
      'कोई प्रोफ़ाइल नहीं मिली। कृपया फिर से साइन इन करें।';

  @override
  String get addMedStockTitle => 'स्टॉक में';

  @override
  String get addMedStockLabel => 'अभी आपके पास कितनी हैं?';

  @override
  String get addMedStockHint => 'जैसे, 30';

  @override
  String get addMedStockHelp =>
      'इन्वेंटरी इसका उपयोग आपकी असली मात्रा दिखाने और ख़त्म होने से पहले चेतावनी देने के लिए करती है। इसे बाद में इन्वेंटरी में बदल सकते हैं।';

  @override
  String get addMedStockTooBig => '100000 तक की संख्या दर्ज करें।';

  @override
  String get addMedStockSaveFailed =>
      'दवा सहेज ली गई, पर उसकी मात्रा सहेजी नहीं जा सकी। इसे इन्वेंटरी में सेट करें।';

  @override
  String get pharmacyEmpty =>
      'अभी कोई फार्मेसी सहेजी नहीं है। फार्मेसी जोड़ें ताकि कॉल कर सकें और देख सकें कि कौन सी दवाएँ वहाँ से मिलती हैं।';

  @override
  String get pharmacyAdd => 'फार्मेसी जोड़ें';

  @override
  String get pharmacySaved => 'फार्मेसी की जानकारी सहेजी गई';

  @override
  String get pharmacySaveFailed => 'फार्मेसी सहेजी नहीं जा सकी।';

  @override
  String get pharmacyCannotOpenPhone => 'इस नंबर के लिए फ़ोन ऐप नहीं खुल सका।';

  @override
  String get pharmacyCannotOpenMaps => 'मैप नहीं खुल सका।';

  @override
  String get pharmacyNoAddress =>
      'इस फार्मेसी का पता सहेजा नहीं है। पता जोड़ने के लिए संपादित करें।';

  @override
  String get refillNoPharmacy => 'कोई फार्मेसी सहेजी नहीं';

  @override
  String get refillSaveFailed => 'रीफ़िल सहेजा नहीं जा सका।';

  @override
  String refillMarked(String name) {
    return '$name को रीफ़िल के रूप में चिह्नित किया गया';
  }

  @override
  String get inventoryEmpty =>
      'अभी कोई दवा नहीं है। स्टॉक देखने के लिए दवा जोड़ें।';

  @override
  String get inventoryCountSaveFailed =>
      'नई गिनती सहेजी नहीं जा सकी। कृपया फिर कोशिश करें।';

  @override
  String get signupTitle => 'खाता बनाएँ';

  @override
  String get signupSubtitle => 'आज ही अपनी सेहत की यात्रा शुरू करें';

  @override
  String get signupNameLabel => 'पूरा नाम';

  @override
  String get signupNameHint => 'प्रिया शर्मा';

  @override
  String get signupEmailLabel => 'ईमेल पता';

  @override
  String get signupEmailHint => 'priya@email.com';

  @override
  String get signupPasswordLabel => 'पासवर्ड';

  @override
  String get signupPasswordHint => '8-64 अक्षर';

  @override
  String get signupNameRequired => 'अपना नाम दर्ज करें।';

  @override
  String get signupPasswordRule => '8 से 64 अक्षरों का उपयोग करें।';

  @override
  String get signupStrengthWeak => 'कमज़ोर';

  @override
  String get signupStrengthGood => 'अच्छा';

  @override
  String get signupStrengthStrong => 'मज़बूत';

  @override
  String get signupButton => 'खाता बनाएँ';

  @override
  String get signupCreating => 'खाता बनाया जा रहा है...';

  @override
  String get signupHaveAccount => 'पहले से खाता है?';

  @override
  String get signupLogIn => 'लॉग इन करें';

  @override
  String get signupEmailInUse =>
      'इस ईमेल से पहले से एक खाता है। लॉग इन करके देखें।';

  @override
  String get signupWeakPassword =>
      'यह पासवर्ड बहुत कमज़ोर है। कोई मज़बूत पासवर्ड चुनें।';

  @override
  String signupAgree(String terms, String privacy) {
    return 'मैं $terms और $privacy से सहमत हूँ';
  }

  @override
  String get loginTitle => 'वापसी पर स्वागत है';

  @override
  String get loginSubtitle =>
      'अपनी सेहत की यात्रा जारी रखने के लिए लॉग इन करें';

  @override
  String get loginEmailHint => 'ईमेल पता';

  @override
  String get loginPasswordHint => 'पासवर्ड';

  @override
  String get loginEmailRequired => 'अपना ईमेल पता दर्ज करें।';

  @override
  String get loginPasswordRequired => 'अपना पासवर्ड दर्ज करें।';

  @override
  String get loginForgot => 'पासवर्ड भूल गए?';

  @override
  String get loginButton => 'लॉग इन करें';

  @override
  String get loginLoggingIn => 'लॉग इन हो रहा है...';

  @override
  String get loginNoAccount => 'खाता नहीं है?';

  @override
  String get loginSignUp => 'साइन अप करें';

  @override
  String get loginWelcomeBack => 'वापसी पर स्वागत है!';

  @override
  String get loginBadCredentials => 'ईमेल या पासवर्ड गलत है।';

  @override
  String get loginNotVerified =>
      'आपका ईमेल अभी सत्यापित नहीं है। अपना इनबॉक्स देखें।';

  @override
  String get loginTooManyAttempts =>
      'बहुत अधिक प्रयास। कुछ मिनट रुककर फिर कोशिश करें।';

  @override
  String get loginAccountDisabled =>
      'यह खाता अक्षम कर दिया गया है। कृपया सहायता से संपर्क करें।';

  @override
  String get loginResendAction => 'ईमेल दोबारा भेजें';

  @override
  String get resendTitle => 'सत्यापन ईमेल दोबारा भेजें';

  @override
  String get resendBody => 'हम सत्यापन लिंक दोबारा यहाँ भेजेंगे:';

  @override
  String get resendPasswordPrompt => 'पुष्टि के लिए अपना पासवर्ड दर्ज करें:';

  @override
  String get resendCancel => 'रद्द करें';

  @override
  String get resendConfirm => 'दोबारा भेजें';

  @override
  String get resendSent => 'सत्यापन ईमेल भेज दिया गया! अपना इनबॉक्स देखें।';

  @override
  String get alarmSoundStop => 'आवाज़ बंद करें';

  @override
  String get notifChannelDoseAppSound => 'दवा अलार्म (ऐप की आवाज़)';

  @override
  String get alarmSoundRinging => 'दवा का अलार्म बज रहा है';

  @override
  String get notifChannelAlarmSound => 'अलार्म की आवाज़';

  @override
  String get schedEditTime => 'समय बदलें';

  @override
  String get schedEditTimeHint => 'किसी समय को बदलने के लिए उस पर टैप करें।';

  @override
  String get pillColorWhite => 'सफ़ेद';

  @override
  String get pillColorYellow => 'पीला';

  @override
  String get pillColorPink => 'गुलाबी';

  @override
  String get pillColorBlue => 'नीला';

  @override
  String get pillColorOrange => 'नारंगी';

  @override
  String get pillColorRed => 'लाल';

  @override
  String get pillColorGreen => 'हरा';

  @override
  String get addMedStepDetails => 'चरण 3 में से 2 · विवरण';

  @override
  String get addMedStepReview => 'चरण 3 में से 3 · समीक्षा';

  @override
  String get addMedDetailsSection => 'दवा का विवरण';

  @override
  String get addMedCatalogBadge => 'कैटलॉग में';

  @override
  String get addMedCatalogMatch => 'दवा कैटलॉग से मेल खाती है';

  @override
  String addMedAlsoKnownAs(String names) {
    return 'इसे $names भी कहते हैं';
  }

  @override
  String get addMedNameLabel => 'दवा का नाम';

  @override
  String get addMedUnitMenu => 'मात्रा की इकाई';

  @override
  String get addMedFormTitle => 'दवा का रूप';

  @override
  String get addMedColorTitle => 'रंग (वैकल्पिक)';

  @override
  String get addMedOptional => 'वैकल्पिक';

  @override
  String get addMedInstructionsHint => 'जैसे नाश्ते के बाद खाने के साथ लें';

  @override
  String get addMedSafetyTitle => 'स्वचालित सुरक्षा जाँच';

  @override
  String get addMedSafetyBody =>
      'सहेजने पर, इस दवा की जाँच इस प्रोफ़ाइल की दूसरी दवाओं और एलर्जी से की जाती है।';

  @override
  String get addMedContinueSchedule => 'शेड्यूल पर जाएँ';

  @override
  String get addMedSaveMedicine => 'दवा सहेजें';

  @override
  String get familySomeone => 'कोई';

  @override
  String get familyChannelName => 'परिवार की ख़बरें';

  @override
  String get familyChannelDesc => 'जब कोई आपकी साझा प्रोफ़ाइल से जुड़े';

  @override
  String get familyJoinedTitle => 'परिवार का नया सदस्य';

  @override
  String familyJoinedBody(String name, String profile) {
    return '$name आपके आमंत्रण कोड से $profile की प्रोफ़ाइल से जुड़ गए।';
  }

  @override
  String profilesSharedWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोगों के साथ साझा',
      one: '1 व्यक्ति के साथ साझा',
    );
    return '$_temp0';
  }

  @override
  String get accessReadOnly =>
      'आप यह प्रोफ़ाइल देख सकते हैं, लेकिन बदल नहीं सकते।';

  @override
  String get authOr => 'या';

  @override
  String get authContinueGoogle => 'Google के साथ जारी रखें';

  @override
  String get verifyTitle => 'अपना ईमेल सत्यापित करें';

  @override
  String verifyBody(String email) {
    return 'हमने $email पर सत्यापन लिंक भेजा है। ईमेल खोलें, लिंक पर टैप करें, फिर यहाँ वापस आएँ।';
  }

  @override
  String verifyBodyNotSent(String email) {
    return 'आपका खाता बन गया, लेकिन हम $email पर सत्यापन लिंक नहीं भेज सके। \"लिंक फिर से भेजें\" पर टैप करें।';
  }

  @override
  String get verifySpamHint => 'नहीं मिला? स्पैम या जंक फ़ोल्डर देखें।';

  @override
  String get verifyCheckButton => 'मैंने सत्यापित कर लिया';

  @override
  String get verifyNotYet => 'अभी सत्यापित नहीं हुआ। पहले ईमेल का लिंक खोलें।';

  @override
  String get verifyResend => 'लिंक फिर से भेजें';

  @override
  String verifyResendWait(int seconds) {
    return '$seconds सेकंड में फिर से भेजें';
  }

  @override
  String get verifyBackToLogin => 'लॉग इन पर वापस जाएँ';

  @override
  String get verifyDone =>
      'ईमेल सत्यापित हो गया। जारी रखने के लिए लॉग इन करें।';

  @override
  String get resendAlreadyVerified =>
      'यह ईमेल पहले से सत्यापित है। आप लॉग इन कर सकते हैं।';

  @override
  String get resetTitle => 'पासवर्ड रीसेट करें';

  @override
  String get resetSubtitle =>
      'अपना ईमेल पता दर्ज करें, हम आपको रीसेट करने का सुरक्षित लिंक भेजेंगे।';

  @override
  String get resetEmailLabel => 'ईमेल पता';

  @override
  String get resetEmailHint => 'your@email.com';

  @override
  String get resetEmailInvalid => 'एक मान्य ईमेल पता दर्ज करें।';

  @override
  String get resetSendButton => 'रीसेट लिंक भेजें';

  @override
  String get resetSending => 'भेजा जा रहा है...';

  @override
  String get resetSentTitle => 'रीसेट लिंक भेज दिया गया!';

  @override
  String get resetSentBody =>
      'यदि इस ईमेल का कोई खाता है, तो अपना इनबॉक्स (और स्पैम) देखें।';

  @override
  String get resetBackToLogin => 'लॉग इन पर वापस जाएँ';

  @override
  String get resetBackTooltip => 'वापस';

  @override
  String get homeStatusMissed => 'छूटी';

  @override
  String get inboxTitle => 'सूचनाएँ';

  @override
  String get inboxChipApp => 'ऐप';

  @override
  String get inboxChipMedicine => 'दवा';

  @override
  String get inboxEmptyApp => 'ऐप की कोई सूचना नहीं। सब ठीक है।';

  @override
  String get inboxEmptyMedicine =>
      'दवा की कोई चेतावनी नहीं। स्टॉक और साइड इफ़ेक्ट ठीक दिख रहे हैं।';

  @override
  String inboxMissedDose(String name) {
    return '$name छूट गई';
  }

  @override
  String inboxMissedDoseBody(String time) {
    return 'इसका समय $time था।';
  }

  @override
  String inboxCaregiverTaken(String name) {
    return 'किसी और ने $name को ली गई चिह्नित किया';
  }

  @override
  String inboxCaregiverSkipped(String name) {
    return 'किसी और ने $name छोड़ दी';
  }

  @override
  String inboxLoggedAt(String time) {
    return '$time पर दर्ज';
  }

  @override
  String inboxAppointmentTitle(String type) {
    return 'अपॉइंटमेंट: $type';
  }

  @override
  String inboxOutOfStock(String name) {
    return '$name का स्टॉक खत्म है';
  }

  @override
  String get inboxOutOfStockBody => 'जल्द से जल्द रिफ़िल करें।';

  @override
  String inboxLowStock(String name) {
    return '$name कम बची है';
  }

  @override
  String inboxLowStockBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'लगभग $count दिन बचे हैं',
      one: 'लगभग 1 दिन बचा है',
      zero: 'एक दिन से कम बचा है',
    );
    return '$_temp0';
  }

  @override
  String inboxSideEffect(String symptom) {
    return 'साइड इफ़ेक्ट: $symptom';
  }

  @override
  String inboxSideEffectBody(int severity) {
    return 'गंभीरता $severity/5';
  }

  @override
  String inboxSideEffectBodyWithMed(int severity, String medicine) {
    return 'गंभीरता $severity/5 · $medicine';
  }

  @override
  String get inboxPartial =>
      'कुछ आइटम लोड नहीं हो सके। दोबारा कोशिश के लिए नीचे खींचें।';

  @override
  String get inboxBellLabel => 'सूचनाएँ';

  @override
  String get homeSheetMarkTaken => 'ली गई चिह्नित करें';

  @override
  String homeSheetSnooze(int minutes) {
    return '$minutes मिनट के लिए टालें';
  }

  @override
  String get homeSheetUndo => 'पूर्ववत करें';

  @override
  String get homeNoDosesToday => 'आज के लिए कोई खुराक निर्धारित नहीं है।';

  @override
  String get skipSheetTitle => 'आप यह खुराक क्यों छोड़ रहे हैं?';

  @override
  String get skipSheetNoReason => 'बिना कारण छोड़ें';

  @override
  String get skipSheetSave => 'सहेजें';

  @override
  String get skipSheetOther => 'अन्य';

  @override
  String get skipSheetOtherHint => 'हमें कारण बताएँ (वैकल्पिक)';

  @override
  String get skipReasonForgot => 'भूल गया';

  @override
  String get skipReasonSideEffect => 'साइड इफ़ेक्ट';

  @override
  String get skipReasonFeltBetter => 'बेहतर महसूस हुआ';

  @override
  String get skipReasonFeltWorse => 'बुरा महसूस हुआ';

  @override
  String get skipReasonOutOfStock => 'स्टॉक खत्म';

  @override
  String get skipReasonAway => 'घर से बाहर';

  @override
  String get reminderSetupCardTitle => 'रिमाइंडर समय पर नहीं बज सकते';

  @override
  String get reminderSetupCardBody =>
      'फ़ोन की कुछ सेटिंग्स की अनुमति दें ताकि खुराक के रिमाइंडर समय पर बजें।';

  @override
  String get reminderSetupCardButton => 'अभी ठीक करें';

  @override
  String get reminderSetupTitle => 'रिमाइंडर भरोसेमंद बनाएँ';

  @override
  String get reminderSetupIntro =>
      'रिमाइंडर बज सकता है या नहीं, यह आपका फ़ोन तय करता है। हर पंक्ति में अनुमति दें दबाएँ, फिर फ़ोन की स्क्रीन पर अनुमति दें चुनें।';

  @override
  String get reminderStepNotifications => 'नोटिफ़िकेशन दिखाएँ';

  @override
  String get reminderStepNotificationsDesc =>
      'इसके बिना कोई रिमाइंडर नहीं दिख सकता।';

  @override
  String get reminderStepExact => 'अलार्म और रिमाइंडर';

  @override
  String get reminderStepExactDesc =>
      'रिमाइंडर ठीक उसी मिनट बजते हैं, देरी से नहीं।';

  @override
  String get reminderStepFullScreen => 'फ़ुल-स्क्रीन अलार्म';

  @override
  String get reminderStepFullScreenDesc =>
      'अलार्म को लॉक स्क्रीन पर खुलने देता है। इसके बिना आवाज़ वाली सूचना मिलेगी।';

  @override
  String get reminderStepLockScreen => 'Xiaomi: लॉक स्क्रीन और पॉप-अप';

  @override
  String get reminderStepLockScreenDesc =>
      'Xiaomi, Redmi और Poco फ़ोन में \"अन्य अनुमतियाँ\" खोलकर \"लॉक स्क्रीन पर दिखाएँ\" और \"बैकग्राउंड में चलते समय पॉप-अप विंडो दिखाएँ\" की अनुमति दें। इनके बिना बंद फ़ोन पर अलार्म नहीं खुल सकता।';

  @override
  String get reminderStepOverlay => 'दूसरे ऐप के ऊपर दिखाएँ';

  @override
  String get reminderStepOverlayDesc =>
      'इससे अलार्म आपके चल रहे ऐप के ऊपर खुलता है। इसके बिना सिर्फ़ स्क्रीन के ऊपर एक नोटिफ़िकेशन दिखता है।';

  @override
  String get reminderStepSilence => 'डिस्टर्ब न करें: पूरी तरह शांत';

  @override
  String get reminderStepSilenceDesc =>
      'आपका फ़ोन पूरी तरह शांत मोड पर है, जो अलार्म भी रोक देता है। इसे \"सिर्फ़ अलार्म\" पर करें या बंद कर दें।';

  @override
  String get reminderStepOpen => 'सेटिंग खोलें';

  @override
  String get reminderStepBattery => 'बैकग्राउंड में चलने दें';

  @override
  String get reminderStepBatteryDesc =>
      'बैटरी बचत को रिमाइंडर में देरी या रुकावट डालने से रोकता है।';

  @override
  String get reminderStepAutostart => 'ऑटोस्टार्ट / बैकग्राउंड ऐप्स';

  @override
  String get reminderStepAutostartDesc =>
      'आपके फ़ोन का ब्रांड ऐप्स बंद कर सकता है। खुलने वाले पेज में MedRemind चालू करें।';

  @override
  String get reminderStepAllow => 'अनुमति दें';

  @override
  String get reminderStepDone => 'हो गया';

  @override
  String get reminderSetupAllDone => 'सब तैयार है। फ़ोन की ये सेटिंग ठीक हैं।';

  @override
  String get reminderSetupClose => 'बंद करें';

  @override
  String get reminderSetupLater => 'बाद में';

  @override
  String comingSoon(String title) {
    return '$title — जल्द आ रहा है';
  }

  @override
  String get cancel => 'रद्द करें';

  @override
  String get navHome => 'होम';

  @override
  String get navMeds => 'दवाइयाँ';

  @override
  String get navCalendar => 'कैलेंडर';

  @override
  String get navReports => 'रिपोर्ट';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsGroupPreferences => 'प्राथमिकताएँ';

  @override
  String get settingsGroupAccountPlan => 'खाता और योजना';

  @override
  String get settingsGroupSupportLegal => 'सहायता और कानूनी';

  @override
  String get settingsNotifications => 'सूचनाएँ';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsAccessibility => 'सुगम्यता';

  @override
  String get settingsPrivacySecurity => 'गोपनीयता और सुरक्षा';

  @override
  String get settingsSubscription => 'सदस्यता';

  @override
  String get settingsDataExport => 'डेटा निर्यात';

  @override
  String get settingsDataExportTrailing => 'ZIP';

  @override
  String get settingsHelpSupport => 'सहायता और समर्थन';

  @override
  String get settingsAbout => 'परिचय';

  @override
  String get settingsAboutTrailing => 'v1.2.0';

  @override
  String get settingsPro => 'प्रो';

  @override
  String get settingsLogoutTitle => 'लॉग आउट करें?';

  @override
  String get settingsLogoutMessage =>
      'दोबारा साइन इन करने तक इस फ़ोन पर रिमाइंडर बंद रहेंगे।';

  @override
  String get settingsSignOutFailed =>
      'साइन आउट नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get subPlanFree => 'मुफ़्त';

  @override
  String get subStatusNone => 'कोई सक्रिय सदस्यता नहीं';

  @override
  String get subStatusActive => 'सक्रिय';

  @override
  String get subStatusTrial => 'निःशुल्क परीक्षण';

  @override
  String get subStatusCanceled =>
      'रद्द किया गया: भुगतान की अवधि के अंत तक पहुँच जारी रहेगी';

  @override
  String get subStatusExpired => 'समाप्त';

  @override
  String get subStatusGrace =>
      'भुगतान में समस्या: कृपया स्टोर में अपना भुगतान तरीका जाँचें';

  @override
  String get subRenewsOn => 'नवीनीकरण की तिथि';

  @override
  String get subAccessUntil => 'पहुँच की अंतिम तिथि';

  @override
  String get subExpiredOn => 'समाप्ति की तिथि';

  @override
  String get subRestore => 'खरीदारी पुनर्स्थापित करें';

  @override
  String get subRestored => 'खरीदारी पुनर्स्थापित हो गई';

  @override
  String get subRestoreNone => 'कोई पिछली खरीदारी नहीं मिली।';

  @override
  String get subUnavailable => 'खरीदारी अभी उपलब्ध नहीं है।';

  @override
  String get subRestoreFailed =>
      'खरीदारी पुनर्स्थापित नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get subManage => 'स्टोर में प्रबंधित करें या रद्द करें';

  @override
  String get subManageTitle => 'अपनी सदस्यता प्रबंधित करें?';

  @override
  String get subManageBody =>
      'आपकी सदस्यता आपके स्टोर खाते (App Store या Google Play) में प्रबंधित होती है। आपकी Pro सुविधाएँ भुगतान की अवधि के अंत तक सक्रिय रहती हैं।';

  @override
  String get subOpenStore => 'स्टोर खोलें';

  @override
  String get subManageFailed => 'स्टोर नहीं खुल सका। कृपया फिर कोशिश करें।';

  @override
  String get subFooter =>
      'सदस्यताएँ तब तक अपने-आप नवीनीकृत होती रहती हैं जब तक आप उन्हें अपने स्टोर खाते की सेटिंग में रद्द नहीं करते।';

  @override
  String legalDocUnavailable(String email) {
    return 'इस दस्तावेज़ का पूरा पाठ अभी ऐप में उपलब्ध नहीं है। प्रति पाने के लिए $email पर लिखें।';
  }

  @override
  String get legalDocPublished => 'पूरा पाठ ऑनलाइन प्रकाशित है।';

  @override
  String get legalDocOpen => 'पूरा पाठ खोलें';

  @override
  String get legalDocOpenFailed => 'लिंक नहीं खुल सका। कृपया फिर कोशिश करें।';

  @override
  String get a11yTextSize => 'टेक्स्ट का आकार';

  @override
  String get a11ySmall => 'छोटा';

  @override
  String get a11yMedium => 'मध्यम';

  @override
  String get a11yLarge => 'बड़ा';

  @override
  String get a11yExtraLarge => 'बहुत बड़ा';

  @override
  String get a11yPreview => 'पूर्वावलोकन';

  @override
  String get a11yPreviewText =>
      'पेट की परेशानी कम करने के लिए रात के खाने के साथ लें।';

  @override
  String get a11yNote => 'टेक्स्ट का आकार तुरंत पूरे ऐप पर लागू होता है।';

  @override
  String get notifDoseTitle => 'खुराक रिमाइंडर';

  @override
  String get notifDoseSubtitle => 'हर खुराक के समय मुझे याद दिलाएँ';

  @override
  String get privTitle => 'गोपनीयता और सुरक्षा';

  @override
  String get privAppLockTitle => 'ऐप लॉक';

  @override
  String get privAppLockSubtitle =>
      'ऐप खोलने के लिए फ़िंगरप्रिंट, चेहरा या फ़ोन पिन माँगें';

  @override
  String get privPolicy => 'गोपनीयता नीति';

  @override
  String get privTerms => 'सेवा की शर्तें';

  @override
  String get accTitle => 'खाता';

  @override
  String get accProfileInfo => 'प्रोफ़ाइल जानकारी';

  @override
  String get accFullName => 'पूरा नाम';

  @override
  String get accEmail => 'ईमेल पता';

  @override
  String get accVerified => 'सत्यापित';

  @override
  String get accNotVerified => 'असत्यापित';

  @override
  String get accNoEmail => 'कोई ईमेल दर्ज नहीं';

  @override
  String get accChangePhoto => 'फ़ोटो बदलें';

  @override
  String get accSecurity => 'सुरक्षा';

  @override
  String get accChangePassword => 'पासवर्ड बदलें';

  @override
  String get accChangePasswordHint =>
      'नया चुनने के लिए हम आपको ईमेल पर एक लिंक भेजते हैं';

  @override
  String get accResetTitle => 'पासवर्ड रीसेट करें';

  @override
  String accResetBody(String email) {
    return 'पासवर्ड रीसेट लिंक $email पर भेजा जाएगा।';
  }

  @override
  String get accSendLink => 'लिंक भेजें';

  @override
  String accResetSent(String email) {
    return 'रीसेट लिंक $email पर भेज दिया गया';
  }

  @override
  String get accResetFailed => 'ईमेल नहीं भेजा जा सका। कृपया फिर कोशिश करें।';

  @override
  String get accSignInMethods => 'साइन-इन के तरीके';

  @override
  String get accMethodPassword => 'ईमेल और पासवर्ड';

  @override
  String get accMethodInUse => 'उपयोग में';

  @override
  String get accSave => 'बदलाव सहेजें';

  @override
  String get accSaving => 'सहेजा जा रहा है...';

  @override
  String get accSaved => 'बदलाव सहेजे गए';

  @override
  String get accSaveFailed => 'सहेजा नहीं जा सका। कृपया फिर कोशिश करें।';

  @override
  String get accNameEmpty => 'कृपया अपना नाम दर्ज करें';

  @override
  String get accDeletion => 'खाता हटाना';

  @override
  String get accExportData => 'डेटा निर्यात करें';

  @override
  String get upgradeContinue => 'सदस्यता लें';

  @override
  String get upgradePriceNote =>
      'पुष्टि करने से पहले स्टोर सटीक कीमत और कोई भी निःशुल्क परीक्षण दिखाता है।';

  @override
  String get upgradeSignInFirst => 'कृपया पहले साइन इन करें।';

  @override
  String get upgradePurchaseFailed =>
      'खरीदारी पूरी नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get upgradePlanUnavailable => 'यह प्लान अभी उपलब्ध नहीं है।';

  @override
  String get settingsLogOut => 'लॉग आउट';

  @override
  String get settingsLogoutComingSoon => 'लॉग आउट — जल्द आ रहा है';

  @override
  String settingsFooterVersion(String version, String build) {
    return 'MedRemind Care Health Suite • v$version (बिल्ड $build)';
  }

  @override
  String get languageTitle => 'भाषा';

  @override
  String get languageNote => 'भाषा चुनने के तुरंत बाद ऐप अपडेट हो जाता है।';

  @override
  String get homeGreetingMorning => 'सुप्रभात';

  @override
  String get homeGreetingAfternoon => 'नमस्ते';

  @override
  String get homeGreetingEvening => 'शुभ संध्या';

  @override
  String homeGreetingWithName(String greeting, String name) {
    return '$greeting, $name 👋';
  }

  @override
  String homeDayStreak(int days) {
    return '$days दिन की स्ट्रीक';
  }

  @override
  String get homeAdd => 'जोड़ें';

  @override
  String get homeTodaySchedule => 'आज का शेड्यूल';

  @override
  String get homeFilterAll => 'सभी';

  @override
  String get homeFilterPending => 'बाकी';

  @override
  String get homeFilterTaken => 'ली गई';

  @override
  String get homeDaily => 'दैनिक';

  @override
  String homeStatTaken(int count) {
    return '$count ली गई';
  }

  @override
  String homeStatPending(int count) {
    return '$count बाकी';
  }

  @override
  String homeStatMissed(int count) {
    return '$count छूटी';
  }

  @override
  String get homeQuickAccess => 'त्वरित पहुँच';

  @override
  String get homeQuickVitals => 'वाइटल्स';

  @override
  String get homeQuickDoctors => 'डॉक्टर';

  @override
  String get homeQuickAI => 'AI सहायक';

  @override
  String get homeQuickFamily => 'परिवार';

  @override
  String homeScreenComingSoon(String name) {
    return '$name स्क्रीन जल्द आ रही है।';
  }

  @override
  String homeMarkedTaken(String name) {
    return '$name को लिया गया ✓';
  }

  @override
  String homeMarkedUntaken(String name) {
    return '$name को बाकी किया गया 🔄';
  }

  @override
  String homeSkipped(String name) {
    return '$name छोड़ी गई';
  }

  @override
  String homeSkippedReason(String name, String reason) {
    return '$name छोड़ी गई — $reason';
  }

  @override
  String homeSnoozed(String name, int minutes) {
    return '$name स्नूज़ — $minutes मिनट बाद फिर रिमाइंडर';
  }

  @override
  String homeSwitchedMember(String name) {
    return '$name की दवाओं पर स्विच किया';
  }

  @override
  String get homeActionTaken => 'ली गई';

  @override
  String get homeActionSkip => 'छोड़ें';

  @override
  String get homeActionSnooze => 'स्नूज़';

  @override
  String get homeStatusPending => 'बाकी';

  @override
  String get homeStatusTaken => 'ली गई';

  @override
  String get homeStatusUpcoming => 'आने वाली';

  @override
  String get homeStatusSkipped => 'छोड़ी गई';

  @override
  String homeRunningLow(String name, int days) {
    return '$name कम हो रही है · $days दिन बाकी';
  }

  @override
  String get homeRefill => 'रीफ़िल →';

  @override
  String get homeSkippedNote => 'छोड़ी गई — कल फिर रिमाइंडर आएगा';

  @override
  String get doseFormTablet => 'गोली';

  @override
  String get doseFormLiquid => 'तरल';

  @override
  String get doseScheduleDaily => 'दिन में 1 बार';

  @override
  String get doseScheduleBeforeBreakfast => 'नाश्ते से पहले';

  @override
  String get doseScheduleAfterBreakfast => 'नाश्ते के बाद';

  @override
  String get doseScheduleWithDinner => 'रात के खाने के साथ';

  @override
  String doseDueSoon(String time) {
    return '$time · जल्द';
  }

  @override
  String get doseMarkTaken => 'ली गई के रूप में चिह्नित करें';

  @override
  String get doseMarkUntaken => 'बाकी के रूप में चिह्नित करें';

  @override
  String get doseHideReason => 'कारण छिपाएँ';

  @override
  String get doseSkipDose => 'खुराक छोड़ें';

  @override
  String get doseSnoozeFor => 'स्नूज़ करें';

  @override
  String get doseReasonLabel => 'कारण (वैकल्पिक)';

  @override
  String get doseReasonHint => 'जैसे, जी मिचलाना';

  @override
  String get doseConfirmSkip => 'छोड़ना पुष्टि करें';

  @override
  String get dataExportTitle => 'डेटा निर्यात';

  @override
  String get dataExportHeroTitle => 'मेरा सारा डेटा निर्यात करें';

  @override
  String get dataExportHeroSubtitle =>
      'आपके खाते में संग्रहीत सब कुछ की पूरी प्रति प्राप्त करें।';

  @override
  String get dataExportBadge => 'सिर्फ़ इस डिवाइस पर बनता है';

  @override
  String get dataExportIncludedTitle => 'इसमें क्या शामिल है';

  @override
  String get dataExportModules => '4 मॉड्यूल';

  @override
  String get dataExportIncludedProfiles => 'सभी प्रोफ़ाइल और दवाएँ';

  @override
  String get dataExportIncludedDoses => 'पूरा डोज़ इतिहास और पालन';

  @override
  String get dataExportIncludedVitals => 'वाइटल्स, लक्षण और नोट्स';

  @override
  String get dataExportIncludedPrescribers => 'डॉक्टर, अपॉइंटमेंट और फ़ार्मेसी';

  @override
  String dataExportFormatNote(String formats) {
    return 'इस डिवाइस पर एक ZIP फ़ाइल ($formats) बनती है। इसे कहाँ सेव या शेयर करना है, आप चुनते हैं।';
  }

  @override
  String get dataExportFormats => 'JSON + CSV';

  @override
  String dataExportSentTo(String email) {
    return 'खाते $email का डेटा';
  }

  @override
  String get dataExportRequest => 'एक्सपोर्ट बनाएँ';

  @override
  String get dataExportGenerating => 'आपका डेटा तैयार हो रहा है...';

  @override
  String get dataExportSuccessTitle => 'एक्सपोर्ट तैयार!';

  @override
  String get dataExportSuccessMessage =>
      'आपकी ZIP फ़ाइल बन गई। इसमें आपका स्वास्थ्य डेटा है, इसे सुरक्षित जगह रखें।';

  @override
  String get dataExportQueued => 'शेयर के बाद ऐप इसे नहीं रखता';

  @override
  String get dataExportShareAgain => 'फिर से बनाएँ';

  @override
  String get dataExportFailed =>
      'एक्सपोर्ट नहीं बन सका। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get accountDeleteSheetTitle => 'खाता हटाएँ?';

  @override
  String get accountDeleteButton => 'खाता हटाएँ';

  @override
  String accountDeleteSheetBody(int days) {
    return 'आपका खाता $days दिन में हटाने के लिए शेड्यूल हो जाएगा। तब तक आप इसी स्क्रीन से रद्द कर सकते हैं। उसके बाद आपकी प्रोफ़ाइल, दवाइयाँ और खुराक का इतिहास हमेशा के लिए हट जाएगा।';
  }

  @override
  String get accountDeleteExportTitle => 'पहले अपना डेटा सुरक्षित करें';

  @override
  String get accountDeleteExportHint =>
      'हटाने से पहले सब कुछ का ZIP एक्सपोर्ट बना लें।';

  @override
  String get accountDeleteExportButton => 'एक्सपोर्ट';

  @override
  String get accountDeleteConfirm => 'हटाना शेड्यूल करें';

  @override
  String get accountDeleteKeep => 'खाता रखें';

  @override
  String get accountDeleteScheduledTitle => 'हटाना शेड्यूल हो गया';

  @override
  String accountDeleteScheduledBody(int days) {
    return 'आपका खाता $days दिन में हट जाएगा। आप अभी भी रद्द कर सकते हैं।';
  }

  @override
  String get accountDeleteDueBody =>
      'प्रतीक्षा अवधि पूरी हो गई। आपका खाता हटाने के लिए तैयार है।';

  @override
  String get accountDeleteCancel => 'हटाना रद्द करें';

  @override
  String get accountDeleteRequested => 'हटाना शेड्यूल हो गया।';

  @override
  String get accountDeleteCancelled => 'हटाना रद्द हुआ। आपका खाता चालू रहेगा।';

  @override
  String get accountDeleteFailed =>
      'आपका अनुरोध अपडेट नहीं हो सका। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get accountDeleteFooter =>
      'हम सलाह देते हैं कि पहले अपना डेटा एक्सपोर्ट करें।';

  @override
  String get accountPurgeRunning => 'आपका खाता हटाया जा रहा है...';

  @override
  String get accountPurgeRunningHint => 'जब तक यह पूरा न हो, ऐप खुला रखें।';

  @override
  String get accountPurgeNeedsLogin =>
      'आपकी सुरक्षा के लिए, खाता हटाना पूरा करने के लिए दोबारा लॉग इन करें। अभी तक कुछ भी नहीं हटा है।';

  @override
  String get accountPurgeLoginButton => 'दोबारा लॉग इन करें';

  @override
  String get accountPurgeFailed =>
      'हटाना पूरा नहीं हो सका। जो अब तक हट चुका है वह हटा रहेगा। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get accountPurgeRetry => 'दोबारा कोशिश करें';

  @override
  String get accountDeleteSummaryTitle => 'क्या हटाया जाएगा';

  @override
  String accountDeleteOthersLose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count और लोगों की पहुँच खत्म होगी',
      one: '1 और व्यक्ति की पहुँच खत्म होगी',
    );
    return '$_temp0';
  }

  @override
  String accountDeleteMemberOf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'आपको आपके साथ साझा की गई $count प्रोफ़ाइल से भी हटा दिया जाएगा। उनका डेटा उनके मालिकों के पास रहेगा।',
      one: 'आपको आपके साथ साझा की गई 1 प्रोफ़ाइल से भी हटा दिया जाएगा। उसका डेटा उसके मालिक के पास रहेगा।',
    );
    return '$_temp0';
  }

  @override
  String get accountDeleteSubscriptionNote =>
      'खाता हटाने से सशुल्क सदस्यता रद्द नहीं होती। आगे के शुल्क से बचने के लिए उसे स्टोर में रद्द करें।';

  @override
  String get accountDeleteSubscriptionButton => 'सदस्यता प्रबंधित करें';

  @override
  String get vitalsErrEmpty => 'कृपया एक मान दर्ज करें।';

  @override
  String get vitalsErrNotNumber => 'कृपया सही संख्या दर्ज करें।';

  @override
  String vitalsErrRange(String min, String max, String unit) {
    return 'मान $min और $max $unit के बीच होना चाहिए।';
  }

  @override
  String get vitalsErrDiastolicMissing =>
      'कृपया डायस्टोलिक (नीचे वाला) मान दर्ज करें।';

  @override
  String vitalsErrDiastolicRange(String min, String max) {
    return 'डायस्टोलिक $min और $max mmHg के बीच होना चाहिए।';
  }

  @override
  String get vitalsErrDiastolicNotLower =>
      'डायस्टोलिक, सिस्टोलिक से कम होना चाहिए।';

  @override
  String vitalsErrPulseRange(String min, String max) {
    return 'पल्स $min और $max bpm के बीच होनी चाहिए।';
  }

  @override
  String get vitalsErrFuture => 'समय भविष्य का नहीं हो सकता।';

  @override
  String get vitalsErrNoProfile =>
      'कोई प्रोफ़ाइल चुनी नहीं गई है। वापस जाकर दोबारा कोशिश करें।';

  @override
  String get vitalsSaveFailed =>
      'रीडिंग सेव नहीं हो सकी। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get vitalsSavePermission =>
      'इस प्रोफ़ाइल के लिए रीडिंग जोड़ने की आपको अनुमति नहीं है।';

  @override
  String get vitalsOptional => 'वैकल्पिक';

  @override
  String vitalsLast(String value, String unit, String when) {
    return 'पिछली: $value $unit ($when)';
  }

  @override
  String get vitalsNoReadings =>
      'अभी कोई रीडिंग नहीं है। पहली रीडिंग जोड़ने के लिए + दबाएँ।';

  @override
  String get vitalsLoadFailed =>
      'रीडिंग लोड नहीं हो सकीं। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get vitalsRetry => 'दोबारा कोशिश करें';

  @override
  String vitalsLoggedToday(int count, int total) {
    return 'आज $total में से $count मेट्रिक दर्ज हुए';
  }

  @override
  String get symptomNoMedication => 'कोई दवा लिंक नहीं है';

  @override
  String get symptomPrivacyNote =>
      'केवल उन लोगों को दिखता है जिन्हें इस प्रोफ़ाइल के स्वास्थ्य डेटा की पहुँच है';

  @override
  String get healthSyncTitle => 'स्वास्थ्य डेटा सिंक करें';

  @override
  String healthSyncSubtitle(String app) {
    return '$app से ब्लड प्रेशर, ग्लूकोज़, वज़न और हार्ट रेट इम्पोर्ट करें।';
  }

  @override
  String get healthSyncButton => 'अभी सिंक करें';

  @override
  String healthSyncLast(String when) {
    return 'पिछला सिंक: $when';
  }

  @override
  String get healthSyncNever => 'अभी तक सिंक नहीं हुआ';

  @override
  String healthSyncDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नई रीडिंग इम्पोर्ट हुईं',
      one: '1 नई रीडिंग इम्पोर्ट हुई',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNothingNew => 'पहले से अप-टू-डेट';

  @override
  String get healthSyncProOnly => 'स्वास्थ्य सिंक Pro प्लान का हिस्सा है।';

  @override
  String get healthSyncSeePlans => 'प्लान देखें';

  @override
  String healthSyncDenied(String app) {
    return 'अनुमति नहीं मिली। आप $app में एक्सेस की अनुमति दे सकते हैं।';
  }

  @override
  String healthSyncUnavailable(String app) {
    return '$app इस डिवाइस पर उपलब्ध नहीं है।';
  }

  @override
  String get healthSyncFailed =>
      'सिंक नहीं हो सका। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get symptomSelectMedication => 'दवा चुनें (वैकल्पिक)';

  @override
  String get symptomNoMedicationsFound =>
      'इस प्रोफ़ाइल के लिए कोई दवा नहीं मिली।';

  @override
  String get symptomErrNameEmpty => 'कृपया लक्षण का नाम दर्ज करें।';

  @override
  String symptomErrNameTooLong(int max) {
    return 'लक्षण का नाम बहुत लंबा है (अधिकतम $max अक्षर)।';
  }

  @override
  String symptomErrNotesTooLong(int max) {
    return 'नोट्स बहुत लंबे हैं (अधिकतम $max अक्षर)।';
  }

  @override
  String get symptomSaveFailed =>
      'लक्षण सेव नहीं हो सका। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get symptomSavePermission =>
      'इस प्रोफ़ाइल के लिए लक्षण जोड़ने की आपको अनुमति नहीं है।';

  @override
  String get symptomRecorded => 'लक्षण दर्ज हुआ';

  @override
  String symptomRecordedFor(String name) {
    return '$name के लिए लक्षण दर्ज हुआ';
  }

  @override
  String dataExportLastExportNow(String timestamp) {
    return 'अंतिम निर्यात: अभी-अभी ($timestamp)';
  }

  @override
  String get helpSupportTitle => 'सहायता और समर्थन';

  @override
  String get helpSupportSearchHint => 'FAQ खोजें...';

  @override
  String get helpSupportNoResults => 'कोई मेल खाता लेख नहीं।';

  @override
  String get helpSupportBannerTitle => 'देखभालकर्ता और रोगी डेस्क';

  @override
  String get helpSupportBannerSubtitle =>
      'हम आपकी दिनचर्या समय पर रखने के लिए यहाँ हैं।';

  @override
  String get helpSupportFaqHeader => 'अक्सर पूछे जाने वाले';

  @override
  String helpSupportFaqCount(int count) {
    return '$count लेख';
  }

  @override
  String get helpSupportStillNeedHelp => 'अभी भी सहायता चाहिए?';

  @override
  String get helpSupportEmailSupport => 'ईमेल सहायता';

  @override
  String get helpSupportEmailAction => 'ईमेल';

  @override
  String get helpSupportSubmitRequest => 'अनुरोध भेजें';

  @override
  String get helpSupportResponseTime => 'हम ईमेल से जवाब देते हैं';

  @override
  String helpSupportVersion(String version, String build) {
    return 'MedRemind v$version (बिल्ड $build)';
  }

  @override
  String helpSupportEmailClipped(String email) {
    return 'हमें $email पर ईमेल करें';
  }

  @override
  String get faqQ1 => 'मैं डोज़ का समय कैसे बदलूँ?';

  @override
  String get faqA1 =>
      'अपना शेड्यूल या दवा टैब खोलें, उस दवा कार्ड पर टैप करें, शेड्यूल संपादित करें चुनें, और अपनी डोज़ अलर्ट समायोजित करें। बदलाव देखभालकर्ता उपकरणों पर तुरंत सिंक हो जाते हैं।';

  @override
  String get faqQ2 => 'मुझे रिमाइंडर क्यों नहीं मिला?';

  @override
  String get faqA2 =>
      'सुनिश्चित करें कि फ़ोन सेटिंग्स में MedRemind के लिए बैटरी ऑप्टिमाइज़ेशन बंद है। यह भी जाँचें कि क्रिटिकल अलर्ट और नोटिफ़िकेशन अनुमतियाँ आपके ऑपरेटिंग सिस्टम सेटिंग्स में दी गई हैं।';

  @override
  String get faqQ3 => 'मैं अपने डेटा की कॉपी कैसे पाऊँ?';

  @override
  String get faqA3 =>
      'सेटिंग्स खोलें, फिर डेटा निर्यात चुनें और एक्सपोर्ट बनाएँ पर टैप करें। आपके फ़ोन पर ZIP फ़ाइल बनती है; आप चुनते हैं कि उसे कहाँ सहेजना या साझा करना है।';

  @override
  String get faqQ4 => 'मैं परिवार का सदस्य कैसे जोड़ूँ?';

  @override
  String get faqA4 =>
      'प्रोफ़ाइल पर जाएँ, जोड़ें पर टैप करें, फिर ईमेल या फ़ोन से निमंत्रण भेजें। वे जुड़ने के लिए लिंक स्वीकार करेंगे।';

  @override
  String get aboutTitle => 'परिचय';

  @override
  String get aboutAppName => 'MedRemind';

  @override
  String aboutVersion(String version, String build) {
    return 'संस्करण $version (बिल्ड $build)';
  }

  @override
  String get aboutTerms => 'सेवा की शर्तें';

  @override
  String get aboutPrivacy => 'गोपनीयता नीति';

  @override
  String get aboutLicenses => 'ओपन सोर्स लाइसेंस';

  @override
  String get aboutCredits => 'श्रेय';

  @override
  String get aboutCreditsDesign => 'डिज़ाइन';

  @override
  String get aboutCreditsDesignValue => 'MedRemind टीम';

  @override
  String get aboutCreditsDrugData => 'दवा डेटा';

  @override
  String get aboutCreditsDrugDataValue => 'openFDA';

  @override
  String get aboutCreditsIcons => 'आइकन';

  @override
  String get aboutCreditsIconsValue => 'ओपन सोर्स सेट';

  @override
  String get aboutFooter =>
      'उन परिवारों के लिए प्यार से बनाया गया जो मिलकर स्वास्थ्य संभालते हैं।';

  @override
  String get aboutDone => 'हो गया';

  @override
  String get upgradeTitle => 'अपग्रेड';

  @override
  String get upgradeHeroTitle => 'MedRemind की पूरी शक्ति अनलॉक करें';

  @override
  String get upgradeHeroSubtitle =>
      'इंटरैक्शन, रीफ़िल, रिपोर्ट और फ़ैमिली शेयरिंग';

  @override
  String get upgradeUnlockHeader => 'आप क्या अनलॉक करेंगे';

  @override
  String get upgradeUnlockInteractions => 'दवा इंटरैक्शन और एलर्जी जाँच';

  @override
  String get upgradeUnlockRefills => 'इन्वेंटरी ट्रैकिंग और रीफ़िल अलर्ट';

  @override
  String get upgradeUnlockReports => 'आपके डॉक्टर के लिए PDF/CSV रिपोर्ट';

  @override
  String get upgradeUnlockFamily => 'परिवार से जुड़ाव';

  @override
  String get upgradeSeeComparison => 'पूरी तुलना देखें';

  @override
  String get upgradeChoosePlan => 'अपना प्लान चुनें';

  @override
  String get upgradeMonthly => 'मासिक';

  @override
  String get upgradeAnnual => 'वार्षिक';

  @override
  String get upgradePlanSoloName => 'Solo Pro';

  @override
  String get upgradePlanSoloSubtitle => 'एक व्यक्ति के लिए सब कुछ';

  @override
  String get upgradePlanFamilyName => 'Family Pro';

  @override
  String get upgradePlanFamilySubtitle => 'जुड़े प्रोफ़ाइल + देखभालकर्ता अलर्ट';

  @override
  String get upgradeSelected => 'चयनित';

  @override
  String upgradePriceAnnual(String price) {
    return '$price/वर्ष';
  }

  @override
  String upgradePriceMonthly(String price) {
    return '$price/माह';
  }

  @override
  String get upgradeCompareAll => 'सभी सुविधाएँ और प्लान तुलना करें';

  @override
  String get upgradeRestorePurchase => 'खरीद बहाल करें';

  @override
  String get compareTitle => 'प्लान तुलना करें';

  @override
  String get compareColFeatures => 'सुविधाएँ';

  @override
  String get compareColFree => 'मुफ़्त';

  @override
  String get compareFreeSubtitle => 'शुरुआती';

  @override
  String get compareColSolo => 'सोलो';

  @override
  String get compareSoloSubtitle => 'एक व्यक्ति';

  @override
  String get compareColFamily => 'फ़ैमिली';

  @override
  String get compareFamilySubtitle => 'पूरा परिवार';

  @override
  String get compareGroupDaily => 'दैनिक दवा उपकरण';

  @override
  String get compareGroupClinical => 'क्लिनिकल सुरक्षा और ट्रैकिंग';

  @override
  String get compareGroupFamily => 'फ़ैमिली और केयरगिवर सर्कल';

  @override
  String get compareFeatUnlimitedMeds => 'असीमित दवाएँ और रिमाइंडर';

  @override
  String get compareFeatAdherence => 'अनुपालन कैलेंडर और स्ट्रीक';

  @override
  String get compareFeatInteractions => 'इंटरैक्शन और एलर्जी जाँच';

  @override
  String get compareFeatInventory => 'इन्वेंटरी और रीफ़िल अलर्ट';

  @override
  String get compareFeatDoctorTools => 'डॉक्टर और अपॉइंटमेंट टूल';

  @override
  String get compareFeatReports => 'PDF/CSV हेल्थ रिपोर्ट';

  @override
  String get compareFeatHealthSync => 'Apple Health और Fit सिंक';

  @override
  String get compareFeatFamilyLinking => 'परिवार से जुड़ाव';

  @override
  String get compareFeatMissedDose => 'छूटी डोज़ पर केयरगिवर अलर्ट';

  @override
  String get compareFeatFamilyDashboard => 'संयुक्त फ़ैमिली डैशबोर्ड';

  @override
  String get compareChooseSolo => 'Solo Pro चुनें';

  @override
  String get compareChooseFamily => 'Family Pro चुनें';

  @override
  String get compareContinueFree => 'मुफ़्त बेसिक प्लान के साथ जारी रखें';

  @override
  String get paymentTitle => 'भुगतान सफल';

  @override
  String get paymentProNowTitle => 'आप अब Pro हैं!';

  @override
  String paymentWelcome(String plan, String name) {
    return '$plan में आपका स्वागत है, $name। सभी Pro सुविधाएँ अनलॉक हैं।';
  }

  @override
  String get paymentStartPro => 'Pro का उपयोग शुरू करें';

  @override
  String get paymentUnlockNote =>
      'इंटरैक्शन जाँच, रीफ़िल अलर्ट और रिपोर्ट अब सक्रिय हैं';

  @override
  String get doctorsTitle => 'डॉक्टर';

  @override
  String get doctorsAdd => 'डॉक्टर जोड़ें';

  @override
  String get doctorsAdded => 'डॉक्टर सफलतापूर्वक जोड़ा गया';

  @override
  String doctorsCountOnFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count डॉक्टर फ़ाइल में',
      one: '1 डॉक्टर फ़ाइल में',
    );
    return '$_temp0';
  }

  @override
  String get doctorsEmptyTitle => 'कोई डॉक्टर फ़ाइल में नहीं';

  @override
  String get doctorsEmptySubtitle =>
      'प्रिस्क्रिप्शन लिंक करने के लिए डॉक्टर जोड़ें';

  @override
  String get doctorsUpcomingVisits => 'आगामी मुलाक़ातें';

  @override
  String doctorsAppointmentsScheduled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अपॉइंटमेंट निर्धारित',
      one: '1 अपॉइंटमेंट निर्धारित',
    );
    return '$_temp0';
  }

  @override
  String get doctorsView => 'देखें →';

  @override
  String get doctorsHint =>
      'विवरण देखने या संपादित करने के लिए डॉक्टर पर टैप करें';

  @override
  String doctorsMedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दवाएँ',
      one: '1 दवा',
    );
    return '$_temp0';
  }

  @override
  String get doctorsDetailsSection => 'डॉक्टर विवरण';

  @override
  String get doctorsFieldFullName => 'पूरा नाम *';

  @override
  String get doctorsHintFullName => 'पूरा नाम दर्ज करें';

  @override
  String get doctorsFieldSpecialty => 'विशेषज्ञता';

  @override
  String get doctorsHintSpecialty => 'विशेषज्ञता दर्ज करें';

  @override
  String get doctorsFieldPhone => 'फ़ोन नंबर';

  @override
  String get doctorsHintPhone => 'फ़ोन नंबर दर्ज करें';

  @override
  String get doctorsFieldClinic => 'क्लिनिक / पता (वैकल्पिक)';

  @override
  String get doctorsHintClinic => 'क्लिनिक या पता दर्ज करें';

  @override
  String get doctorsLinkMedications => 'दवाओं से लिंक करें';

  @override
  String get doctorsLinkPrompt => 'यह डॉक्टर कौन-सी दवाएँ लिखता है?';

  @override
  String get doctorsSave => 'डॉक्टर सहेजें';

  @override
  String get doctorsNameRequired => 'कृपया डॉक्टर का पूरा नाम दर्ज करें।';

  @override
  String get doctorsErrNameTooLong =>
      'नाम 80 अक्षरों या उससे कम का होना चाहिए।';

  @override
  String get doctorsErrPhone => 'मान्य फ़ोन नंबर दर्ज करें (7 से 15 अंक)।';

  @override
  String get doctorsErrTooLong => 'कोई एक फ़ील्ड बहुत लंबा है।';

  @override
  String get doctorsFieldClinicOnly => 'क्लिनिक (वैकल्पिक)';

  @override
  String get doctorsHintClinicOnly => 'क्लिनिक का नाम दर्ज करें';

  @override
  String get doctorsFieldAddress => 'पता (वैकल्पिक)';

  @override
  String get doctorsHintAddress => 'पता दर्ज करें';

  @override
  String get doctorsEditTitle => 'डॉक्टर संपादित करें';

  @override
  String get doctorsUpdated => 'डॉक्टर अपडेट हो गए';

  @override
  String get doctorsSaveFailed =>
      'डॉक्टर सेव नहीं हो सके। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get doctorsLoadFailed =>
      'डॉक्टर लोड नहीं हो सके। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get doctorsRetry => 'दोबारा कोशिश करें';

  @override
  String get doctorsDeleteAction => 'डॉक्टर हटाएँ';

  @override
  String get doctorsDeleteTitle => 'इस डॉक्टर को हटाएँ?';

  @override
  String doctorsDeleteBody(String name) {
    return '$name हटा दिए जाएँगे। अपॉइंटमेंट और दवाइयाँ बनी रहेंगी, लेकिन उनमें इस डॉक्टर का नाम नहीं रहेगा।';
  }

  @override
  String get doctorsDeleted => 'डॉक्टर हटा दिए गए';

  @override
  String get doctorsDeleteFailed =>
      'डॉक्टर हटाए नहीं जा सके। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get doctorsNoMeds => 'जोड़ने के लिए अभी कोई सक्रिय दवा नहीं है।';

  @override
  String get doctorsMedsLoadFailed => 'दवाइयाँ लोड नहीं हो सकीं।';

  @override
  String get doctorsNoMedsLinked => 'कोई दवा जुड़ी नहीं है';

  @override
  String get doctorsLinkFailed =>
      'डॉक्टर सेव हो गए, लेकिन दवाइयाँ जुड़ नहीं सकीं। दोबारा कोशिश करने के लिए डॉक्टर खोलें।';

  @override
  String get doctorsReplacesOtherDoctor =>
      'यहाँ दवा जोड़ने पर उसका पिछला डॉक्टर बदल जाएगा।';

  @override
  String get apptTitle => 'अपॉइंटमेंट';

  @override
  String get apptUpcoming => 'आने वाले';

  @override
  String get apptPast => 'पिछले';

  @override
  String get apptStatusUpcoming => 'आगामी';

  @override
  String get apptStatusPast => 'पिछला';

  @override
  String get apptNoUpcoming => 'कोई आगामी अपॉइंटमेंट नहीं';

  @override
  String get apptNoPast => 'कोई पिछला अपॉइंटमेंट नहीं';

  @override
  String get apptListHint => 'देखने या बदलने के लिए अपॉइंटमेंट पर टैप करें';

  @override
  String get apptResources => 'क्लिनिकल संसाधन';

  @override
  String get apptMyPrescribers => 'मेरे डॉक्टर';

  @override
  String get apptQuestionsForDoctor => 'डॉक्टर के लिए सवाल';

  @override
  String get apptQuestionsSubtitle => 'मुलाक़ात में पूछने के लिए सूची रखें';

  @override
  String get apptLoadFailed =>
      'अपॉइंटमेंट लोड नहीं हो सके। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get apptRetry => 'दोबारा कोशिश करें';

  @override
  String get apptAddTitle => 'अपॉइंटमेंट जोड़ें';

  @override
  String get apptEditTitle => 'अपॉइंटमेंट संपादित करें';

  @override
  String get apptDetailsSection => 'अपॉइंटमेंट विवरण';

  @override
  String get apptDateTime => 'तारीख़ और समय';

  @override
  String get apptDateTimeHint => 'बदलने के लिए टैप करें';

  @override
  String get apptDoctor => 'डॉक्टर';

  @override
  String get apptSelectDoctor => 'डॉक्टर चुनें';

  @override
  String get apptNoDoctor => 'कोई डॉक्टर नहीं';

  @override
  String get apptPickDoctorTitle => 'डॉक्टर चुनें';

  @override
  String get apptNoDoctorsOnFile =>
      'अभी कोई डॉक्टर नहीं है। आप डॉक्टर्स से जोड़ सकते हैं।';

  @override
  String get apptType => 'अपॉइंटमेंट का प्रकार';

  @override
  String get apptTypeFollowUp => 'फ़ॉलो-अप';

  @override
  String get apptTypeCheckup => 'चेकअप';

  @override
  String get apptTypeLabReview => 'लैब रिपोर्ट समीक्षा';

  @override
  String get apptTypeOther => 'अन्य';

  @override
  String get apptLocation => 'स्थान (वैकल्पिक)';

  @override
  String get apptLocationHint => 'जैसे सिटी केयर क्लिनिक, सुइट 4';

  @override
  String get apptNotes => 'नोट्स';

  @override
  String get apptOptional => 'वैकल्पिक';

  @override
  String get apptNotesHint =>
      'जैसे पिछली ब्लड टेस्ट रिपोर्ट लाएँ, खुराक बदलने के बारे में पूछें...';

  @override
  String get apptRemindersTitle => 'रिमाइंडर';

  @override
  String get apptRemindersSubtitle =>
      'अपॉइंटमेंट से पहले इस फ़ोन पर सूचना पाएँ।';

  @override
  String get apptOffsetWeek => '1 हफ़्ते पहले';

  @override
  String get apptOffsetDay => '1 दिन पहले';

  @override
  String get apptOffsetHours2 => '2 घंटे पहले';

  @override
  String get apptOffsetHour => '1 घंटे पहले';

  @override
  String get apptOffsetMinutes30 => '30 मिनट पहले';

  @override
  String apptOffsetCustom(int minutes) {
    return '$minutes मिनट पहले';
  }

  @override
  String get apptReminderNoteTitle => 'फ़ोन रिमाइंडर';

  @override
  String get apptReminderNote =>
      'रिमाइंडर इसी फ़ोन पर सेट होते हैं। नए फ़ोन पर ऐप खोलने पर वे दोबारा सेट हो जाते हैं।';

  @override
  String get apptSave => 'अपॉइंटमेंट सेव करें';

  @override
  String get apptSaved => 'अपॉइंटमेंट जोड़ा गया';

  @override
  String get apptUpdated => 'अपॉइंटमेंट अपडेट हुआ';

  @override
  String get apptDeleted => 'अपॉइंटमेंट हटाया गया';

  @override
  String get apptSaveFailed =>
      'अपॉइंटमेंट सेव नहीं हो सका। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get apptDeleteFailed =>
      'अपॉइंटमेंट हटाया नहीं जा सका। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get apptDeleteTitle => 'यह अपॉइंटमेंट हटाएँ?';

  @override
  String get apptDeleteBody => 'अपॉइंटमेंट और उसके रिमाइंडर हटा दिए जाएँगे।';

  @override
  String get apptDeleteAction => 'अपॉइंटमेंट हटाएँ';

  @override
  String get apptErrFuture => 'कृपया भविष्य की तारीख़ और समय चुनें।';

  @override
  String get apptErrTooLong => 'स्थान या नोट्स बहुत लंबे हैं।';

  @override
  String get apptErrReminders => 'कृपया अधिकतम 5 रिमाइंडर चुनें।';

  @override
  String apptNotifTitle(String doctor) {
    return '$doctor के साथ अपॉइंटमेंट';
  }

  @override
  String get apptNotifTitleNoDoctor => 'आगामी अपॉइंटमेंट';

  @override
  String apptNotifBody(String type, String when) {
    return '$type · $when';
  }

  @override
  String get apptChannelName => 'अपॉइंटमेंट रिमाइंडर';

  @override
  String get apptChannelDesc => 'डॉक्टर के आगामी अपॉइंटमेंट के रिमाइंडर';

  @override
  String get notesTitle => 'डॉक्टर के लिए नोट्स';

  @override
  String get notesBanner =>
      'ये नोट्स आपके अगले अपॉइंटमेंट में साथ जाते हैं — चर्चा के बाद टिक करें।';

  @override
  String get notesAddHint => 'सवाल या नोट जोड़ें...';

  @override
  String notesLinkSwitch(String when) {
    return 'अगले अपॉइंटमेंट से जोड़ें ($when)';
  }

  @override
  String notesLinkedTag(String when) {
    return 'अपॉइंटमेंट: $when';
  }

  @override
  String get notesDiscussed => 'चर्चा हो गई';

  @override
  String notesSummary(int open, int done) {
    return '$open खुले · $done चर्चा हुई';
  }

  @override
  String get notesClearDiscussed => 'चर्चा वाले हटाएँ';

  @override
  String get notesClearTitle => 'चर्चा वाले नोट्स हटाएँ?';

  @override
  String notesClearBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चर्चा वाले नोट्स हटा दिए जाएँगे।',
      one: '1 चर्चा वाला नोट हटा दिया जाएगा।',
    );
    return '$_temp0';
  }

  @override
  String get notesCleared => 'चर्चा वाले नोट्स हटा दिए गए';

  @override
  String get notesEditTitle => 'नोट संपादित करें';

  @override
  String get notesEditHint => 'सवाल या नोट लिखें...';

  @override
  String get notesSave => 'सेव करें';

  @override
  String get notesNextAppointment => 'अगला अपॉइंटमेंट';

  @override
  String get notesEmptyTitle => 'अभी कोई नोट नहीं';

  @override
  String get notesEmptySubtitle =>
      'अपने अगले अपॉइंटमेंट में चर्चा के लिए सवाल जोड़ें।';

  @override
  String get notesDeleted => 'नोट हटा दिया गया';

  @override
  String get notesDeleteTitle => 'यह नोट हटाएँ?';

  @override
  String get notesDeleteAction => 'हटाएँ';

  @override
  String get notesErrEmpty => 'कृपया सवाल या नोट लिखें।';

  @override
  String get notesErrTooLong => 'एक नोट में अधिकतम 500 अक्षर हो सकते हैं।';

  @override
  String get notesSaveFailed =>
      'नोट सेव नहीं हो सका। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get notesLoadFailed =>
      'नोट्स लोड नहीं हो सके। कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get notesRetry => 'दोबारा कोशिश करें';

  @override
  String notesToday(String time) {
    return 'आज, $time';
  }

  @override
  String notesYesterday(String time) {
    return 'कल · $time';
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
      other: '$count खुले सवाल',
      one: '1 खुला सवाल',
      zero: 'कोई खुला सवाल नहीं',
    );
    return '$_temp0';
  }

  @override
  String get proGateTitle => 'Solo Pro सुविधा';

  @override
  String get proGateBody =>
      'डॉक्टर, अपॉइंटमेंट और डॉक्टर के लिए नोट्स Solo Pro प्लान का हिस्सा हैं। जो आपने पहले सेव किया है वह यहीं रहेगा और देखा या हटाया जा सकता है।';

  @override
  String get proGateSeePlans => 'प्लान देखें';

  @override
  String get proReadOnlyBanner =>
      'फ़्री प्लान में केवल देखने के लिए। जोड़ने या बदलने के लिए Solo Pro लें।';

  @override
  String get medsTitle => 'दवाइयाँ';

  @override
  String medsMemberMedications(String name) {
    return '$name की दवाइयाँ';
  }

  @override
  String medsActiveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सक्रिय दवाएँ',
      one: '1 सक्रिय दवा',
    );
    return '$_temp0';
  }

  @override
  String get medsManageHeader => 'प्रबंधित करें';

  @override
  String get medsInventory => 'इन्वेंटरी';

  @override
  String medsLowBadge(int count) {
    return '$count कम';
  }

  @override
  String get medsAllergies => 'एलर्जी';

  @override
  String get medsSideEffects => 'दुष्प्रभाव';

  @override
  String get medsPharmacy => 'फ़ार्मेसी';

  @override
  String get medsSearchHint => 'दवाएँ खोजें...';

  @override
  String medsTabActive(int count) {
    return 'सक्रिय ($count)';
  }

  @override
  String medsTabArchived(int count) {
    return 'संग्रहीत ($count)';
  }

  @override
  String get medsEmptyArchived => 'कोई संग्रहीत दवा नहीं';

  @override
  String get medsEmpty => 'कोई दवा नहीं मिली';

  @override
  String medsMovedToArchived(String name) {
    return '$name को संग्रह में ले जाया गया';
  }

  @override
  String get medsDiscontinueError =>
      'दवा बंद नहीं की जा सकी। कृपया पुनः प्रयास करें।';

  @override
  String get medsDiscontinueBarrierLabel => 'दवा बंद करना ब्रंद करें';

  @override
  String get medsDiscontinue => 'बंद करें';

  @override
  String get medsLowStock => 'कम स्टॉक';

  @override
  String get medsBadgeActive => 'सक्रिय';

  @override
  String get medsScheduleNotSet => 'शेड्यूल सेट नहीं है';

  @override
  String get medsFrequencyAsNeeded => 'आवश्यकतानुसार';

  @override
  String medsFrequencySelectedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'चयनित दिनों में ${count}x',
      one: 'चयनित दिनों में 1x',
    );
    return '$_temp0';
  }

  @override
  String medsFrequencyCyclical(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}x चक्रीय',
      one: '1x चक्रीय',
    );
    return '$_temp0';
  }

  @override
  String get medsFrequencyTapering => 'घटता शेड्यूल';

  @override
  String medsFrequencyDaily(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'रोज़ ${count}x',
      one: 'रोज़ 1x',
    );
    return '$_temp0';
  }

  @override
  String medsNextDoseTomorrow(String time) {
    return 'कल $time';
  }

  @override
  String medsNextDoseWeekday(String day, String time) {
    return '$day $time';
  }

  @override
  String medsEnds(String date) {
    return '$date को समाप्त';
  }

  @override
  String medsNext(String time) {
    return 'अगली: $time';
  }

  @override
  String get medsWeekdayMon => 'सोम';

  @override
  String get medsWeekdayTue => 'मंगल';

  @override
  String get medsWeekdayWed => 'बुध';

  @override
  String get medsWeekdayThu => 'गुरु';

  @override
  String get medsWeekdayFri => 'शुक्र';

  @override
  String get medsWeekdaySat => 'शनि';

  @override
  String get medsWeekdaySun => 'रवि';

  @override
  String get medsFormCapsule => 'कैप्सूल';

  @override
  String get medsFormDrops => 'बूँदें';

  @override
  String get medsFormInjection => 'इंजेक्शन';

  @override
  String medsDayOf(int day, int total) {
    return 'दिन $day / $total';
  }

  @override
  String medsDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन शेष',
      one: '1 दिन शेष',
    );
    return '$_temp0';
  }

  @override
  String medsUnitTablet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'गोलियाँ',
      one: 'गोली',
    );
    return '$_temp0';
  }

  @override
  String medsUnitCapsule(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'कैप्सूल',
      one: 'कैप्सूल',
    );
    return '$_temp0';
  }

  @override
  String medsUnitBottle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'बोतलें',
      one: 'बोतल',
    );
    return '$_temp0';
  }

  @override
  String medsUnitDose(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'खुराकें',
      one: 'खुराक',
    );
    return '$_temp0';
  }

  @override
  String get inventoryTitle => 'इन्वेंटरी';

  @override
  String inventoryMedicationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दवाएँ',
      one: '1 दवा',
    );
    return '$_temp0';
  }

  @override
  String get inventoryTrackedSupply => 'ट्रैक किया गया स्टॉक';

  @override
  String inventoryLowStockCount(int count) {
    return '$count कम स्टॉक';
  }

  @override
  String get inventoryFilterAll => 'सभी';

  @override
  String get inventoryFilterLow => 'कम स्टॉक';

  @override
  String get inventoryFilterOk => 'ठीक';

  @override
  String get inventoryEmptyFilter => 'इस फ़िल्टर में कोई दवा नहीं';

  @override
  String get inventoryStatusLow => 'कम';

  @override
  String get inventoryStatusOk => 'ठीक';

  @override
  String get inventoryRunningLow => 'खत्म होने वाला — रीफ़िल ऑर्डर करें';

  @override
  String get inventoryRefill => 'रीफ़िल →';

  @override
  String get inventoryAdjustCount => 'गिनती समायोजित करें';

  @override
  String get inventorySufficient => 'पर्याप्त स्टॉक';

  @override
  String get inventoryEdit => 'संपादित करें';

  @override
  String inventoryCountUpdated(String name, int count) {
    return '$name को $count पर अपडेट किया गया';
  }

  @override
  String inventorySupplyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$count दिन',
      one: '~1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get inventoryAdjustSave => 'गिनती सहेजें';

  @override
  String inventoryCurrentOnHand(int quantity, String unit) {
    return 'वर्तमान में उपलब्ध: $quantity $unit';
  }

  @override
  String inventoryAfterRefill(int quantity) {
    return 'रीफ़िल के बाद: $quantity';
  }

  @override
  String inventoryFullBottle(int quantity) {
    return 'पूरी बोतल: $quantity';
  }

  @override
  String inventoryHalfPack(int quantity) {
    return 'आधा पैक: $quantity';
  }

  @override
  String get addManualColorWhite => 'सफ़ेद';

  @override
  String get addManualColorYellow => 'पीला';

  @override
  String get addManualColorPink => 'गुलाबी';

  @override
  String get addManualColorBlue => 'नीला';

  @override
  String get addManualColorOrange => 'नारंगी';

  @override
  String get addManualColorPeach => 'आड़ू';

  @override
  String get addManualColorGreen => 'हरा';

  @override
  String get addManualDraftSaved =>
      'ड्राफ़्ट सहेजा गया — इसे बाद में पूरा करें!';

  @override
  String get addMedTitle => 'दवा जोड़ें';

  @override
  String get addManualRxVerified => 'Rx सत्यापित';

  @override
  String get medsMedicationDetails => 'दवा विवरण';

  @override
  String get medsFieldName => 'दवा का नाम';

  @override
  String get medsFieldStrength => 'मात्रा';

  @override
  String get medsFieldForm => 'दवा का रूप';

  @override
  String get addManualSelectForm => 'रूप चुनें';

  @override
  String get addManualColorOptional => 'रंग (वैकल्पिक)';

  @override
  String get medsFieldInstructions => 'विशेष निर्देश';

  @override
  String get addManualOptional => 'वैकल्पिक';

  @override
  String get addManualInstructionsHint =>
      'उदा. नाश्ते के बाद भोजन के साथ लें, अंगूर से बचें...';

  @override
  String get addManualContinueToSchedule => 'शेड्यूल पर जारी रखें →';

  @override
  String get addManualSaveDraft => 'ड्राफ़्ट के रूप में सहेजें';

  @override
  String get addManualNameHint => 'दवा का नाम दर्ज करें';

  @override
  String get addManualMatchesIndex => 'नैदानिक सूचकांक से मेल खाता है';

  @override
  String get addManualStrengthHint => 'उदा. 500';

  @override
  String get addManualFormOther => 'अन्य';

  @override
  String get addManualFormOtherSubtitle => 'एक और दवा रूप दर्ज करें';

  @override
  String get addManualCustomForm => 'कस्टम दवा रूप';

  @override
  String get addManualCustomFormHint => 'उदा. क्रीम, इनहेलर, पैच, स्प्रे...';

  @override
  String get addManualCustomFormRequired => 'कृपया दवा का रूप दर्ज करें';

  @override
  String get addManualInteractionTitle => 'स्वचालित इंटरैक्शन जाँच';

  @override
  String get addManualInteractionBody =>
      'अगले चरण में हम इस खुराक की तुलना आपकी पहले से दर्ज दवाओं से करेंगे।';

  @override
  String get addMedScanLabel => 'लेबल स्कैन करें';

  @override
  String get addMedSearch => 'खोजें';

  @override
  String get addMedManualEntry => 'मैनुअल एंट्री';

  @override
  String addMedMatchingCount(int count) {
    return 'मेल खाती दवाएँ ($count)';
  }

  @override
  String get addMedTipTitle => 'सुझाव: पैकेट देखें';

  @override
  String get addMedTipBody =>
      'वही विकल्प चुनें जो आपकी दवा के पैकेट पर छपे नाम और मात्रा से मेल खाता हो।';

  @override
  String get addMedSearchFailed => 'खोज नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get addMedCheckFailedTitle => 'इंटरैक्शन की जाँच नहीं हो सकी';

  @override
  String get addMedCheckFailedBody =>
      'हम आपकी दूसरी दवाएँ पढ़ नहीं सके, इसलिए इस दवा की दोहराव या इंटरैक्शन के लिए जाँच नहीं हुई। फिर कोशिश करें या बिना जाँच आगे बढ़ें।';

  @override
  String get addMedCheckSkip => 'बिना जाँच आगे बढ़ें';

  @override
  String get addMedCantFind => 'अपनी दवा नहीं मिल रही?';

  @override
  String get addMedAddManually => 'मैन्युअल रूप से जोड़ें';

  @override
  String get addMedEmptyTitle => 'दवा खोजें';

  @override
  String get addMedEmptySubtitle =>
      'ऊपर दवा का नाम दर्ज करें या उसका लेबल स्कैन करें';

  @override
  String get addMedNoResultsTitle => 'कोई दवा नहीं मिली';

  @override
  String addMedNoResultsFor(String query) {
    return '\"$query\" के लिए कोई परिणाम नहीं';
  }

  @override
  String get addMedSelectAction => 'चुनें ›';

  @override
  String get reviewScanNameRequired => 'कृपया दवा का नाम दर्ज करें।';

  @override
  String get reviewScanStrengthRequired => 'कृपया दवा की मात्रा दर्ज करें।';

  @override
  String get reviewScanTitle => 'स्कैन की समीक्षा करें';

  @override
  String get scanCaptureFailed => 'कैप्चर विफल — पुनः प्रयास करें।';

  @override
  String get scanCaptureError => 'छवि कैप्चर नहीं हो सकी। पुनः प्रयास करें।';

  @override
  String get scanGalleryError => 'छवि नहीं खुल सकी। पुनः प्रयास करें।';

  @override
  String scanDetectedOne(String name) {
    return '✓ पता चला: $name';
  }

  @override
  String scanDetectedCount(int count) {
    return '✓ $count दवाएँ पता चलीं';
  }

  @override
  String get scanTextNoMedicine =>
      'पाठ पता चला, लेकिन दवा विवरण की पहचान नहीं हो सकी।';

  @override
  String get scanNoText =>
      'कोई पाठ नहीं मिला। दस्तावेज़ को स्पष्ट, सपाट और अच्छी रोशनी में रखें।';

  @override
  String get scanReadError => 'छवि पढ़ी नहीं जा सकी। पुनः प्रयास करें।';

  @override
  String get scanRescanAgain => 'कृपया दवा को फिर से स्कैन करें।';

  @override
  String get scanFitFrameHint =>
      'दवा का लेबल या पूरा नुस्खा फ्रेम के अंदर रखें';

  @override
  String get scanEnterManually => 'दवा मैन्युअल रूप से दर्ज करें';

  @override
  String get scanRetakePhoto => 'फ़ोटो दोबारा लें';

  @override
  String get scanReadingPrescription => 'नुस्खा पढ़ा जा रहा है...';

  @override
  String get scanStatusReading => 'पढ़ा जा रहा है';

  @override
  String get scanStatusFound => 'मिला';

  @override
  String get scanStatusInFrame => 'फ्रेम में';

  @override
  String get scanStatusReady => 'तैयार';

  @override
  String get scanCameraUnavailable => 'कैमरा उपलब्ध नहीं';

  @override
  String get scanStartingCamera => 'कैमरा शुरू हो रहा है...';

  @override
  String get scanCapturingDocument => 'दस्तावेज़ कैप्चर हो रहा है...';

  @override
  String get scanReadingMedicineText => 'दवा का पाठ पढ़ा जा रहा है...';

  @override
  String get scanMedicineDetected => 'दवा पता चली';

  @override
  String scanMedicinesDetected(int count) {
    return '$count दवाएँ पता चलीं';
  }

  @override
  String get scanImageCaptured => 'छवि कैप्चर की गई';

  @override
  String get scanMedicineOrRxDetected => 'दवा या नुस्खा पता चला';

  @override
  String get scanPointCameraHint => 'कैमरा दवा या नुस्खे की ओर करें';

  @override
  String get scanFlash => 'फ्लैश';

  @override
  String get scanShutter => 'स्कैन';

  @override
  String get scanGallery => 'गैलरी';

  @override
  String get scanTryAgain => 'पुनः प्रयास करें';

  @override
  String scanMedicineBadgeNumber(int index) {
    return 'दवा $index पता चली';
  }

  @override
  String get scanMedicineBadgeSingular => 'दवा पता चली';

  @override
  String get scanFieldStrength => 'मात्रा';

  @override
  String get scanFieldForm => 'रूप';

  @override
  String get scanFieldFrequency => 'आवृत्ति';

  @override
  String get medsFieldInstructionsShort => 'निर्देश';

  @override
  String get scanReviewAdd => 'समीक्षा करें और दवा जोड़ें';

  @override
  String get stepSchedule => 'शेड्यूल';

  @override
  String get reviewScanScanned => 'स्कैन किया गया';

  @override
  String get reviewScanReadSuccess =>
      'हमने ये विवरण आपके लेबल से पढ़े हैं — जाँचें और ज़रूरत हो तो ठीक करें!';

  @override
  String get reviewScanInstructionsHint => 'दवा के निर्देश दर्ज करें';

  @override
  String get reviewScanStrengthUnclear =>
      'फ़ोटो में मात्रा फ़ील्ड स्पष्ट नहीं थी — कृपया मैन्युअल रूप से जाँचें।';

  @override
  String get reviewScanRequired => 'आवश्यक';

  @override
  String get reviewScanStrengthHint => 'मात्रा दर्ज करें, उदा. 500mg';

  @override
  String get reviewScanConfirmContinue => 'पुष्टि करें और आगे बढ़ें →';

  @override
  String get couldNotLoadSettings => 'सेटिंग्स लोड नहीं की जा सकीं';

  @override
  String get notificationsTitle => 'नोटिफिकेशन';

  @override
  String get sectionAlertTypes => 'अलर्ट प्रकार';

  @override
  String get sectionEscalationTiming => 'एस्कलेशन समय';

  @override
  String get sectionQuietHours => 'शांत घंटे';

  @override
  String get escalationLabel => 'फिर से रिमाइंड करें';

  @override
  String get escalationMinutesDesc =>
      'अगर खुराक की पुष्टि नहीं होती, तो फिर से रिमाइंड करें';

  @override
  String get quietHoursLabel => 'शांत घंटे';

  @override
  String get quietHoursDoseNote =>
      'शांत समय केवल रिफ़िल और अपॉइंटमेंट अलर्ट में देरी करता है। आपकी अपनी खुराक के रिमाइंडर हमेशा समय पर बजते हैं।';

  @override
  String get btnSavePreferences => 'प्राथमिकताएं सहेजें';

  @override
  String get snackbarSaved => 'प्राथमिकताएं सहेज ली गईं';

  @override
  String get snackbarSavedDone => 'प्राथमिकताएं सहेज ली गईं!';

  @override
  String minutesFormat(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String get appBlockedUpdateTitle => 'अपडेट आवश्यक है';

  @override
  String get appBlockedUpdateBody =>
      'MedRemind का यह संस्करण अब समर्थित नहीं है। जारी रखने के लिए अपडेट करें। इस डिवाइस पर पहले से तय रिमाइंडर बजते रहेंगे।';

  @override
  String get appBlockedUpdateButton => 'अभी अपडेट करें';

  @override
  String get appBlockedMaintenanceTitle => 'रखरखाव जारी है';

  @override
  String get appBlockedMaintenanceBody =>
      'सुधार के दौरान MedRemind कुछ समय के लिए उपलब्ध नहीं है। इस डिवाइस पर पहले से तय रिमाइंडर फिर भी बजेंगे। कृपया थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get appBlockedRetryButton => 'फिर कोशिश करें';

  @override
  String get legalReconsentTitle => 'कृपया हमारी शर्तें स्वीकार करें';

  @override
  String get legalReconsentBody =>
      'MedRemind का उपयोग जारी रखने के लिए सेवा की शर्तें और गोपनीयता नीति पढ़कर स्वीकार करें। इस डिवाइस पर पहले से तय रिमाइंडर बजते रहेंगे।';

  @override
  String get legalReconsentAgree =>
      'मैंने सेवा की शर्तें और गोपनीयता नीति पढ़ ली हैं और मैं सहमत हूँ';

  @override
  String get legalReconsentAccept => 'स्वीकार करें और जारी रखें';

  @override
  String get legalReconsentSignOut => 'साइन आउट';

  @override
  String get legalReconsentError =>
      'आपका चुनाव सहेजा नहीं जा सका। कृपया फिर कोशिश करें।';

  @override
  String get supportRequestTitle => 'अनुरोध भेजें';

  @override
  String get supportRequestIntro =>
      'हमें बताएँ क्या गड़बड़ हुई या आपको क्या चाहिए। हमारी टीम ईमेल से जवाब देगी।';

  @override
  String get supportRequestSubjectLabel => 'विषय';

  @override
  String get supportRequestSubjectHint => 'जैसे: रिमाइंडर नहीं बज रहे';

  @override
  String get supportRequestBodyLabel => 'विवरण';

  @override
  String get supportRequestBodyHint =>
      'समस्या और आप क्या होने की उम्मीद कर रहे थे, बताएँ';

  @override
  String get supportRequestSend => 'अनुरोध भेजें';

  @override
  String get supportRequestSubjectRequired => 'कृपया विषय लिखें';

  @override
  String get supportRequestBodyRequired => 'कृपया अपना अनुरोध बताएँ';

  @override
  String get supportRequestSent =>
      'अनुरोध भेज दिया गया। धन्यवाद, हम ईमेल से जवाब देंगे।';

  @override
  String get supportRequestQueued =>
      'कनेक्शन नहीं है। आपका अनुरोध सहेजा गया है और ऑनलाइन होते ही अपने आप भेज दिया जाएगा।';

  @override
  String get supportRequestError =>
      'आपका अनुरोध भेजा नहीं जा सका। कृपया फिर कोशिश करें।';

  @override
  String get supportRequestSignIn => 'अनुरोध भेजने के लिए कृपया साइन इन करें।';

  @override
  String helpSupportEmailOpenFailed(String email) {
    return 'आपका ईमेल ऐप नहीं खुल सका। हमें $email पर लिखें';
  }

  @override
  String get appLockTitle => 'MedRemind लॉक है';

  @override
  String get appLockSubtitle =>
      'जारी रखने के लिए फिंगरप्रिंट, चेहरे या फ़ोन के PIN से अनलॉक करें।';

  @override
  String get appLockUnlock => 'अनलॉक करें';

  @override
  String get appLockSignOut => 'साइन आउट';

  @override
  String get appLockReasonUnlock => 'MedRemind अनलॉक करें';

  @override
  String get appLockReasonEnable => 'ऐप लॉक चालू करने के लिए पुष्टि करें';

  @override
  String get appLockReasonDisable => 'ऐप लॉक बंद करने के लिए पुष्टि करें';

  @override
  String get appLockUnsupported =>
      'ऐप लॉक इस्तेमाल करने के लिए पहले इस फ़ोन में स्क्रीन लॉक या फिंगरप्रिंट सेट करें।';

  @override
  String get appLockNotVerified =>
      'आपकी पहचान की पुष्टि नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get rptTitle => 'रिपोर्ट बनाएँ';

  @override
  String get rptProfile => 'प्रोफ़ाइल';

  @override
  String get rptProfileHelp =>
      'रिपोर्ट उसी प्रोफ़ाइल की बनती है जिसे आप देख रहे हैं।';

  @override
  String get rptDateRange => 'अवधि';

  @override
  String rptDaysTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get rptPreset7 => 'पिछले 7 दिन';

  @override
  String get rptPreset30 => 'पिछले 30 दिन';

  @override
  String get rptPreset90 => 'पिछले 90 दिन';

  @override
  String get rptPresetCustom => 'कस्टम';

  @override
  String get rptFrom => 'से';

  @override
  String get rptTo => 'तक';

  @override
  String get rptErrFromAfterTo =>
      'शुरू की तारीख़ अंत की तारीख़ से पहले होनी चाहिए।';

  @override
  String get rptErrTooLong => 'एक रिपोर्ट अधिकतम 365 दिनों की हो सकती है।';

  @override
  String get rptErrFuture => 'अंत की तारीख़ भविष्य में नहीं हो सकती।';

  @override
  String get rptData => 'शामिल करने वाला डेटा';

  @override
  String rptSelectedCount(int count) {
    return '$count चुने गए';
  }

  @override
  String get rptOptAdherence => 'दवा नियमितता';

  @override
  String get rptOptVitals => 'वाइटल्स';

  @override
  String get rptOptSideEffects => 'साइड इफ़ेक्ट';

  @override
  String get rptOptAdherenceDesc =>
      'दिन और दवा के हिसाब से ली गई, छूटी और छोड़ी गई खुराकें';

  @override
  String get rptOptVitalsDesc => 'ब्लड प्रेशर, ग्लूकोज़, वज़न और हार्ट रेट';

  @override
  String get rptOptSideEffectsDesc => 'लक्षण, गंभीरता और नोट्स';

  @override
  String get rptHealthAccessNote =>
      'वाइटल्स और साइड इफ़ेक्ट के लिए इस प्रोफ़ाइल की हेल्थ एक्सेस चाहिए।';

  @override
  String get rptSelectOne => 'कम से कम एक डेटा प्रकार चुनें।';

  @override
  String get rptSummaryTitle => 'आपकी रिपोर्ट में होगा';

  @override
  String get rptLargeNote =>
      'लंबी अवधि की रिपोर्ट बनने में थोड़ा ज़्यादा समय लग सकता है।';

  @override
  String get rptGenerate => 'रिपोर्ट बनाएँ';

  @override
  String get rptLoadingData => 'आपका डेटा लोड हो रहा है…';

  @override
  String get rptBuilding => 'PDF और CSV तैयार हो रहे हैं…';

  @override
  String get rptPrivacyNote =>
      'रिपोर्ट इसी फ़ोन पर बनती है। सर्वर पर कुछ नहीं भेजा जाता।';

  @override
  String get rptReadyTitle => 'रिपोर्ट तैयार है';

  @override
  String rptSectionNotIncluded(String section) {
    return 'शामिल नहीं: $section';
  }

  @override
  String rptSectionTruncated(String section) {
    return 'सिर्फ़ सबसे नई प्रविष्टियाँ शामिल हैं: $section';
  }

  @override
  String rptFileInfo(String pdf, String csv) {
    return 'PDF $pdf · CSV $csv';
  }

  @override
  String get rptNoDataTitle => 'इस अवधि में कोई डेटा नहीं';

  @override
  String get rptNoDataBody =>
      'इन तारीख़ों के लिए रिपोर्ट करने को कुछ नहीं है। लंबी अवधि आज़माएँ।';

  @override
  String get rptTooLargeTitle => 'यह अवधि बहुत बड़ी है';

  @override
  String get rptTooLargeBody => 'कृपया छोटी अवधि चुनें और दोबारा कोशिश करें।';

  @override
  String get rptErrorTitle => 'रिपोर्ट नहीं बन सकी';

  @override
  String get rptErrorBody => 'कनेक्शन जाँचें और दोबारा कोशिश करें।';

  @override
  String get rptTryAgain => 'दोबारा कोशिश करें';

  @override
  String get rptChangeOptions => 'अवधि या विकल्प बदलें';

  @override
  String get rptLTitle => 'MedRemind स्वास्थ्य रिपोर्ट';

  @override
  String get rptLSubtitle => 'दवा नियमितता रिपोर्ट';

  @override
  String get rptLProfile => 'प्रोफ़ाइल';

  @override
  String get rptLDateRange => 'अवधि';

  @override
  String get rptLGeneratedAt => 'बनाया गया';

  @override
  String get rptLDisclaimerLabel => 'अस्वीकरण';

  @override
  String get rptLDisclaimer =>
      'यह रिपोर्ट ऐप में दर्ज जानकारी से बनी है। यह चिकित्सीय निदान नहीं है। कृपया इसे अपने डॉक्टर से साझा करें।';

  @override
  String get rptLAdherenceSummary => 'नियमितता का सार';

  @override
  String get rptLAdherenceByDay => 'दिन के हिसाब से नियमितता';

  @override
  String get rptLAdherenceByMedication => 'दवा के हिसाब से नियमितता';

  @override
  String get rptLMissedReasons => 'कारण के हिसाब से छूटी और छोड़ी गई खुराकें';

  @override
  String get rptLVitals => 'वाइटल्स (दैनिक सार)';

  @override
  String get rptLSideEffects => 'साइड इफ़ेक्ट';

  @override
  String get rptLDate => 'तारीख़';

  @override
  String get rptLDateTime => 'तारीख़ और समय';

  @override
  String get rptLMedication => 'दवा';

  @override
  String get rptLTaken => 'ली गईं';

  @override
  String get rptLMissed => 'छूटीं';

  @override
  String get rptLSkipped => 'छोड़ी गईं';

  @override
  String get rptLPending => 'लंबित';

  @override
  String get rptLAdherencePercent => 'नियमितता %';

  @override
  String get rptLReason => 'कारण';

  @override
  String get rptLCount => 'संख्या';

  @override
  String get rptLType => 'प्रकार';

  @override
  String get rptLReadings => 'रीडिंग';

  @override
  String get rptLAverage => 'औसत';

  @override
  String get rptLMin => 'न्यूनतम';

  @override
  String get rptLMax => 'अधिकतम';

  @override
  String get rptLUnit => 'इकाई';

  @override
  String get rptLSymptom => 'लक्षण';

  @override
  String get rptLSeverity => 'गंभीरता (1-5)';

  @override
  String get rptLNotes => 'नोट्स';

  @override
  String get rptLReasonForgot => 'भूल गया';

  @override
  String get rptLReasonSideEffect => 'साइड इफ़ेक्ट';

  @override
  String get rptLReasonRanOut => 'दवा खत्म हो गई';

  @override
  String get rptLReasonOther => 'अन्य';

  @override
  String get rptLReasonUnspecified => 'कोई कारण नहीं बताया';

  @override
  String get rptLVitalBloodPressure => 'ब्लड प्रेशर';

  @override
  String get rptLVitalGlucose => 'ग्लूकोज़';

  @override
  String get rptLVitalWeight => 'वज़न';

  @override
  String get rptLVitalHeartRate => 'हार्ट रेट';

  @override
  String get rptLNoData => 'इस अवधि में कोई डेटा नहीं';

  @override
  String get rptLNotAvailable =>
      'उपलब्ध नहीं (एक्सेस नहीं, या लोड नहीं हो सका)';

  @override
  String get rptLTruncated =>
      'सिर्फ़ सबसे नई प्रविष्टियाँ दिखाई गई हैं (सीमा पूरी)';

  @override
  String get rptLOverallAdherence => 'कुल नियमितता';

  @override
  String get rptLDecidedDoses => 'खुराकें जिनका नतीजा तय है';

  @override
  String get rptLDayOverview => 'दिन-ब-दिन';

  @override
  String get rptLLegendAllTaken => 'सब ली गईं';

  @override
  String get rptLLegendMissed => 'छूटीं';

  @override
  String get rptLLegendSkipped => 'छोड़ी गईं';

  @override
  String get rptLLegendPending => 'लंबित';

  @override
  String get rptLLegendNoDoses => 'कोई खुराक नहीं';

  @override
  String rptLPage(int page, int pages) {
    return 'पृष्ठ $page / $pages';
  }

  @override
  String get rptPreviewPdf => 'PDF पूर्वावलोकन';

  @override
  String get rptSharePdf => 'PDF साझा करें';

  @override
  String get rptShareCsv => 'CSV साझा करें';

  @override
  String get rptShareFailed => 'फ़ाइल साझा नहीं हो सकी। कृपया फिर कोशिश करें।';

  @override
  String get rptViewerTitle => 'PDF पूर्वावलोकन';

  @override
  String get rptShareSubject => 'MedRemind स्वास्थ्य रिपोर्ट';

  @override
  String get rptViewerError => 'PDF नहीं दिखाई जा सकी।';

  @override
  String get rptProTitle => 'लंबी रिपोर्ट Pro सुविधा है';

  @override
  String get rptProBody =>
      'मुफ़्त रिपोर्ट पिछले 7 दिनों को कवर करती है। Solo Pro के साथ आप 30 दिन, 90 दिन या एक साल तक की कोई भी अवधि चुन सकते हैं।';

  @override
  String get rptProBadge => 'Pro';

  @override
  String get aiConsentTitle => 'AI सहायक इस्तेमाल करने से पहले';

  @override
  String get aiConsentIntro =>
      'सहायक आपकी दवाओं के बारे में सुरक्षित मार्गदर्शन और आधिकारिक दवा लेबल की जानकारी दिखाता है। AI से लिखे उत्तर अभी उपलब्ध नहीं हैं, इसलिए किसी AI सेवा को कुछ नहीं भेजा जाता।';

  @override
  String get aiConsentSentTitle => 'क्या सहेजा और साझा किया जाता है';

  @override
  String get aiConsentSentBody =>
      'आपकी चैट आपके MedRemind खाते में तब तक सहेजी रहती हैं जब तक आप उन्हें हटा न दें। दवा का लेबल खोजने के लिए दवा का नाम FDA की सार्वजनिक लेबल सेवा (openFDA) को भेजा जाता है।';

  @override
  String get aiConsentNeverTitle => 'खोज के साथ क्या नहीं भेजा जाता';

  @override
  String get aiConsentNeverBody =>
      'आपका नाम, जन्म तिथि, ई-मेल, फ़ोन नंबर या आपके बारे में कोई और जानकारी।';

  @override
  String get aiConsentLimits =>
      'सहायक डॉक्टर नहीं है। यह आपकी खुराक कभी नहीं बदलता, निदान नहीं करता, और चिकित्सा से जुड़े सवाल हमेशा आपके डॉक्टर या फ़ार्मासिस्ट के पास भेजता है। आप इसे कभी भी सेटिंग्स > गोपनीयता और सुरक्षा में बंद कर सकते हैं।';

  @override
  String get aiConsentAgree => 'मैं सहमत हूँ';

  @override
  String get aiConsentNotNow => 'अभी नहीं';

  @override
  String get aiConsentSaveFailed =>
      'आपकी पसंद सहेजी नहीं जा सकी। कृपया कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get aiSettingTitle => 'AI सहायक';

  @override
  String get aiSettingSubtitle =>
      'सहायक का उपयोग करें और उसकी चैट अपने खाते में सहेजें';

  @override
  String get aiSettingWithdrawn => 'AI सहायक बंद कर दिया गया';

  @override
  String get aiSafetyEmergency =>
      'यह आपात स्थिति हो सकती है। कृपया अभी अपने देश का आपातकालीन नंबर मिलाएँ या पास के किसी व्यक्ति से मदद लें। मैं आपात स्थिति में मदद नहीं कर सकता।';

  @override
  String get aiSafetyDoseChange =>
      'मैं किसी भी दवा को बदलने, छोड़ने, बंद करने या ज़्यादा लेने की सलाह नहीं दे सकता। यह फ़ैसला आपके डॉक्टर या फ़ार्मासिस्ट का है। कृपया पहले उनसे पूछें।';

  @override
  String get aiSafetyDiagnosis =>
      'मैं लक्षणों का निदान नहीं कर सकता और न बता सकता हूँ कि कोई दाना, दर्द या रिपोर्ट क्या दर्शाती है। कृपया किसी डॉक्टर को दिखाएँ।';

  @override
  String get aiReplyBlocked =>
      'मैं इसका जवाब सुरक्षित रूप से नहीं दे सकता। कृपया अपने डॉक्टर या फ़ार्मासिस्ट से पूछें।';

  @override
  String get aiDisclaimer => 'केवल सामान्य जानकारी, चिकित्सा सलाह नहीं।';

  @override
  String get aiChatTitle => 'AI सहायक';

  @override
  String get aiChatStatus => 'आधिकारिक लेबल की जानकारी और सुरक्षित मार्गदर्शन';

  @override
  String get aiChatInputHint => 'अपनी दवा के बारे में पूछें...';

  @override
  String get aiChatFooter =>
      'यह चिकित्सा सलाह नहीं है। हमेशा अपने डॉक्टर या फ़ार्मासिस्ट से पूछें।';

  @override
  String get aiChatCaution =>
      'जवाब आपकी दवाओं की सूची और FDA के आधिकारिक दवा लेबल पर आधारित हैं।';

  @override
  String get aiChatUnavailable =>
      'AI से लिखे जवाब अभी उपलब्ध नहीं हैं। फिर भी आप पूछ सकते हैं कि आपकी कोई दवा किस लिए इस्तेमाल होती है, या उसके दुष्प्रभाव, चेतावनियाँ और परस्पर क्रियाएँ क्या हैं, और मैं FDA का आधिकारिक लेबल दिखाऊँगा।';

  @override
  String aiChatLabelNotFound(String name) {
    return '$name के लिए मुझे FDA का आधिकारिक लेबल नहीं मिला। कृपया अपने फ़ार्मासिस्ट से पूछें।';
  }

  @override
  String get aiChatLabelUnavailable =>
      'अभी FDA लेबल लोड नहीं हो सका। कृपया कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get aiChatSaveFailed => 'यह संदेश आपके इतिहास में सहेजा नहीं जा सका।';

  @override
  String get aiChatFull => 'यह चैट भर गई है। कृपया नई चैट शुरू करें।';

  @override
  String get aiChatNewChat => 'नई चैट';

  @override
  String get aiChatLoadFailed => 'यह चैट खोली नहीं जा सकी।';

  @override
  String aiChatAskSideEffects(String name) {
    return '$name के दुष्प्रभाव क्या हैं?';
  }

  @override
  String aiChatAskUsedFor(String name) {
    return '$name किस लिए इस्तेमाल होती है?';
  }

  @override
  String aiChatAskWarnings(String name) {
    return '$name की चेतावनियाँ क्या हैं?';
  }

  @override
  String get aiChatSuggested => 'सुझाए गए सवाल';

  @override
  String get aiChatEmptyHint =>
      'अपनी किसी दवा के बारे में पूछें। मैं उसका आधिकारिक FDA लेबल दिखा सकता हूँ।';

  @override
  String get aiHistoryTitle => 'चैट इतिहास';

  @override
  String get aiHistoryNew => 'नई चैट शुरू करें';

  @override
  String get aiHistoryPast => 'पिछली बातचीत';

  @override
  String get aiHistoryHint => 'जारी रखने के लिए किसी बातचीत पर टैप करें';

  @override
  String get aiHistorySaved =>
      'चैट आपके खाते में सहेजी जाती हैं। आप उन्हें कभी भी हटा सकते हैं।';

  @override
  String get aiHistoryEmpty => 'अभी कोई बातचीत नहीं';

  @override
  String get aiHistoryEmptyBody => 'सहायक के साथ आपकी चैट यहाँ दिखेंगी।';

  @override
  String get aiHistoryError => 'आपकी चैट लोड नहीं हो सकीं।';

  @override
  String get aiHistoryDeleteTitle => 'यह चैट हटाएँ?';

  @override
  String get aiHistoryDeleteBody =>
      'बातचीत और उसके सभी संदेश हट जाएँगे। इसे वापस नहीं किया जा सकता।';

  @override
  String get aiHistoryDelete => 'हटाएँ';

  @override
  String get aiHistoryDeleted => 'चैट हट गई';

  @override
  String get aiHistoryDeleteFailed => 'चैट हटाई नहीं जा सकी।';

  @override
  String get aiHistoryToday => 'आज';

  @override
  String get aiHistoryYesterday => 'कल';

  @override
  String get communityTitle => 'समुदाय';

  @override
  String get communityCreateTitle => 'अपना समुदाय प्रोफ़ाइल बनाएँ';

  @override
  String get communityEditTitle => 'प्रोफ़ाइल बदलें';

  @override
  String get communityPrivacyNote =>
      'यह नाम सार्वजनिक है। अपना असली नाम, ईमेल या फ़ोन नंबर न डालें। यहाँ कोई भी आपकी दवाएँ या स्वास्थ्य जानकारी नहीं देख सकता।';

  @override
  String get communityPseudonymLabel => 'उपनाम';

  @override
  String get communityPseudonymHint => 'जैसे calm_river';

  @override
  String get communitySuggest => 'नाम सुझाएँ';

  @override
  String get communityAvatarLabel => 'अवतार चुनें';

  @override
  String get communityBioLabel => 'आपके बारे में (वैकल्पिक)';

  @override
  String get communityJoin => 'समुदाय से जुड़ें';

  @override
  String get communitySave => 'सहेजें';

  @override
  String get communitySaveFailed =>
      'सहेजा नहीं जा सका। कृपया कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get communityLoadFailed =>
      'समुदाय नहीं खुल सका। कृपया कनेक्शन जाँचें।';

  @override
  String get communityRetry => 'फिर कोशिश करें';

  @override
  String get communityYourProfile => 'आपका समुदाय प्रोफ़ाइल';

  @override
  String get communityEditAction => 'प्रोफ़ाइल बदलें';

  @override
  String get communityProfileSaved => 'प्रोफ़ाइल सहेजा गया';

  @override
  String get communityErrEmpty => 'कृपया एक नाम लिखें।';

  @override
  String get communityErrTooShort => 'कम से कम 3 अक्षर इस्तेमाल करें।';

  @override
  String get communityErrTooLong => 'यह बहुत लंबा है।';

  @override
  String get communityErrChars =>
      'केवल अक्षर, अंक, बिंदु, डैश और अंडरस्कोर इस्तेमाल करें।';

  @override
  String get communityErrContact =>
      'कृपया ईमेल, फ़ोन नंबर या वेब लिंक न डालें।';

  @override
  String get communityGroupsTitle => 'समूह';

  @override
  String get communityGroupsEmpty => 'अभी कोई समूह नहीं है।';

  @override
  String get communityFeedEmpty => 'इस समूह में अभी कोई पोस्ट नहीं है।';

  @override
  String get communityDeletedAuthor => '[हटाया गया]';

  @override
  String get communityEdited => 'संपादित';

  @override
  String get communityAgoNow => 'अभी';

  @override
  String communityAgoMinutes(int n) {
    return '$n मिनट पहले';
  }

  @override
  String communityAgoHours(int n) {
    return '$n घंटे पहले';
  }

  @override
  String communityAgoDays(int n) {
    return '$n दिन पहले';
  }

  @override
  String get communityLoadMoreFailed =>
      'और लोड नहीं हो सका। फिर कोशिश करने के लिए टैप करें।';

  @override
  String communityVotesLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n वोट',
      one: '1 वोट',
    );
    return '$_temp0';
  }

  @override
  String get communityNewPost => 'नई पोस्ट';

  @override
  String get communityEditPost => 'पोस्ट बदलें';

  @override
  String get communityPostHint => 'समूह के साथ कुछ साझा करें…';

  @override
  String get communityPostButton => 'पोस्ट करें';

  @override
  String get communityPostSafety =>
      'कृपया यहाँ चिकित्सा सलाह न माँगें और न दें। अपने डॉक्टर या फ़ार्मासिस्ट से बात करें।';

  @override
  String get communityDenied =>
      'सहेजा नहीं जा सका। हो सकता है पोस्ट अब उपलब्ध न हो।';

  @override
  String get communityNoProfile => 'पहले अपना समुदाय प्रोफ़ाइल बनाएँ।';

  @override
  String get communityDeletePostTitle => 'यह पोस्ट हटाएँ?';

  @override
  String get communityDeleteCommentTitle => 'यह टिप्पणी हटाएँ?';

  @override
  String get communityDeleteBody => 'इसे वापस नहीं किया जा सकता।';

  @override
  String get communityDelete => 'हटाएँ';

  @override
  String get communityEdit => 'बदलें';

  @override
  String get communityCommentsTitle => 'टिप्पणियाँ';

  @override
  String communityCommentsCount(int n) {
    return '$n टिप्पणियाँ';
  }

  @override
  String get communityNoComments => 'अभी कोई टिप्पणी नहीं। पहले आप लिखें।';

  @override
  String get communityCommentHint => 'टिप्पणी लिखें…';

  @override
  String get communitySend => 'भेजें';

  @override
  String get communityEditComment => 'टिप्पणी बदलें';

  @override
  String get communityPostGone => 'यह पोस्ट अब उपलब्ध नहीं है।';

  @override
  String get communityErrBodyEmpty => 'कृपया कुछ लिखें।';

  @override
  String communityErrBodyTooLong(int max) {
    return 'यह बहुत लंबा है (अधिकतम $max अक्षर)।';
  }

  @override
  String get communitySavedTitle => 'सहेजी गई पोस्ट';

  @override
  String get communitySavedEmpty => 'आपने अभी कोई पोस्ट सहेजी नहीं है।';

  @override
  String get communitySavePost => 'पोस्ट सहेजें';

  @override
  String get communityUnsavePost => 'सहेजी हुई सूची से हटाएँ';

  @override
  String get communityUpvote => 'पसंद करें';

  @override
  String get communityRemoveUpvote => 'पसंद हटाएँ';

  @override
  String get communityVoteFailed =>
      'आपका वोट अपडेट नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get communityRemoveFromSaved => 'सूची से हटाएँ';

  @override
  String get communitySavedButton => 'सहेजी हुई';

  @override
  String get communityErrInappropriate =>
      'कृपया विनम्र रहें। यह शब्दावली स्वीकार्य नहीं है।';

  @override
  String get communityErrContactPost => 'कृपया ईमेल पते या लिंक साझा न करें।';

  @override
  String get communityReport => 'रिपोर्ट करें';

  @override
  String get communityBlock => 'ब्लॉक करें';

  @override
  String get communityReportTitle => 'इसकी रिपोर्ट करें';

  @override
  String get communityReasonSpam => 'स्पैम';

  @override
  String get communityReasonAbuse => 'गाली-गलौज या बदसलूकी';

  @override
  String get communityReasonMedical => 'गलत चिकित्सा सलाह';

  @override
  String get communityReasonOther => 'कुछ और';

  @override
  String get communityReportSend => 'रिपोर्ट भेजें';

  @override
  String get communityReportThanks => 'धन्यवाद। हम इसे देखेंगे।';

  @override
  String get communityReportDenied =>
      'भेजा नहीं जा सका। शायद आप पहले ही रिपोर्ट कर चुके हैं।';

  @override
  String communityBlockTitle(String name) {
    return '$name को ब्लॉक करें?';
  }

  @override
  String get communityBlockBody =>
      'आपको उनकी पोस्ट और टिप्पणियाँ दिखना बंद हो जाएँगी। आप उन्हें ब्लॉक किए गए लोग में जाकर अनब्लॉक कर सकते हैं।';

  @override
  String get communityBlockedDone => 'ब्लॉक किया गया।';

  @override
  String get communityBlockFailed => 'ब्लॉक नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get communityBlockedTitle => 'ब्लॉक किए गए लोग';

  @override
  String get communityBlockedEmpty => 'आपने किसी को ब्लॉक नहीं किया है।';

  @override
  String get communityUnblock => 'अनब्लॉक करें';

  @override
  String get communityBlockedButton => 'ब्लॉक किए गए';

  @override
  String get communityWarnSelfHarmTitle => 'आप अकेले नहीं हैं';

  @override
  String get communityWarnSelfHarmBody =>
      'अगर आप खुद को नुकसान पहुँचाने के बारे में सोच रहे हैं, तो किसी भरोसेमंद व्यक्ति से बात करें या अभी स्थानीय हेल्पलाइन या आपातकालीन सेवा से संपर्क करें। चाहें तो आप फिर भी पोस्ट कर सकते हैं।';

  @override
  String get communityWarnMedicalTitle => 'अपने डॉक्टर से पूछें';

  @override
  String get communityWarnMedicalBody =>
      'किसी की सलाह पर दवाएँ बंद करना या बदलना खतरनाक हो सकता है। कृपया डॉक्टर या फ़ार्मासिस्ट से बात करने को कहें। फिर भी पोस्ट करें?';

  @override
  String get communityPostAnyway => 'फिर भी पोस्ट करें';

  @override
  String get communityGoBack => 'वापस जाएँ';

  @override
  String get communityModerationButton => 'मॉडरेशन';

  @override
  String get communityModerationTitle => 'रिपोर्ट';

  @override
  String get communityModerationEmpty => 'कोई रिपोर्ट नहीं। सब ठीक है।';

  @override
  String communityReportsCount(int n) {
    return '$n रिपोर्ट';
  }

  @override
  String get communityHidePost => 'पोस्ट छिपाएँ';

  @override
  String get communityUnhidePost => 'पोस्ट फिर दिखाएँ';

  @override
  String get communityDismissReports => 'रिपोर्ट खारिज करें';

  @override
  String get communityHiddenChip => 'छिपी हुई';

  @override
  String get communityAlreadyRemoved => 'पहले ही हटाया जा चुका है।';

  @override
  String get communityModerationFailed =>
      'यह नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get communityReportedPost => 'रिपोर्ट की गई पोस्ट';

  @override
  String get communityReportedComment => 'रिपोर्ट की गई टिप्पणी';

  @override
  String get appErrorNetwork =>
      'इंटरनेट कनेक्शन नहीं है। कृपया उसे जाँचें और फिर कोशिश करें।';

  @override
  String get appErrorPermission =>
      'आपके पास इसकी पहुँच नहीं है। अगर कुछ बदला है तो वापस जाकर फिर से साइन इन करें।';

  @override
  String get appErrorNotFound =>
      'यह नहीं मिला। हो सकता है इसे हटा दिया गया हो।';

  @override
  String get appErrorValidation =>
      'इसमें कुछ ठीक नहीं है। कृपया जाँचें और फिर कोशिश करें।';

  @override
  String get appErrorServer =>
      'हमारी तरफ़ से कुछ गड़बड़ हुई। कृपया थोड़ी देर बाद फिर कोशिश करें।';

  @override
  String get appErrorUnknown => 'कुछ गड़बड़ हो गई। कृपया फिर कोशिश करें।';

  @override
  String get appErrorSessionExpired =>
      'आपका सत्र समाप्त हो गया है। कृपया फिर से साइन इन करें।';

  @override
  String get appErrorRetry => 'फिर कोशिश करें';

  @override
  String get offlineBannerText =>
      'ऑफ़लाइन: इंटरनेट लौटने पर बदलाव सिंक हो जाएँगे।';

  @override
  String get offlineBackOnline => 'फिर से ऑनलाइन';

  @override
  String get savedQueuedNotice =>
      'इस फ़ोन में सेव हो गया। इंटरनेट लौटने पर सिंक हो जाएगा।';

  @override
  String get appErrorSignInAgain => 'फिर से साइन इन करें';

  @override
  String get queuedWriteRejected =>
      'ऑफ़लाइन रहते हुए किया गया बदलाव सेव नहीं हो सका।';

  @override
  String get accessLostNotice =>
      'अब आपके पास उस प्रोफ़ाइल का एक्सेस नहीं है। आपकी अपनी प्रोफ़ाइल दिखाई जा रही है।';

  @override
  String get alarmScreenTitle => 'आपकी दवा का समय हो गया है';

  @override
  String alarmHiddenItem(int number) {
    return 'दवा $number';
  }

  @override
  String get alarmActionFailed => 'सेव नहीं हो सका। कृपया फिर कोशिश करें।';

  @override
  String get alarmOpenApp => 'ऐप खोलें';

  @override
  String get alarmStyleSection => 'रिमाइंडर कैसे बजें';

  @override
  String get alarmStyleAlarm => 'अलार्म';

  @override
  String get alarmStyleAlarmDesc =>
      'अलार्म की तरह 2 मिनट तक बजता है और लॉक स्क्रीन पर खुल सकता है।';

  @override
  String get alarmStyleNotify => 'केवल सूचना';

  @override
  String get alarmStyleNotifyDesc => 'दूसरे ऐप की तरह एक आवाज़ और एक सूचना।';

  @override
  String get alarmStylePhoneOnly =>
      'यह विकल्प इसी फ़ोन पर लागू होता है और तुरंत सेव होता है।';

  @override
  String get alarmTestButton => 'टेस्ट भेजें';

  @override
  String get alarmTestSent =>
      'टेस्ट 10 सेकंड में आएगा। लॉक स्क्रीन पर देखने के लिए फ़ोन लॉक करें।';

  @override
  String get alarmTestNotAllowed =>
      'इस ऐप की सूचनाएँ बंद हैं, इसलिए कुछ नहीं बजेगा। फ़ोन सेटिंग में चालू करें।';

  @override
  String get alarmTestFailed => 'टेस्ट सेट नहीं हो सका। फिर कोशिश करें।';

  @override
  String get alarmTestName => 'टेस्ट रिमाइंडर';

  @override
  String get notifChannelDosePlain => 'खुराक सूचनाएँ';

  @override
  String get sharedAlarmsTitle => 'जिनकी आप देखभाल करते हैं उनके रिमाइंडर';

  @override
  String get sharedAlarmsBody =>
      'आपकी अपनी प्रोफ़ाइल हमेशा याद दिलाती हैं। साझा प्रोफ़ाइल चालू करें तो उसकी खुराक की याद इस फ़ोन पर भी आएगी।';

  @override
  String get reminderGenericTitle => 'दवा का रिमाइंडर';

  @override
  String get reminderGenericBody => 'अपनी दवा लेने का समय हो गया है';

  @override
  String get apptNotifBodyHidden => 'आपकी एक अपॉइंटमेंट आने वाली है';

  @override
  String get notifPrivacyTitle => 'लॉक स्क्रीन पर विवरण छिपाएँ';

  @override
  String get notifPrivacyBody =>
      'रिमाइंडर में दवा या डॉक्टर के नाम की जगह \"दवा का रिमाइंडर\" दिखेगा।';

  @override
  String get dailyLimitReached =>
      'आज की इस काम की सीमा पूरी हो गई है। कृपया कल फिर कोशिश करें।';

  @override
  String get streaksTitle => 'स्ट्रीक और आँकड़े';

  @override
  String get streaksShareTooltip => 'साझा करें';

  @override
  String streaksBannerKeepUp(String name) {
    return '🔥 ऐसे ही चलते रहिए, $name!';
  }

  @override
  String get streaksBannerKeepUpNoName => '🔥 ऐसे ही चलते रहिए!';

  @override
  String get streaksBannerKeepUpBody =>
      'आप दवाइयों की एक अच्छी दिनचर्या बना रहे हैं।';

  @override
  String streaksBannerStart(String name) {
    return 'हर खुराक मायने रखती है, $name';
  }

  @override
  String get streaksBannerStartNoName => 'हर खुराक मायने रखती है';

  @override
  String get streaksBannerStartBody =>
      'नई स्ट्रीक शुरू करने के लिए अगली खुराक समय पर लें।';

  @override
  String get streaksCurrent => 'मौजूदा स्ट्रीक';

  @override
  String streaksDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '$count दिन',
    );
    return '$_temp0';
  }

  @override
  String streaksGoal(int days) {
    return 'लक्ष्य: $days दिन';
  }

  @override
  String streaksMoreToGoal(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'लक्ष्य तक पहुँचने में $days दिन और! 🎉',
      one: 'लक्ष्य तक पहुँचने में बस 1 दिन और! 🎉',
    );
    return '$_temp0';
  }

  @override
  String get streaksGoalReached => 'लक्ष्य पूरा हुआ — स्ट्रीक जारी रखें! 🎉';

  @override
  String get streaksBest => 'सबसे लंबी स्ट्रीक';

  @override
  String get streaksBestFooter => 'आपका सर्वश्रेष्ठ 🏆';

  @override
  String get streaksNoStreakYet => 'अभी कोई स्ट्रीक नहीं';

  @override
  String get streaksThisMonth => 'इस महीने';

  @override
  String get streaksAdherenceRate => 'पालन दर';

  @override
  String get streaksTrendTitle => 'पालन का रुझान';

  @override
  String get streaksRange30 => '30 दिन';

  @override
  String get streaksRange90 => '90 दिन';

  @override
  String get streaksTrendNoData => 'रुझान का डेटा नहीं है';

  @override
  String streaksTarget(int percent) {
    return 'लक्ष्य $percent%';
  }

  @override
  String streaksTrendSemantics(int percent) {
    return 'पालन के रुझान का चार्ट, ताज़ा मान $percent%';
  }

  @override
  String get streaksAchievements => 'उपलब्धियाँ';

  @override
  String get streaksAchievementsEmpty => 'उपलब्धियाँ पाने के लिए जारी रखें';

  @override
  String streaksAchStreakTitle(int days) {
    return '$days दिन की स्ट्रीक';
  }

  @override
  String get streaksAchStreak3Sub => 'गति बन रही है — जारी रखें!';

  @override
  String get streaksAchStreak7Sub => 'पूरे एक हफ़्ते दवाइयाँ समय पर लीं!';

  @override
  String get streaksAchStreak14Sub => 'दो हफ़्ते लगातार — ऐसे ही चलते रहिए!';

  @override
  String get streaksAchStreak30Sub => 'पूरे महीने की निरंतरता — शानदार! 🔥';

  @override
  String get streaksAchPerfectWeekTitle => 'परफ़ेक्ट हफ़्ता';

  @override
  String get streaksAchPerfectWeekSub => '7 दिन, एक भी खुराक नहीं छूटी 🌟';

  @override
  String get streaksAchConsistencyTitle => 'निरंतरता का चैंपियन';

  @override
  String get streaksAchConsistencySub => '30 खुराकें ली गईं — आदत बन रही है!';

  @override
  String get streaksAchFirstStepsTitle => 'पहला कदम';

  @override
  String get streaksAchFirstStepsSub => 'आपने दवाइयों का सफ़र शुरू किया 💊';

  @override
  String get streaksNoProfile => 'कोई प्रोफ़ाइल चुनी नहीं गई है।';

  @override
  String streaksShareText(String current, String best, int percent) {
    return '🔥 MedRemind पर मेरी स्ट्रीक: लगातार $current। सबसे अच्छी: $best। इस महीने: $percent% खुराकें ली गईं।';
  }

  @override
  String get streaksShareFailed =>
      'साझा करना नहीं खुल सका। कृपया फिर कोशिश करें।';

  @override
  String get vitalsChartTitleBp => 'रक्तचाप का रुझान';

  @override
  String get vitalsChartTitleGlucose => 'ब्लड ग्लूकोज़ का रुझान';

  @override
  String get vitalsChartTitleWeight => 'वज़न का रुझान';

  @override
  String get vitalsChartTitleHr => 'हृदय गति का रुझान';

  @override
  String get vitalsChartSeriesBp => 'सिस्टोलिक / डायस्टोलिक';

  @override
  String get vitalsChartSeriesGlucose => 'ब्लड ग्लूकोज़';

  @override
  String get vitalsChartSeriesWeight => 'वज़न';

  @override
  String get vitalsChartSeriesHr => 'हृदय गति';

  @override
  String get vitalsChartSystolic => 'सिस्टोलिक';

  @override
  String get vitalsChartDiastolic => 'डायस्टोलिक';

  @override
  String get vitalsChartRefBp => 'लक्ष्य <120/80';

  @override
  String get vitalsChartRefGlucose => 'संदर्भ 70–140';

  @override
  String get vitalsChartRefHr => 'आराम में 60–100';

  @override
  String vitalsChartRange(int days) {
    return '$days दिन';
  }

  @override
  String vitalsChartAvg(String value) {
    return 'औसत $value';
  }

  @override
  String get vitalsChartNoReadings => 'इस अवधि में कोई रीडिंग नहीं है।';

  @override
  String get vitalsChartTapHint => 'हर रीडिंग देखने के लिए किसी बिंदु को छुएँ';

  @override
  String get vitalsChartLatest => 'ताज़ा रीडिंग';

  @override
  String get vitalsChartNoLatest => 'कोई ताज़ा रीडिंग नहीं है।';

  @override
  String vitalsChartPulse(String value) {
    return 'नाड़ी $value bpm';
  }

  @override
  String vitalsChartToday(String time) {
    return 'आज, $time';
  }

  @override
  String get vitalsChartStatusNormal => 'सामान्य';

  @override
  String get vitalsChartStatusElevated => 'थोड़ा बढ़ा हुआ';

  @override
  String get vitalsChartStatusReview => 'जाँच करें';

  @override
  String get vitalsChartStatusRecorded => 'दर्ज';

  @override
  String get vitalsChartTrendNotEnough =>
      'रुझान देखने के लिए और रीडिंग जोड़ें।';

  @override
  String get vitalsChartTrendNotEnoughDetail =>
      'रीडिंग दर्ज करते रहें ताकि बदलाव दिखे।';

  @override
  String vitalsChartTrendStable(int days) {
    return 'पिछले $days दिनों में स्थिर';
  }

  @override
  String vitalsChartTrendUp(String metric, int days) {
    return 'पिछले $days दिनों में $metric में बढ़ोतरी हुई';
  }

  @override
  String vitalsChartTrendDown(String metric, int days) {
    return 'पिछले $days दिनों में $metric में गिरावट आई';
  }

  @override
  String get vitalsChartMetricBp => 'रक्तचाप';

  @override
  String get vitalsChartMetricGlucose => 'ब्लड ग्लूकोज़';

  @override
  String get vitalsChartMetricWeight => 'वज़न';

  @override
  String get vitalsChartMetricHr => 'हृदय गति';

  @override
  String get vitalsChartDetailInRange =>
      'आपकी ताज़ा रीडिंग चार्ट में दिखाई गई संदर्भ सीमा के भीतर है।';

  @override
  String get vitalsChartDetailOutRange =>
      'आपकी ताज़ा रीडिंग चार्ट में दिखाई गई संदर्भ सीमा से बाहर है। चिंता हो तो अपने डॉक्टर से बात करें।';

  @override
  String get vitalsChartDetailNoRange =>
      'लंबे समय के बदलाव देखने के लिए नियमित रूप से रीडिंग दर्ज करते रहें।';

  @override
  String get vitalsChartLogNew => 'नई रीडिंग दर्ज करें';

  @override
  String get vitalsChartBack => 'वाइटल्स पर वापस';

  @override
  String get vitalsChartSaved => 'रीडिंग सहेजी गई ✓';

  @override
  String vitalsChartSemantics(String title, String value, String unit) {
    return '$title, ताज़ा $value $unit';
  }

  @override
  String get vitalsListTitle => 'वाइटल्स की सूची';

  @override
  String get vitalsListProfile => 'प्रोफ़ाइल';

  @override
  String vitalsListTracked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count माप ट्रैक किए जा रहे हैं',
      one: '1 माप ट्रैक किया जा रहा है',
    );
    return '$_temp0';
  }

  @override
  String get vitalsListNoneLogged => 'अभी कोई वाइटल दर्ज नहीं हुआ';

  @override
  String vitalsListLastUpdated(String when) {
    return 'आख़िरी अपडेट: $when';
  }

  @override
  String vitalsWhenToday(String time) {
    return 'आज, $time';
  }

  @override
  String vitalsWhenYesterday(String time) {
    return 'कल, $time';
  }

  @override
  String vitalsCardYesterday(String time) {
    return 'कल, $time';
  }

  @override
  String get vitalsListHint => 'इतिहास देखने के लिए किसी कार्ड को छुएँ';

  @override
  String get vitalsDetailBp => 'लक्ष्य: <120/80';

  @override
  String get vitalsDetailGlucose => 'संदर्भ: 70–140 mg/dL';

  @override
  String get vitalsDetailHr => 'आराम में: 60–100 bpm';

  @override
  String get vitalsDetailFirst => 'पहली रीडिंग';

  @override
  String get vitalsDetailNoChange => 'पिछली रीडिंग से कोई बदलाव नहीं';

  @override
  String vitalsDetailChange(String change) {
    return 'पिछली रीडिंग से $change kg';
  }

  @override
  String get vitalsNameBp => 'रक्तचाप';

  @override
  String get vitalsNameGlucose => 'ब्लड ग्लूकोज़';

  @override
  String get vitalsNameWeight => 'वज़न';

  @override
  String get vitalsNameHr => 'हृदय गति';

  @override
  String get vitalsAddTitle => 'वाइटल दर्ज करें';

  @override
  String get vitalsAddType => 'वाइटल का प्रकार';

  @override
  String get vitalsAddValuesBp => 'रक्तचाप के मान';

  @override
  String vitalsAddValue(String name) {
    return '$name का मान';
  }

  @override
  String vitalsAddTarget(String target) {
    return 'लक्ष्य: $target';
  }

  @override
  String get vitalsAddSystolic => 'सिस्टोलिक (ऊपर)';

  @override
  String get vitalsAddDiastolic => 'डायस्टोलिक (नीचे)';

  @override
  String get vitalsAddPulse => 'उसी समय की नाड़ी';

  @override
  String get vitalsAddWhen => 'कब';

  @override
  String get vitalsAddTime => 'माप का समय';

  @override
  String get vitalsAddChange => 'बदलें';

  @override
  String get vitalsAddTimeNote => 'आपके फ़ोन के मौजूदा समय से शुरू होता है';

  @override
  String get vitalsAddTip =>
      'हर दिन लगभग एक ही समय पर माप लें ताकि रीडिंग की तुलना आसान हो।';

  @override
  String get vitalsAddTipBp =>
      'रक्तचाप के लिए, माप से पहले लगभग 5 मिनट बैठकर आराम करें।';

  @override
  String get vitalsAddSave => 'रीडिंग सहेजें';

  @override
  String get schedTitle => 'समय-सारणी';

  @override
  String get schedSave => 'सहेजें';

  @override
  String get schedTypeTitle => 'समय-सारणी का प्रकार';

  @override
  String get schedTypeDaily => 'रोज़ाना';

  @override
  String get schedTypeWeekdays => 'कुछ ख़ास दिन';

  @override
  String get schedTypeCyclical => 'चक्रीय (लेना/छोड़ना)';

  @override
  String get schedTypePrn => 'ज़रूरत पड़ने पर (PRN)';

  @override
  String get schedTypeTaper => 'धीरे-धीरे घटाना';

  @override
  String get schedDescDaily => 'रोज़ तय समय पर';

  @override
  String get schedDescWeekdays => 'हफ़्ते के कुछ ख़ास दिन';

  @override
  String get schedDescCyclical => 'कुछ दिन लेना, कुछ दिन छोड़ना';

  @override
  String get schedDescPrn => 'सिर्फ़ ज़रूरत पड़ने पर लें';

  @override
  String get schedDescTaper => 'खुराक धीरे-धीरे घटाएँ';

  @override
  String get schedTimes => 'समय';

  @override
  String get schedAddTime => 'समय जोड़ें';

  @override
  String get schedNoTimes =>
      'कोई समय नहीं जोड़ा गया। खुराक का समय जोड़ने के लिए \"समय जोड़ें\" दबाएँ।';

  @override
  String get schedPickTimeHelp => 'खुराक का समय चुनें';

  @override
  String get schedDaysOfWeek => 'हफ़्ते के दिन';

  @override
  String get schedCycleTitle => 'चक्र की सेटिंग';

  @override
  String get schedDaysOn => 'लेने के दिन';

  @override
  String get schedDaysOff => 'छोड़ने के दिन';

  @override
  String get schedCycleStart => 'चक्र की शुरुआत की तारीख़';

  @override
  String schedExample(String value) {
    return 'जैसे: $value';
  }

  @override
  String get schedPrnBody =>
      'यह दवा सिर्फ़ ज़रूरत पड़ने पर ली जाती है, इसलिए समय की ज़रूरत नहीं। निर्देश दवा के विवरण में जोड़ें।';

  @override
  String get schedTaperTitle => 'घटाने के चरण';

  @override
  String get schedAddStep => 'चरण जोड़ें';

  @override
  String get schedNoSteps =>
      'कोई चरण नहीं। खुराक धीरे-धीरे घटाने के लिए चरण जोड़ें।';

  @override
  String schedStepN(int n) {
    return 'चरण $n';
  }

  @override
  String get schedStepDays => 'दिन';

  @override
  String get schedStepDose => 'खुराक की मात्रा';

  @override
  String get schedAddStepTime => '+ समय';

  @override
  String schedDeleteStep(int n) {
    return 'चरण $n हटाएँ';
  }

  @override
  String get schedMealTitle => 'भोजन से संबंध';

  @override
  String get schedMealBefore => 'खाने से पहले';

  @override
  String get schedMealAfter => 'खाने के बाद';

  @override
  String get schedMealWith => 'खाने के साथ';

  @override
  String get schedMealNone => 'कोई ख़ास संबंध नहीं';

  @override
  String get schedDuration => 'अवधि';

  @override
  String get schedStartDate => 'शुरू की तारीख़';

  @override
  String get schedEndDate => 'समाप्ति की तारीख़ (वैकल्पिक)';

  @override
  String get schedSelectDate => 'तारीख़ चुनें';

  @override
  String get schedClearDate => 'तारीख़ हटाएँ';

  @override
  String get schedErrNeedTime => 'कम से कम एक खुराक का समय जोड़ें।';

  @override
  String get schedErrNeedDay => 'हफ़्ते का कम से कम एक दिन चुनें।';

  @override
  String get schedErrNeedCycle =>
      'लेने के दिन, छोड़ने के दिन और चक्र की शुरुआत की तारीख़ भरें।';

  @override
  String get schedErrCycleNotPositive =>
      'लेने और छोड़ने के दिन शून्य से ज़्यादा होने चाहिए।';

  @override
  String get schedErrNeedStep => 'कम से कम एक चरण जोड़ें।';

  @override
  String get schedErrStepDays => 'हर चरण में शून्य से ज़्यादा दिन होने चाहिए।';

  @override
  String get schedErrStepDose =>
      'हर चरण में खुराक शून्य से ज़्यादा होनी चाहिए।';

  @override
  String get schedErrStepTime => 'हर चरण में कम से कम एक समय होना चाहिए।';

  @override
  String get schedErrEndBeforeStart =>
      'समाप्ति की तारीख़ शुरू की तारीख़ से पहले नहीं हो सकती।';

  @override
  String get schedErrInvalid => 'यह समय-सारणी मान्य नहीं है।';

  @override
  String get medFormEditTitle => 'दवा बदलें';

  @override
  String get medFormSave => 'सहेजें';

  @override
  String get medFormDrug => 'दवा';

  @override
  String get medFormDrugName => 'दवा का नाम *';

  @override
  String get medFormStrength => 'ताकत';

  @override
  String get medFormForm => 'रूप';

  @override
  String get medFormDose => 'खुराक';

  @override
  String get medFormAmount => 'मात्रा';

  @override
  String get medFormUnit => 'इकाई';

  @override
  String get medFormInstructions => 'निर्देश';

  @override
  String get medFormDirections => 'लेने का तरीका';

  @override
  String get medFormDirectionsHint => 'जैसे: खाने के साथ, दिन में दो बार';

  @override
  String get medFormExampleForm => 'टैबलेट';

  @override
  String get medFormExampleUnit => 'टैबलेट';

  @override
  String get medFormSetSchedule => 'समय-सारणी तय करने के लिए छुएँ';

  @override
  String get medFormSearchTooltip => 'दवा सूची में खोजें';

  @override
  String get medFormSourceSearch => 'दवा सूची से';

  @override
  String get medFormSourceScan => 'लेबल स्कैन से';

  @override
  String get medFormNameRequired => 'दवा का नाम भरें।';

  @override
  String get medFormScheduleRequired => 'सहेजने से पहले समय-सारणी तय करें।';

  @override
  String get medFormAmountInvalid =>
      'खुराक की मात्रा संख्या में भरें, जैसे 1 या 0.5।';

  @override
  String get medFormSaved => 'दवा सहेजी गई।';

  @override
  String get medFormUpdated => 'दवा अपडेट की गई।';

  @override
  String get medFormNotFound => 'यह दवा नहीं मिली।';

  @override
  String get medFormEditNote =>
      'दवा बदलने के लिए इसे बंद करें और नई दवा जोड़ें।';

  @override
  String schedSumCycle(int on, int off) {
    return '$on दिन लेना, $off दिन छोड़ना';
  }

  @override
  String schedSumTaper(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चरण',
      one: '1 चरण',
    );
    return '$_temp0';
  }

  @override
  String get medSearchTitle => 'दवा खोजें';

  @override
  String get medSearchStart => 'नतीजे देखने के लिए दवा का नाम लिखना शुरू करें';

  @override
  String get medSearchTryOther => 'कोई दूसरा नाम या वर्तनी आज़माएँ';

  @override
  String get warnTitleInteraction => 'इंटरैक्शन चेतावनी';

  @override
  String get warnTitleDuplicate => 'पहले से जुड़ी है';

  @override
  String get warnCardInteraction => 'संभावित दवा इंटरैक्शन';

  @override
  String get warnCardDuplicate => 'यह दवा पहले से आपकी सूची में है';

  @override
  String get warnSeverityModerate => 'मध्यम इंटरैक्शन';

  @override
  String get warnSeveritySevere => 'गंभीर इंटरैक्शन';

  @override
  String warnExplainInteraction(String drug, String others) {
    return '$drug का $others के साथ इंटरैक्शन हो सकता है। इन्हें साथ लेने से अनपेक्षित दुष्प्रभाव हो सकते हैं।';
  }

  @override
  String warnExplainDuplicate(String drug) {
    return '$drug पहले से इस प्रोफ़ाइल में है। दोबारा जोड़ने से यह दो बार ली जा सकती है।';
  }

  @override
  String get warnDisclaimer =>
      'यह चिकित्सकीय सलाह नहीं है, और यह जाँच केवल कुछ ज्ञात इंटरैक्शन को ही देखती है: चेतावनी न दिखने का मतलब यह नहीं कि जोखिम नहीं है। दवाएँ लेने का तरीका बदलने से पहले अपने डॉक्टर या फ़ार्मासिस्ट से पूछें।';

  @override
  String get warnProceed => 'मैं समझता हूँ, फिर भी आगे बढ़ें';

  @override
  String get warnProceedDuplicate => 'फिर भी जोड़ें';

  @override
  String get warnGoBack => 'वापस जाएँ';

  @override
  String get medDetActive => 'सक्रिय';

  @override
  String get medDetArchived => 'संग्रहीत';

  @override
  String get medDetEdit => 'संपादित करें';

  @override
  String get medDetSecMedicine => 'दवा';

  @override
  String get medDetSecSchedule => 'समय-सारणी';

  @override
  String get medDetSecSafety => 'सुरक्षा';

  @override
  String get medDetName => 'नाम';

  @override
  String get medDetStrength => 'मात्रा-शक्ति';

  @override
  String get medDetForm => 'रूप';

  @override
  String get medDetDose => 'खुराक';

  @override
  String get medDetInstructions => 'निर्देश';

  @override
  String get medDetSource => 'जोड़ने का तरीका';

  @override
  String get medDetType => 'प्रकार';

  @override
  String get medDetSummary => 'सारांश';

  @override
  String get medDetMeal => 'भोजन';

  @override
  String get medDetStarts => 'शुरू';

  @override
  String get medDetEnds => 'समाप्त';

  @override
  String get medDetNextDose => 'अगली खुराक';

  @override
  String medDetNextToday(String time) {
    return 'आज $time';
  }

  @override
  String get medDetNextPrn => 'केवल ज़रूरत पड़ने पर लें';

  @override
  String get medDetNextNone => 'अगले 5 हफ़्तों में कोई खुराक नहीं';

  @override
  String get medDetSafetyAllergyTitle => 'दर्ज एलर्जी';

  @override
  String medDetSafetyAllergyBody(String name, String allergens) {
    return '$name दर्ज एलर्जी से मेल खाती है: $allergens।';
  }

  @override
  String get medDetSafetyInteractionTitle => 'संभावित इंटरैक्शन';

  @override
  String medDetSafetyInteractionBody(String name, String others) {
    return '$name का इनके साथ इंटरैक्शन हो सकता है: $others।';
  }

  @override
  String get medDetSafetyLowTitle => 'स्टॉक कम है';

  @override
  String get medDetSafetyLowBody =>
      'आपूर्ति कम हो रही है। रीफ़िल की योजना बनाएँ।';

  @override
  String get medDetSafetyNone => 'कोई एलर्जी, इंटरैक्शन या कम स्टॉक नहीं मिला।';

  @override
  String get medDetSafetyFailedTitle => 'सुरक्षा जाँच उपलब्ध नहीं';

  @override
  String get medDetSafetyFailedBody =>
      'एलर्जी और अन्य दवाएँ पढ़ी नहीं जा सकीं। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get medDetNotFoundTitle => 'दवा नहीं मिली';

  @override
  String get medDetNotFoundBody =>
      'हो सकता है यह दवा हटा दी गई हो, या आपके पास इसकी पहुँच न हो।';

  @override
  String get inventoryDecrease => 'संख्या घटाएँ';

  @override
  String get inventoryIncrease => 'संख्या बढ़ाएँ';

  @override
  String get inventoryCountField => 'मौजूदा संख्या';

  @override
  String get inventoryReasonLabel => 'आप इसे क्यों बदल रहे हैं?';

  @override
  String get inventoryReasonRefill => 'रीफ़िल किया';

  @override
  String get inventoryReasonCorrection => 'संख्या सुधारी';

  @override
  String get inventoryReasonLost => 'खो गई या खराब हुई';

  @override
  String inventoryEnoughFor(String days) {
    return '$days के लिए पर्याप्त';
  }

  @override
  String get inventoryNoEstimate =>
      'बचे दिन नहीं निकाले जा सकते: रोज़ का उपयोग पता नहीं है।';

  @override
  String get refillTitle => 'रीफ़िल अलर्ट का विवरण';

  @override
  String refillUnitsRemaining(String unit) {
    return '$unit बचे हैं';
  }

  @override
  String get refillRunsOut => 'अनुमानित रूप से खत्म होगी';

  @override
  String get refillRunOutUnknown =>
      'नहीं निकाला जा सकता: रोज़ का उपयोग पता नहीं';

  @override
  String get refillStatusLow => 'आपूर्ति कम हो रही है';

  @override
  String get refillStatusOk => 'आपूर्ति उपलब्ध है';

  @override
  String get refillYourPharmacy => 'आपकी फ़ार्मेसी';

  @override
  String get refillMarkRefilled => 'रीफ़िल किया हुआ चिह्नित करें';

  @override
  String get refillCallPharmacy => 'फ़ार्मेसी को कॉल करें';

  @override
  String get pharmacyTitle => 'फ़ार्मेसी का विवरण';

  @override
  String get pharmacyOpenNowBadge => 'अभी खुली है';

  @override
  String get pharmacyClosedBadge => 'बंद है';

  @override
  String pharmacyOpenUntil(String time) {
    return '$time तक खुली';
  }

  @override
  String get pharmacyOpenNowText => 'अभी खुली है';

  @override
  String get pharmacyClosedText => 'बंद';

  @override
  String get pharmacyContact => 'संपर्क';

  @override
  String get pharmacyPrimary => 'मुख्य फ़ार्मेसी';

  @override
  String get pharmacyCall => 'कॉल करें';

  @override
  String get pharmacyDirections => 'रास्ता';

  @override
  String get pharmacyLinkedTitle => 'जुड़ी हुई दवाएँ';

  @override
  String pharmacyLinkedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दवाएँ',
      one: '1 दवा',
    );
    return '$_temp0';
  }

  @override
  String get pharmacyNoneLinked => 'कोई दवा जुड़ी नहीं है';

  @override
  String pharmacyLowIn(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनों',
      one: '1 दिन',
    );
    return '$name को $_temp0 में रीफ़िल चाहिए।';
  }

  @override
  String pharmacyLowNow(String name) {
    return '$name कम हो रही है।';
  }

  @override
  String get pharmacyHoursTitle => 'खुलने का समय';

  @override
  String get pharmacyEditDetails => 'फ़ार्मेसी का विवरण बदलें';

  @override
  String get pharmacyAddAnother => 'एक और फ़ार्मेसी जोड़ें';

  @override
  String get pharmacyFormEditTitle => 'फ़ार्मेसी बदलें';

  @override
  String get pharmacyFormSectionDetails => 'फ़ार्मेसी का विवरण';

  @override
  String get pharmacyFormName => 'फ़ार्मेसी का नाम';

  @override
  String get pharmacyFormNameHint => 'जैसे: ग्रीन क्रॉस फ़ार्मेसी';

  @override
  String get pharmacyFormPhone => 'फ़ोन नंबर';

  @override
  String get pharmacyFormPhoneHint => 'जैसे: +91 98765 43210';

  @override
  String get pharmacyFormAddress => 'पता (वैकल्पिक)';

  @override
  String get pharmacyFormAddressHint => 'सड़क, शहर';

  @override
  String get pharmacyFormErrNameEmpty => 'फ़ार्मेसी का नाम लिखें';

  @override
  String get pharmacyFormErrNameShort => 'नाम बहुत छोटा है';

  @override
  String get pharmacyFormErrPhoneEmpty => 'फ़ोन नंबर लिखें';

  @override
  String get pharmacyFormErrPhoneShort =>
      'सही फ़ोन नंबर लिखें (कम से कम 7 अंक)';

  @override
  String get pharmacyFormPrimary => 'मुख्य फ़ार्मेसी';

  @override
  String get pharmacyFormPrimaryHelp =>
      'सबसे पहले दिखती है और उन दवाओं के लिए इस्तेमाल होती है जो किसी और फ़ार्मेसी से नहीं जुड़ीं।';

  @override
  String get pharmacyFormPrimaryLocked =>
      'यह मुख्य फ़ार्मेसी है। इसे बदलने के लिए किसी और फ़ार्मेसी को मुख्य बनाएँ।';

  @override
  String get pharmacyFormLinkTitle => 'इस फ़ार्मेसी से मिलने वाली दवाएँ';

  @override
  String get pharmacyFormLinkHelp =>
      'वे दवाएँ चुनें जो आप इस फ़ार्मेसी से लेते हैं।';

  @override
  String pharmacyFormSelectedCount(int count) {
    return '$count चुनी गईं';
  }

  @override
  String get pharmacyFormNoMedicines => 'जोड़ने के लिए अभी कोई सक्रिय दवा नहीं';

  @override
  String get pharmacyFormSharedNote =>
      'जो लोग यह प्रोफ़ाइल देख सकते हैं वे ये विवरण भी देख सकते हैं।';

  @override
  String get pharmacyFormSave => 'फ़ार्मेसी सहेजें';

  @override
  String get pharmacyFormSaving => 'सहेजा जा रहा है…';

  @override
  String get warnTitleAllergy => 'एलर्जी चेतावनी';

  @override
  String get warnCardAllergy => 'यह दवा दर्ज एलर्जी से मेल खाती है';

  @override
  String warnExplainAllergy(String drug, String allergens) {
    return '$drug दर्ज एलर्जी से मेल खाती है: $allergens। इसे लेने से एलर्जी की प्रतिक्रिया हो सकती है।';
  }

  @override
  String get warnDisclaimerAllergy =>
      'यह जाँच केवल नाम मिलाती है। यह संबंधित दवाएँ नहीं जानती, इसलिए चेतावनी न दिखने का मतलब यह नहीं कि जोखिम नहीं है। अपने डॉक्टर या फ़ार्मासिस्ट से पूछें।';

  @override
  String addAllergyDuplicate(String name) {
    return '$name पहले से आपकी एलर्जी सूची में है।';
  }

  @override
  String get sideEffectsMedicineUnknown => 'जुड़ी हुई दवा नहीं मिली';

  @override
  String get sideEffectsDelete => 'प्रविष्टि हटाएँ';

  @override
  String sideEffectsDeleteTitle(String symptom) {
    return '$symptom हटाएँ?';
  }

  @override
  String get sideEffectsDeleteBody =>
      'यह इस प्रोफ़ाइल के दुष्प्रभावों से हट जाती है और बाद में बनी रिपोर्ट में नहीं होगी।';

  @override
  String get sideEffectsDeleteConfirm => 'हटाएँ';

  @override
  String get sideEffectsDeleted => 'प्रविष्टि हटा दी गई';

  @override
  String get sideEffectsEditNote => 'नोट बदलें';

  @override
  String get sideEffectsNoteHint => 'नोट जोड़ें (वैकल्पिक)';

  @override
  String get sideEffectsSaveNote => 'नोट सहेजें';

  @override
  String get sideEffectsNoteSaved => 'नोट सहेजा गया';

  @override
  String get addSymptomMedsLoadFailed =>
      'आपकी दवाएँ लोड नहीं हो सकीं। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String doctorsCall(String name) {
    return '$name को कॉल करें';
  }

  @override
  String get doctorsAppointmentsUnknown =>
      'अपनी अपॉइंटमेंट देखने के लिए सूची खोलें';

  @override
  String get apptRemindersOff =>
      'अपॉइंटमेंट सहेजी गई, लेकिन इस फ़ोन पर नोटिफ़िकेशन बंद हैं, इसलिए इसके रिमाइंडर नहीं बजेंगे। उन्हें फ़ोन की सेटिंग में चालू करें।';

  @override
  String get apptRemindersFailed =>
      'अपॉइंटमेंट सहेजी गई, लेकिन इसके रिमाइंडर इस फ़ोन पर सेट नहीं हो सके।';

  @override
  String get apptRemindersPassed =>
      'अपॉइंटमेंट सहेजी गई। आपके चुने रिमाइंडर के समय बीत चुके हैं, इसलिए कोई रिमाइंडर सेट नहीं हुआ।';

  @override
  String get notesDeleteFailed =>
      'हटाया नहीं जा सका। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get profilesTitle => 'प्रोफ़ाइल';

  @override
  String profilesManagedTitle(int count) {
    return 'प्रबंधित प्रोफ़ाइल ($count)';
  }

  @override
  String get profilesHint =>
      'किसी प्रोफ़ाइल पर टैप करके उसे चुनें और उसकी दवाएँ संभालें।';

  @override
  String get profilesEmptyTitle => 'अभी कोई प्रोफ़ाइल नहीं';

  @override
  String get profilesEmptyMessage => 'आपकी प्रोफ़ाइल यहाँ दिखेंगी।';

  @override
  String get profilesActive => 'सक्रिय';

  @override
  String profilesMedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सक्रिय दवाएँ',
      one: '1 सक्रिय दवा',
    );
    return '$_temp0';
  }

  @override
  String profilesPermissionsFor(String name) {
    return '$name की अनुमतियाँ';
  }

  @override
  String get profilesAddInvite => 'परिवार के सदस्य को जोड़ें / आमंत्रित करें';

  @override
  String get profilesAccessNote =>
      'हर व्यक्ति क्या देख या बदल सकता है, यह आपकी दी गई अनुमतियों पर निर्भर करता है। जाँचने के लिए किसी प्रोफ़ाइल पर अनुमतियाँ खोलें।';

  @override
  String get relSelf => 'स्वयं';

  @override
  String get relMember => 'परिवार का सदस्य';

  @override
  String get relMother => 'माँ';

  @override
  String get relFather => 'पिता';

  @override
  String get relSon => 'बेटा';

  @override
  String get relDaughter => 'बेटी';

  @override
  String get relOther => 'अन्य';

  @override
  String obStepOf(int step, int total) {
    return 'चरण $step / $total';
  }

  @override
  String get obSkip => 'छोड़ें';

  @override
  String get hpTitle => 'आपकी स्वास्थ्य प्रोफ़ाइल';

  @override
  String get hpSubtitle =>
      'वैकल्पिक। यहाँ जोड़ी गई एलर्जी दवा जोड़ते समय जाँची जाती हैं।';

  @override
  String get hpCommonConditions => 'आम स्थितियाँ';

  @override
  String get hpKnownAllergies => 'ज्ञात एलर्जी';

  @override
  String get hpAddOther => 'अन्य स्थिति जोड़ें';

  @override
  String get hpAddConditionTitle => 'स्थिति जोड़ें';

  @override
  String get hpConditionName => 'स्थिति का नाम';

  @override
  String get hpConditionHint => 'जैसे, गठिया';

  @override
  String get hpConditionEmpty => 'कृपया स्थिति का नाम लिखें।';

  @override
  String get hpAllergyHint => 'एलर्जी लिखें (जैसे, पेनिसिलिन)';

  @override
  String get hpAddAllergy => 'एलर्जी जोड़ें';

  @override
  String hpRemoveAllergy(String name) {
    return '$name हटाएँ';
  }

  @override
  String hpAllergyDuplicate(String name) {
    return '$name पहले से आपकी सूची में है।';
  }

  @override
  String get hpAllergyEmpty => 'पहले एलर्जी का नाम लिखें।';

  @override
  String get hpAllergyNote =>
      'आप प्रकार, गंभीरता और प्रतिक्रिया बाद में एलर्जी स्क्रीन पर तय कर सकते हैं।';

  @override
  String get hpContinue => 'जारी रखें';

  @override
  String get hpSaving => 'सहेजा जा रहा है...';

  @override
  String get hpRetry => 'फिर कोशिश करें';

  @override
  String get hpLoadFailed =>
      'आपकी स्वास्थ्य जानकारी लोड नहीं हो सकी। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get hpSaveFailed =>
      'आपकी स्वास्थ्य प्रोफ़ाइल सहेजी नहीं जा सकी। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get hpNoProfile => 'आपके खाते के लिए कोई प्रोफ़ाइल नहीं मिली।';

  @override
  String get hpCondDiabetes => 'मधुमेह';

  @override
  String get hpCondHypertension => 'उच्च रक्तचाप';

  @override
  String get hpCondHeartDisease => 'हृदय रोग';

  @override
  String get hpCondThyroid => 'थायरॉइड';

  @override
  String get hpCondAsthma => 'दमा';

  @override
  String get hpCondDepression => 'अवसाद';

  @override
  String get nsTitle => 'समय पर रहें';

  @override
  String get nsSubtitle =>
      'सूचनाओं की अनुमति दें ताकि MedRemind आपको खुराक और अपॉइंटमेंट याद दिला सके।';

  @override
  String get nsBenefitDose => 'तय समय पर खुराक के रिमाइंडर';

  @override
  String get nsBenefitAppointment => 'डॉक्टर की अपॉइंटमेंट से पहले रिमाइंडर';

  @override
  String get nsBenefitRepeat => 'जवाब न देने पर दोबारा रिमाइंडर';

  @override
  String get nsHint =>
      'अभी नहीं? आप नोटिफ़िकेशन की अनुमति बाद में फ़ोन की सेटिंग में दे सकते हैं।';

  @override
  String get nsAllow => 'नोटिफ़िकेशन की अनुमति दें';

  @override
  String get nsNotNow => 'अभी नहीं';

  @override
  String get nsDenied =>
      'नोटिफ़िकेशन बंद हैं, इसलिए आपके रिमाइंडर नहीं बजेंगे। आप उन्हें बाद में फ़ोन की सेटिंग में चालू कर सकते हैं।';

  @override
  String get nsFailed =>
      'नोटिफ़िकेशन की अनुमति नहीं माँगी जा सकी। आप उसे बाद में फ़ोन की सेटिंग में दे सकते हैं।';

  @override
  String get invTitle => 'सदस्य को आमंत्रित करें';

  @override
  String get invTypeSection => 'आप किसे जोड़ रहे हैं?';

  @override
  String get invTypeAdult => 'किसी वयस्क को आमंत्रित करें';

  @override
  String get invTypeAdultSub =>
      'वे अपने खाते से इस प्रोफ़ाइल को अपने फ़ोन पर देखते हैं';

  @override
  String get invTypeDependent => 'आश्रित की प्रोफ़ाइल बनाएँ';

  @override
  String get invTypeDependentSub =>
      'किसी ऐसे व्यक्ति के लिए जिसकी आप देखभाल करते हैं, जैसे बच्चा। सब कुछ आप संभालते हैं';

  @override
  String invSharing(String name) {
    return 'साझा किया जा रहा: $name';
  }

  @override
  String invOnlyOwner(String name) {
    return 'केवल $name का मालिक ही लोगों को आमंत्रित कर सकता है।';
  }

  @override
  String get invNoProfile => 'पहले कोई प्रोफ़ाइल चुनें।';

  @override
  String get invAccessSection => 'वे क्या कर सकते हैं?';

  @override
  String get invViewer => 'दर्शक';

  @override
  String get invViewerSub =>
      'इस प्रोफ़ाइल की दवाएँ और खुराकें देख सकते हैं। कुछ बदल नहीं सकते';

  @override
  String get invCaregiver => 'देखभालकर्ता';

  @override
  String get invCaregiverSub =>
      'नीचे दी गई अनुमतियों के अनुसार इस प्रोफ़ाइल की देखभाल में मदद कर सकते हैं';

  @override
  String get invPermEdit => 'दवाएँ जोड़ें और बदलें';

  @override
  String get invPermLog => 'ली गई या छोड़ी गई खुराकें दर्ज करें';

  @override
  String get invPermHealth => 'स्वास्थ्य डेटा देखें (वाइटल्स, लक्षण, डॉक्टर)';

  @override
  String get invRelationship => 'रिश्ता (वैकल्पिक)';

  @override
  String get invCreate => 'आमंत्रण कोड बनाएँ';

  @override
  String get invCreating => 'बनाया जा रहा है...';

  @override
  String get invCodeTitle => 'आमंत्रण कोड';

  @override
  String invCodeNote(int days) {
    return '$days दिनों के लिए और एक व्यक्ति के लिए मान्य। जिसके पास यह कोड है वह इस्तेमाल होने तक जुड़ सकता है, इसलिए इसे केवल उसी व्यक्ति को दें जिसे आप चाहते हैं।';
  }

  @override
  String get invCopy => 'कोड कॉपी करें';

  @override
  String get invShare => 'साझा करें';

  @override
  String get invCopied => 'कोड कॉपी हो गया';

  @override
  String invShareText(String profile, String code) {
    return 'MedRemind पर $profile से जुड़ें। MedRemind खोलें, प्रोफ़ाइल में जाएँ, \"कोड से जुड़ें\" चुनें और यह दर्ज करें: $code';
  }

  @override
  String get invAnother => 'एक और बनाएँ';

  @override
  String get invOpenSection => 'खुले आमंत्रण';

  @override
  String invOpenItem(String role, String date) {
    return '$role · $date तक';
  }

  @override
  String get invRevoke => 'रद्द करें';

  @override
  String invRevokeCode(String code) {
    return 'आमंत्रण $code रद्द करें';
  }

  @override
  String get invRevokeTitle => 'यह आमंत्रण रद्द करें?';

  @override
  String get invRevokeBody =>
      'कोड काम करना बंद कर देगा। जो लोग पहले जुड़ चुके हैं उनकी पहुँच बनी रहेगी।';

  @override
  String get invRevoked => 'आमंत्रण रद्द किया गया';

  @override
  String get invFailed =>
      'आमंत्रण नहीं बन सका। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get invRevokeFailed =>
      'आमंत्रण रद्द नहीं हो सका। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get invLoadFailed => 'आपके खुले आमंत्रण लोड नहीं हो सके।';

  @override
  String get invDepName => 'नाम';

  @override
  String get invDepNameHint => 'जैसे, सारा';

  @override
  String get invDepNameEmpty => 'कृपया नाम लिखें।';

  @override
  String get invDepNote =>
      'आश्रित का कोई लॉगिन नहीं होता। आप उनकी दवाएँ अपने खाते से देखते और संभालते हैं।';

  @override
  String get invDepCreate => 'प्रोफ़ाइल बनाएँ';

  @override
  String invDepCreated(String name) {
    return '$name की प्रोफ़ाइल बन गई';
  }

  @override
  String get invDepFailed =>
      'प्रोफ़ाइल नहीं बन सकी। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get profilesJoin => 'कोड से जुड़ें';

  @override
  String get profilesJoinSub => 'किसी ने आमंत्रित किया? उनका कोड दर्ज करें';

  @override
  String get joinTitle => 'कोड से जुड़ें';

  @override
  String get joinHint => 'आपको मिला आमंत्रण कोड दर्ज करें।';

  @override
  String get joinCodeLabel => 'आमंत्रण कोड';

  @override
  String get joinLookUp => 'कोड जाँचें';

  @override
  String get joinChecking => 'जाँच हो रही है...';

  @override
  String get joinBadCode =>
      'यह कोड सही नहीं है। इसमें 12 अक्षर और अंक होते हैं।';

  @override
  String get joinNotFound =>
      'इस कोड का कोई आमंत्रण नहीं मिला। उसे जाँचें और फिर कोशिश करें।';

  @override
  String get joinOwnInvite =>
      'यह आपका अपना आमंत्रण है। कोड उस व्यक्ति को भेजें जिसे आप आमंत्रित करना चाहते हैं।';

  @override
  String get joinUsed => 'यह आमंत्रण पहले ही इस्तेमाल हो चुका है।';

  @override
  String get joinRevoked => 'मालिक ने यह आमंत्रण रद्द कर दिया है।';

  @override
  String get joinExpired => 'यह आमंत्रण समाप्त हो गया है। मालिक से नया माँगें।';

  @override
  String get joinAlready => 'आपके पास इस प्रोफ़ाइल की पहुँच पहले से है।';

  @override
  String get joinLookupFailed =>
      'कोड जाँचा नहीं जा सका। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String joinFrom(String name, String profile) {
    return '$name ने आपको $profile की प्रोफ़ाइल पर आमंत्रित किया';
  }

  @override
  String joinFromUnknown(String profile) {
    return 'आपको $profile की प्रोफ़ाइल पर आमंत्रित किया गया';
  }

  @override
  String get joinYouCan => 'आप कर सकेंगे:';

  @override
  String get joinCanView => 'इस प्रोफ़ाइल की दवाएँ और खुराकें देखना';

  @override
  String get joinCannotChange => 'आप कुछ बदल नहीं सकेंगे';

  @override
  String joinUntil(String date) {
    return '$date तक मान्य';
  }

  @override
  String get joinAccept => 'स्वीकार करें और जुड़ें';

  @override
  String get joinJoining => 'जुड़ रहे हैं...';

  @override
  String get joinFailed =>
      'जुड़ा नहीं जा सका। हो सकता है आमंत्रण अभी इस्तेमाल हुआ हो या प्रोफ़ाइल भरी हो। फिर कोशिश करें या नया कोड माँगें।';

  @override
  String joinDone(String profile) {
    return 'आप $profile की प्रोफ़ाइल से जुड़ गए';
  }

  @override
  String get joinOpen => 'यह प्रोफ़ाइल खोलें';

  @override
  String get joinDoneButton => 'हो गया';

  @override
  String get mpTitle => 'अनुमतियाँ';

  @override
  String mpSubtitle(String name) {
    return '$name तक पहुँच वाले लोग';
  }

  @override
  String mpEmpty(String name) {
    return '$name तक अभी किसी और की पहुँच नहीं है।';
  }

  @override
  String get mpEmptyHint =>
      'इस प्रोफ़ाइल को साझा करने के लिए किसी को आमंत्रित करें।';

  @override
  String get mpInvite => 'किसी को आमंत्रित करें';

  @override
  String get mpMemberFallback => 'सदस्य';

  @override
  String mpJoined(String date) {
    return '$date को जुड़े';
  }

  @override
  String get mpReadOnly => 'केवल देखने के लिए';

  @override
  String mpOnlyOwner(String name) {
    return 'केवल $name का मालिक ही बदल सकता है कि किसके पास पहुँच है।';
  }

  @override
  String get mpLoadFailed =>
      'पहुँच वाले लोग लोड नहीं हो सके। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String mpEditTitle(String name) {
    return '$name की पहुँच';
  }

  @override
  String get mpSave => 'बदलाव सहेजें';

  @override
  String get mpSaving => 'सहेजा जा रहा है...';

  @override
  String get mpSaved => 'पहुँच अपडेट हुई';

  @override
  String get mpSaveFailed =>
      'बदलाव सहेजे नहीं जा सके। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get mpRemove => 'पहुँच हटाएँ';

  @override
  String mpRemoveTitle(String name) {
    return '$name को हटाएँ?';
  }

  @override
  String mpRemoveBody(String name, String profile) {
    return '$name की $profile तक पहुँच तुरंत ख़त्म हो जाएगी। जो उन्होंने दर्ज किया वह प्रोफ़ाइल में रहेगा।';
  }

  @override
  String mpRemoved(String name) {
    return '$name की पहुँच अब नहीं है';
  }

  @override
  String get mpRemoveFailed =>
      'पहुँच हटाई नहीं जा सकी। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get leaveAction => 'प्रोफ़ाइल छोड़ें';

  @override
  String leaveTooltip(String name) {
    return '$name छोड़ें';
  }

  @override
  String leaveTitle(String name) {
    return '$name छोड़ें?';
  }

  @override
  String leaveBody(String name) {
    return 'आप $name की पहुँच तुरंत खो देंगे। वापस आने के लिए मालिक को आपको दोबारा आमंत्रित करना होगा।';
  }

  @override
  String leaveDone(String name) {
    return 'आपने $name छोड़ दिया';
  }

  @override
  String get leaveFailed =>
      'प्रोफ़ाइल छोड़ी नहीं जा सकी। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get fsTitle => 'अपने परिवार से जुड़ें';

  @override
  String get fsSubtitle =>
      'अपनी दवाएँ परिवार के सदस्य या देखभालकर्ता के साथ साझा करें, या किसी और की प्रोफ़ाइल से जुड़ें। आप यह बाद में प्रोफ़ाइल से भी कर सकते हैं।';

  @override
  String get fsInviteTitle => 'देखभालकर्ता या परिवार के सदस्य को आमंत्रित करें';

  @override
  String get fsInviteSub =>
      'आपको उन्हें देने के लिए एक कोड मिलता है। वे उसे अपने फ़ोन पर दर्ज करते हैं';

  @override
  String get fsFinish => 'सेटअप पूरा करें';

  @override
  String communityAvatarOption(int n) {
    return 'अवतार $n';
  }

  @override
  String get communityRulesNote =>
      'विनम्र रहें। चिकित्सा सलाह न दें और न माँगें। पोस्ट की रिपोर्ट की जा सकती है, और जो इन नियमों को तोड़े उसे मॉडरेटर हटा सकते हैं।';

  @override
  String get communityLoadMore => 'और लोड करें';

  @override
  String get communityRefreshFailed =>
      'रीफ़्रेश नहीं हो सका। पहले लोड की गई पोस्ट दिख रही हैं।';

  @override
  String get communityAllBlocked =>
      'यहाँ की पोस्ट उन लोगों की हैं जिन्हें आपने ब्लॉक किया है।';

  @override
  String get communityPostUnconfirmed =>
      'आपकी पोस्ट की पुष्टि नहीं हो सकी। कनेक्शन लौटने पर यह भेजी जा सकती है, इसलिए दोबारा पोस्ट करने से पहले समूह देख लें।';

  @override
  String get communityDiscardTitle => 'लिखा हुआ हटा दें?';

  @override
  String get communityDiscard => 'हटा दें';

  @override
  String get communityKeepWriting => 'लिखते रहें';

  @override
  String get communityMoreOptions => 'और विकल्प';

  @override
  String get communityCommentUnconfirmed =>
      'आपकी टिप्पणी की पुष्टि नहीं हो सकी। कनेक्शन लौटने पर यह भेजी जा सकती है, इसलिए दोबारा भेजने से पहले टिप्पणियाँ देख लें।';

  @override
  String get communityCommentsAllBlocked =>
      'यहाँ की टिप्पणियाँ उन लोगों की हैं जिन्हें आपने ब्लॉक किया है।';

  @override
  String get communitySavedAllBlocked =>
      'आपकी सहेजी गई पोस्ट उन लोगों की हैं जिन्हें आपने ब्लॉक किया है।';

  @override
  String get communityDismissTitle => 'ये रिपोर्ट खारिज करें?';

  @override
  String get communityDismissBody =>
      'पोस्ट या टिप्पणी बनी रहेगी। रिपोर्ट हट जाएँगी और वापस नहीं लाई जा सकेंगी।';

  @override
  String get communityDismissHiddenBody =>
      'यह पोस्ट छिपी रहेगी। रिपोर्ट के बिना आप इसे यहाँ से दोबारा नहीं दिखा सकेंगे। दिखाना हो तो रद्द करके पहले इसे दोबारा दिखाने का विकल्प चुनें।';

  @override
  String get splashTagline => 'आपकी सेहत। आपका परिवार। समय पर।';

  @override
  String get splashFooter => '© 2026 MedRemind · सुरक्षित और निजी';

  @override
  String get onboardTitle1 => 'कोई खुराक न छूटे';

  @override
  String get onboardBody1 => 'हर दवा के रिमाइंडर, आपके और आपके परिवार के लिए।';

  @override
  String get onboardTitle2 => 'सही राह पर रहें';

  @override
  String get onboardBody2 => 'हर दिन दवाओं का आसान और साफ़ कार्यक्रम।';

  @override
  String get onboardTitle3 => 'परिवार का ख़याल रखें';

  @override
  String get onboardBody3 => 'अपनों के रिमाइंडर एक ही जगह से संभालें।';

  @override
  String get onboardTitle4 => 'आपकी सेहत, आसान';

  @override
  String get onboardBody4 =>
      'अपनी दिनचर्या के अनुसार रिमाइंडर से अच्छी आदतें बनाएँ।';

  @override
  String get onboardNext => 'आगे';

  @override
  String get onboardStart => 'शुरू करें';

  @override
  String get onboardSkip => 'छोड़ें';

  @override
  String onboardPage(int page, int total) {
    return 'पेज $page / $total';
  }

  @override
  String get appBlockedStoreError =>
      'स्टोर नहीं खुल सका। अपना ऐप स्टोर खोलकर MedRemind अपडेट करें।';

  @override
  String get appBlockedStillBlocked =>
      'अभी कुछ नहीं बदला है। कृपया बाद में फिर कोशिश करें।';

  @override
  String get aiConsentLater =>
      'अगर बाद में AI से लिखे उत्तर जोड़े गए, तो पहले आपसे दोबारा पूछा जाएगा।';

  @override
  String get aiChatSend => 'भेजें';

  @override
  String get aiLabelBoxed => 'बॉक्स वाली चेतावनी';

  @override
  String get aiLabelUses => 'किस काम आती है';

  @override
  String get aiLabelDoNotUse => 'इन स्थितियों में न लें';

  @override
  String get aiLabelWarnings => 'चेतावनियाँ';

  @override
  String get aiLabelSideEffects => 'दुष्प्रभाव';

  @override
  String get aiLabelInteractions => 'दवाओं की परस्पर क्रिया';

  @override
  String get aiLabelStorage => 'भंडारण';

  @override
  String get aiLabelEnglish => 'आधिकारिक लेबल का पाठ अंग्रेज़ी में है।';

  @override
  String get aiHistoryDeleteUnconfirmed =>
      'हटाने की पुष्टि नहीं हो सकी। अपना कनेक्शन जाँचें और यह सूची दोबारा खोलें।';

  @override
  String aiChatAssumedMedicine(String name) {
    return 'यह जानकारी $name के बारे में है, जो आपकी सूची की दवा है। किसी और दवा के लिए अपने फार्मासिस्ट से पूछें।';
  }

  @override
  String get notifActionTaken => 'ले ली';

  @override
  String get notifActionSkip => 'छोड़ें';

  @override
  String get notifActionSnooze => 'बाद में';

  @override
  String get notifChannelDoseQuiet => 'बिना जवाब वाले अलार्म के रिमाइंडर';

  @override
  String get notifChannelDose => 'खुराक रिमाइंडर';

  @override
  String get notifChannelDoseDesc => 'तय दवा रिमाइंडर';

  @override
  String get accountPurgeLoginRemains =>
      'आपका डेटा हटा दिया गया है और आप साइन आउट हो गए हैं, पर आपका साइन-इन (ईमेल और पासवर्ड) हटाया नहीं जा सका। इसे हटवाने के लिए सहायता से संपर्क करें।';

  @override
  String get scanCameraDenied => 'कैमरे की अनुमति नहीं है';

  @override
  String get scanOpenSettings => 'सेटिंग खोलें';

  @override
  String get photoTitle => 'प्रोफ़ाइल फ़ोटो';

  @override
  String get photoSubtitle => 'फ़ोटो इसी फ़ोन पर रहती है।';

  @override
  String get photoGallery => 'गैलरी से चुनें';

  @override
  String get photoGalleryHint => 'इस फ़ोन की कोई फ़ोटो चुनें';

  @override
  String get photoCamera => 'फ़ोटो लें';

  @override
  String get photoCameraHint => 'कैमरा इस्तेमाल करें';

  @override
  String get photoRemove => 'फ़ोटो हटाएँ';

  @override
  String get photoRemoveHint => 'डिफ़ॉल्ट आइकन दिखाएँ';

  @override
  String get photoUpdated => 'प्रोफ़ाइल फ़ोटो अपडेट हो गई';

  @override
  String get photoRemoved => 'प्रोफ़ाइल फ़ोटो हटा दी गई';

  @override
  String get photoUpdateFailed => 'फ़ोटो अपडेट नहीं हो सकी। फिर कोशिश करें।';

  @override
  String get photoRemoveFailed => 'फ़ोटो हटाई नहीं जा सकी। फिर कोशिश करें।';

  @override
  String get photoAccessDenied =>
      'अनुमति नहीं मिली। आप फ़ोन की सेटिंग में अनुमति दे सकते हैं।';

  @override
  String get passwordShow => 'पासवर्ड दिखाएँ';

  @override
  String get passwordHide => 'पासवर्ड छिपाएँ';

  @override
  String get loadingLabel => 'लोड हो रहा है';
}
