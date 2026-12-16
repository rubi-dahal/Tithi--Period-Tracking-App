// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appTitle => 'तिथि';

  @override
  String get navToday => 'आज';

  @override
  String get navCalendar => 'पात्रो';

  @override
  String get navSettings => 'सेटिङ';

  @override
  String get actionNext => 'अर्को';

  @override
  String get actionBack => 'पछाडि';

  @override
  String get actionSkip => 'छोड्नुहोस्';

  @override
  String get actionDone => 'भयो';

  @override
  String get actionCancel => 'रद्द गर्नुहोस्';

  @override
  String get actionSave => 'सेभ गर्नुहोस्';

  @override
  String get onboardingWelcomeTitle => 'तिथिमा स्वागत छ';

  @override
  String get onboardingNameTitle => 'तपाईंलाई के भनेर बोलाऔँ?';

  @override
  String get onboardingNameHint =>
      'यो एपभित्र तपाईंलाई अभिवादन गर्न मात्र प्रयोग हुन्छ। यो यही फोनमा रहन्छ, र सूचना वा विजेटमा कहिल्यै देखिँदैन।';

  @override
  String get onboardingNameSkip => 'छोड्नुहोस्';

  @override
  String get nameLabel => 'तपाईंको नाम';

  @override
  String get nameHelper => 'ऐच्छिक';

  @override
  String get onboardingWelcomeBody => 'आफ्नो चक्र बुझ्ने शान्त, निजी ठाउँ।';

  @override
  String get onboardingPrivacyOnDevice =>
      'तपाईंको डाटा इन्क्रिप्ट गरेर यही फोनमा मात्र रहन्छ।';

  @override
  String get onboardingPrivacyNoAccount => 'न खाता, न विज्ञापन, न ट्र्याकर।';

  @override
  String get onboardingDisclaimer =>
      'तिथि जानकारीका लागि मात्र हो। यो रोगको निदान होइन, र गर्भनिरोधको उपाय पनि होइन।';

  @override
  String get onboardingGetStarted => 'सुरु गर्नुहोस्';

  @override
  String get onboardingSkipSetup => 'सेटअप छोड्नुहोस्';

  @override
  String get onboardingLastPeriodTitle =>
      'तपाईंको पछिल्लो महिनावारी कहिले सुरु भयो?';

  @override
  String get onboardingLastPeriodHint =>
      'अनुमान भए पनि हुन्छ। पछि बदल्न सकिन्छ।';

  @override
  String get onboardingPickDate => 'मिति छान्नुहोस्';

  @override
  String get onboardingDontRemember => 'मलाई याद छैन';

  @override
  String get onboardingCycleTitle => 'तपाईंको चक्र प्रायः कति लामो हुन्छ?';

  @override
  String get onboardingCycleHint =>
      'एउटा महिनावारीको पहिलो दिनदेखि अर्कोको पहिलो दिनसम्म। थाहा छैन? 28 नै राख्नुहोस्: तपाईंले लेखेका कुराबाट तिथि सिक्छ।';

  @override
  String get onboardingPeriodLengthLabel => 'महिनावारीको अवधि';

  @override
  String get onboardingCycleLengthLabel => 'चक्रको अवधि';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get onboardingGoalTitle => 'तपाईं तिथि किन चलाउँदै हुनुहुन्छ?';

  @override
  String get onboardingGoalHint =>
      'यसले सुझाव र अनुमान बदल्छ। जुनसुकै बेला बदल्न सकिन्छ।';

  @override
  String get onboardingFinish => 'तिथि चलाउन सुरु गर्नुहोस्';

  @override
  String decreaseLabel(String label) {
    return '$label घटाउनुहोस्';
  }

  @override
  String increaseLabel(String label) {
    return '$label बढाउनुहोस्';
  }

  @override
  String get lifeStageTrack => 'मेरो चक्र ट्र्याक गर्ने';

  @override
  String get lifeStageTryingToConceive => 'गर्भधारणको प्रयास';

  @override
  String get lifeStagePregnancy => 'गर्भवती';

  @override
  String get lifeStagePostpartum => 'सुत्केरीपछि';

  @override
  String get lifeStagePerimenopause => 'रजोनिवृत्तिको सुरुवात';

  @override
  String get lifeStageMenopause => 'रजोनिवृत्ति';

  @override
  String get phaseMenstrual => 'महिनावारी चरण';

  @override
  String get phaseFollicular => 'फलिकुलर चरण';

  @override
  String get phaseOvulatory => 'डिम्बक्षरण चरण';

  @override
  String get phaseLuteal => 'लुटियल चरण';

  @override
  String cycleDay(int day) {
    return 'दिन $day';
  }

  @override
  String moonSemantics(int day, String phase) {
    return 'चक्रको दिन $day, $phase';
  }

  @override
  String get homeNextPeriodTitle => 'अर्को महिनावारी';

  @override
  String homeNextPeriodRange(String start, String end) {
    return 'सम्भवतः $start – $end';
  }

  @override
  String homeNextPeriodInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'करिब $count दिनमा',
      one: 'करिब 1 दिनमा',
      zero: 'आज सुरु हुन सक्छ',
    );
    return '$_temp0';
  }

  @override
  String get confidenceLow => 'कम भरोसा';

  @override
  String get confidenceMedium => 'मध्यम भरोसा';

  @override
  String get confidenceHigh => 'उच्च भरोसा';

  @override
  String whyBasedOnCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'तपाईंका पछिल्ला $count चक्रमा आधारित।',
      two: 'तपाईंका पछिल्ला 2 चक्र र तपाईंले लेखेको अवधिमा आधारित।',
      one: 'तपाईंको पछिल्लो चक्र र तपाईंले लेखेको अवधिमा आधारित।',
    );
    return '$_temp0';
  }

  @override
  String get whyColdStart =>
      'तपाईंले लेखेको चक्रको अवधिमा आधारित। 3 चक्रपछि अनुमान तपाईंअनुसार हुँदै जान्छ।';

  @override
  String get whyIrregular =>
      'तपाईंका हालका चक्र फरक-फरक छन्, त्यसैले दायरा फराकिलो छ।';

  @override
  String get homeNoDataBody =>
      '\"आज लेख्नुहोस्\" थिच्नुहोस् वा पात्रोमा कुनै दिन छान्नुहोस्। पहिलो महिनावारी लेखेपछि अनुमान देखिन्छ।';

  @override
  String get homePausedTitle => 'अनुमान रोकिएको छ';

  @override
  String get homePausedBody =>
      'गर्भावस्था र सुत्केरीपछिको समयमा महिनावारीको अनुमान रोकिन्छ। तपाईं कस्तो महसुस गर्दै हुनुहुन्छ भनेर लेख्न सक्नुहुन्छ।';

  @override
  String get homeMenopauseTitle => 'रजोनिवृत्ति मोड';

  @override
  String get homeMenopauseBody =>
      'तिथिले महिनावारीको अनुमान गर्दैन। लक्षण र कुनै रक्तस्राव भए अझै लेख्न सक्नुहुन्छ।';

  @override
  String get homeFertileTitle => 'गर्भधारण हुन सक्ने समय (अनुमान)';

  @override
  String homeFertileRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get homeFertileDisclaimer => 'अनुमान मात्र। गर्भनिरोधको उपाय होइन।';

  @override
  String get homeTipTitle => 'यो चरणका लागि';

  @override
  String get homeLogToday => 'आज लेख्नुहोस्';

  @override
  String get greetingMorning => 'शुभ प्रभात';

  @override
  String get greetingAfternoon => 'शुभ दिउँसो';

  @override
  String get greetingEvening => 'शुभ साँझ';

  @override
  String get greetingNight => 'शुभ रात्रि';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get todayCardLabel => 'आज';

  @override
  String get lateAskTitle => 'के महिनावारी सुरु भयो?';

  @override
  String lateAskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'यो करिब $count दिनअघि आउने अनुमान थियो।',
      one: 'यो करिब १ दिनअघि आउने अनुमान थियो।',
    );
    return '$_temp0';
  }

  @override
  String lateAskBodyDiscreet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सामान्य मितिभन्दा करिब $count दिन ढिला।',
      one: 'सामान्य मितिभन्दा करिब १ दिन ढिला।',
    );
    return '$_temp0';
  }

  @override
  String get lateAskTitleDiscreet => 'के सुरु भयो?';

  @override
  String get lateYesToday => 'हो, आज सुरु भयो';

  @override
  String get lateYesEarlier => 'पहिले नै सुरु भएको थियो';

  @override
  String get lateNotYet => 'अहिलेसम्म छैन';

  @override
  String get lateTomorrow => 'भोलि सम्झाउनुहोस्';

  @override
  String get lateEarlierHelp => 'कहिले सुरु भयो?';

  @override
  String get lateSaved => 'सेभ भयो। तपाईंको अनुमान अपडेट भयो।';

  @override
  String get lateNotYetDone => 'ठिक छ। Tithi ले २ दिनपछि फेरि सोध्नेछ।';

  @override
  String get lateTomorrowDone => 'ठिक छ। Tithi ले भोलि फेरि सोध्नेछ।';

  @override
  String get lateInfoTitle => 'चक्र धेरै कारणले ढिला हुन सक्छ';

  @override
  String get lateInfoBody =>
      'तनाव, कम निद्रा, यात्रा, बिरामी, तौल वा व्यायाममा परिवर्तन, हर्मोन र गर्भावस्थाले महिनावारी ढिला गराउन सक्छ। यदि तपाईं गर्भवती हुन सक्नुहुन्छ भने घरमै गर्ने गर्भ परीक्षणले थाहा दिन सक्छ। महिनावारी प्रायः ढिला हुन्छ वा आउँदैन भने डाक्टरसँग कुरा गर्ने विचार गर्नुहोस्। यो रोग निदान होइन।';

  @override
  String get lateInfoAsk => 'यसबारे Tithi लाई सोध्नुहोस्';

  @override
  String get lateInfoShow => 'थप जान्नुहोस्';

  @override
  String get todayLogTitle => 'आज कस्तो महसुस गर्दै हुनुहुन्छ?';

  @override
  String get todayLogBody => 'केही ट्यापमै रक्तस्राव, मुड वा लक्षण लेख्नुहोस्।';

  @override
  String get todayLogBodyDiscreet => 'केही ट्यापमै आजको नोट थप्नुहोस्।';

  @override
  String get todayLoggedLink => 'आजको लग सम्पादन गर्नुहोस्';

  @override
  String todayMedTitle(String name) {
    return 'आज $name लिनुपर्ने छ';
  }

  @override
  String get todayMedTitleDiscreet => 'आज लिनुपर्ने केही छ';

  @override
  String get todayMedTaken => 'लिएँ भनी चिन्ह लगाउनुहोस्';

  @override
  String get todayMedDone => 'लिएको भनी चिन्ह लगाइयो।';

  @override
  String get todayTipDiscreet =>
      'पानी पिउनुहोस्, अलिकति हिँडडुल गर्नुहोस् र सकेसम्म आराम गर्नुहोस्।';

  @override
  String get todayNewTitle => 'Tithi मा स्वागत छ';

  @override
  String get todayNewBody =>
      'आफ्नो चक्रको दिन र अनुमान हेर्न पछिल्लो महिनावारीको पहिलो दिन थप्नुहोस्।';

  @override
  String get todayNewBodyDiscreet => 'सुरु गर्न आफ्नो पहिलो मिति थप्नुहोस्।';

  @override
  String get todayNewButton => 'महिनावारी थप्नुहोस्';

  @override
  String get todayNewButtonDiscreet => 'मिति थप्नुहोस्';

  @override
  String get todayPausedBody =>
      'जुनसुकै बेला आफू कस्तो महसुस गर्दै हुनुहुन्छ लेख्नुहोस्।';

  @override
  String get tipCategoryMove => 'चलफल';

  @override
  String get tipCategoryNourish => 'खानपान';

  @override
  String get tipCategoryFocus => 'ध्यान';

  @override
  String get tipCategorySocial => 'सामाजिक ऊर्जा';

  @override
  String get tipMenstrualMove =>
      'हिँडाइ, तन्काइ वा योग जस्ता हल्का चलफलले राम्रो महसुस गराउन सक्छ। आराम गर्नु पनि उपयोगी हो।';

  @override
  String get tipMenstrualNourish =>
      'तातो खाना, पानी, र दाल तथा हरियो सागजस्ता आइरनयुक्त खाना।';

  @override
  String get tipMenstrualFocus =>
      'ठूला नयाँ काम सुरु गर्नुभन्दा सोच्ने, समीक्षा गर्ने र योजना बनाउने राम्रो समय।';

  @override
  String get tipMenstrualSocial =>
      'योजना सानो राख्नु र थप जिम्मेवारीलाई होइन भन्नु ठीक हो।';

  @override
  String get tipFollicularMove =>
      'प्रायः ऊर्जा बढ्छ: केही नयाँ प्रयास गर्नुहोस् वा बिस्तारै गति बढाउनुहोस्।';

  @override
  String get tipFollicularNourish =>
      'बढ्दो ऊर्जाका लागि ताजा, रंगीन खाना र प्रोटिन।';

  @override
  String get tipFollicularFocus =>
      'जिज्ञासा प्रायः बढी हुन्छ: नयाँ काम थाल्नुहोस्, नयाँ सीप सिक्नुहोस्।';

  @override
  String get tipFollicularSocial =>
      'मानिसहरूसँग सम्पर्क गर्ने, भेट्ने र योजना बनाउने स्वाभाविक समय।';

  @override
  String get tipOvulatoryMove =>
      'धेरैलाई यतिबेला सबैभन्दा बलियो महसुस हुन्छ: कडा व्यायामका लागि राम्रो समय।';

  @override
  String get tipOvulatoryNourish => 'रेसायुक्त तरकारी र प्रशस्त पानी।';

  @override
  String get tipOvulatoryFocus =>
      'कुराकानी प्रायः सहज हुन्छ: प्रस्तुति, छलफल, विचार राख्ने काम।';

  @override
  String get tipOvulatorySocial =>
      'सामाजिक ऊर्जा प्रायः उच्च हुन्छ: अरूसँग समय बिताउनुहोस्।';

  @override
  String get tipLutealMove =>
      'नियमित, मध्यम चलफल; महिनावारी नजिकिँदै गर्दा बिस्तारै कम गर्नुहोस्।';

  @override
  String get tipLutealNourish =>
      'जटिल कार्बोहाइड्रेटसहितको नियमित खाना, र नट तथा बीउजस्ता म्याग्नेसियमयुक्त खाना।';

  @override
  String get tipLutealFocus =>
      'काम सक्ने, मिलाउने र सानातिना कुरामा ध्यान दिने काम राम्रो।';

  @override
  String get tipLutealSocial =>
      'शान्त समय जोगाउनुहोस्; ठूला योजनाभन्दा आरामदायी योजना राम्रो लाग्न सक्छ।';

  @override
  String get logTitleToday => 'आज';

  @override
  String get logFlowTitle => 'रक्तस्राव';

  @override
  String get flowNone => 'छैन';

  @override
  String get flowSpotting => 'थोपा मात्र';

  @override
  String get flowLight => 'थोरै';

  @override
  String get flowMedium => 'मध्यम';

  @override
  String get flowHeavy => 'धेरै';

  @override
  String get flowVeryHeavy => 'धेरै नै';

  @override
  String get logMoodTitle => 'मनस्थिति';

  @override
  String get mood1 => 'धेरै उदास';

  @override
  String get mood2 => 'उदास';

  @override
  String get mood3 => 'ठीकै';

  @override
  String get mood4 => 'राम्रो';

  @override
  String get mood5 => 'धेरै राम्रो';

  @override
  String get logEnergyTitle => 'ऊर्जा';

  @override
  String get energy1 => 'एकदम थकित';

  @override
  String get energy2 => 'थकित';

  @override
  String get energy3 => 'सामान्य';

  @override
  String get energy4 => 'जोसिलो';

  @override
  String get energy5 => 'ऊर्जाले भरिपूर्ण';

  @override
  String get logSymptomsTitle => 'लक्षणहरू';

  @override
  String get logPainMap => 'दुखाइको नक्सा';

  @override
  String logPainMapCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ठाउँ चिनो लगाइएका',
      one: '1 ठाउँ चिनो लगाइएको',
      zero: 'दुखेको ठाउँ चिनो लगाउन थिच्नुहोस्',
    );
    return '$_temp0';
  }

  @override
  String get logNotesTitle => 'टिपोट';

  @override
  String get logNotesHint => 'आजको बारेमा अरू केही?';

  @override
  String get logSaveFailed =>
      'त्यो परिवर्तन सेभ हुन सकेन। फेरि प्रयास गर्नुहोस्।';

  @override
  String get symptom_cramps => 'पेट बटारिने';

  @override
  String get symptom_headache => 'टाउको दुखाइ';

  @override
  String get symptom_back_pain => 'ढाड दुखाइ';

  @override
  String get symptom_breast_tenderness => 'स्तन दुख्ने';

  @override
  String get symptom_joint_pain => 'जोर्नी दुखाइ';

  @override
  String get symptom_bloating => 'पेट फुल्ने';

  @override
  String get symptom_nausea => 'वाकवाकी';

  @override
  String get symptom_constipation => 'कब्जियत';

  @override
  String get symptom_diarrhea => 'पखाला';

  @override
  String get symptom_cravings => 'खानेकुराको तीव्र इच्छा';

  @override
  String get symptom_acne => 'डन्डिफोर';

  @override
  String get symptom_oily_skin => 'तैलीय छाला';

  @override
  String get symptom_dry_skin => 'सुख्खा छाला';

  @override
  String get symptom_fatigue => 'थकान';

  @override
  String get symptom_dizziness => 'रिंगटा';

  @override
  String get symptom_hot_flashes => 'अचानक गर्मी हुने';

  @override
  String get symptom_night_sweats => 'रातमा पसिना';

  @override
  String get symptom_insomnia => 'निद्रा नलाग्ने';

  @override
  String get painMapTitle => 'कहाँ दुख्छ?';

  @override
  String get painFront => 'अगाडि';

  @override
  String get painBack => 'पछाडि';

  @override
  String painIntensity(int value) {
    return 'तीव्रता: 10 मा $value';
  }

  @override
  String get painSelectRegion => 'शरीरको कुनै भाग थिच्नुहोस्।';

  @override
  String painRegionSemantics(String region, String state) {
    return '$region, $state';
  }

  @override
  String get painNotMarked => 'चिनो लगाइएको छैन';

  @override
  String painMarked(int value) {
    return 'दुखाइ 10 मा $value';
  }

  @override
  String get region_head => 'टाउको';

  @override
  String get region_chest => 'छाती';

  @override
  String get region_upperAbdomen => 'माथिल्लो पेट';

  @override
  String get region_lowerAbdomenLeft => 'तल्लो पेट, देब्रे';

  @override
  String get region_lowerAbdomenCenter => 'तल्लो पेट, बीच';

  @override
  String get region_lowerAbdomenRight => 'तल्लो पेट, दाहिने';

  @override
  String get region_pelvis => 'कम्मरको तल्लो भाग';

  @override
  String get region_thighs => 'तिघ्रा';

  @override
  String get region_upperBack => 'माथिल्लो ढाड';

  @override
  String get region_lowerBack => 'तल्लो ढाड';

  @override
  String get region_buttocks => 'नितम्ब';

  @override
  String get region_legs => 'खुट्टा';

  @override
  String get calendarPrevMonth => 'अघिल्लो महिना';

  @override
  String get calendarNextMonth => 'अर्को महिना';

  @override
  String get legendPeriod => 'महिनावारी';

  @override
  String get legendPredicted => 'अनुमानित महिनावारी';

  @override
  String get legendFertile => 'गर्भधारण हुन सक्ने समय (अनुमान)';

  @override
  String get legendToday => 'आज';

  @override
  String get legendLogged => 'केही लेखिएको';

  @override
  String get calendarAddPeriod => 'महिनावारी थप्नुहोस्';

  @override
  String get calendarChooseMonth => 'महिना छान्नुहोस्';

  @override
  String get calendarThisMonth => 'यो महिना';

  @override
  String get dayActionLog => 'यो दिन लग गर्नुहोस्';

  @override
  String get dayActionEditPeriod => 'यो महिनावारी सम्पादन गर्नुहोस्';

  @override
  String get dayActionStart => 'महिनावारी यही दिन सुरु भयो';

  @override
  String get dayActionEnd => 'महिनावारी यही दिन सकियो';

  @override
  String get periodAddTitle => 'महिनावारी थप्नुहोस्';

  @override
  String get periodEditTitle => 'महिनावारी सम्पादन';

  @override
  String get periodEditorIntro =>
      'पहिलेका वर्षहरूको समेत कुनै पनि पुरानो महिनावारी थप्नुहोस्। सेभ गर्नेबित्तिकै अनुमानहरू अद्यावधिक हुन्छन्।';

  @override
  String get periodStartLabel => 'सुरु भएको';

  @override
  String get periodEndLabel => 'सकिएको';

  @override
  String get periodOngoing => 'अझै जारी छ';

  @override
  String get periodOngoingHint => 'अहिलेसम्म अन्तिम मिति छैन';

  @override
  String periodLength(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '१ दिन',
    );
    return '$_temp0';
  }

  @override
  String periodLengthSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अहिलेसम्म $count दिन',
      one: 'अहिलेसम्म पहिलो दिन',
    );
    return '$_temp0';
  }

  @override
  String get periodProblemEndBeforeStart =>
      'अन्तिम मिति सुरु मितिभन्दा अगाडि हुन सक्दैन।';

  @override
  String get periodProblemStartInFuture => 'सुरु मिति भविष्यमा हुन सक्दैन।';

  @override
  String get periodProblemEndInFuture =>
      'अन्तिम मिति भविष्यमा हुन सक्दैन। अझै जारी छ भने, \'अझै जारी छ\' खोल्नुहोस्।';

  @override
  String get periodProblemOngoingNotLatest =>
      'सबैभन्दा पछिल्लो महिनावारी मात्र जारी रहन सक्छ। कृपया अन्तिम मिति थप्नुहोस्।';

  @override
  String get periodWarningLong =>
      'यो १० दिनभन्दा लामो छ। तपाईं यसलाई अझै सेभ गर्न सक्नुहुन्छ। रक्तस्राव प्रायः यति लामो हुन्छ भने, डाक्टरलाई भन्नु राम्रो हुन्छ।';

  @override
  String get periodOverlapNote =>
      'यो तपाईंले पहिले लग गरेको महिनावारीसँग खप्टिन्छ। सेभ गर्दा तिनलाई एउटै बनाउने विकल्प आउँछ।';

  @override
  String get periodMergeTitle => 'महिनावारीहरू एउटै बनाउने?';

  @override
  String periodMergeBody(int count, String range) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'तपाईंले लग गरेका $count वटा महिनावारी',
      one: 'तपाईंले लग गरेको एउटा महिनावारी',
    );
    return 'यो $_temp0सँग खप्टिन्छ। तिनलाई एउटै महिनावारी बनाउने: $range?';
  }

  @override
  String get periodMerge => 'एउटै बनाउनुहोस्';

  @override
  String periodRange(String start, String end) {
    return '$start देखि $end सम्म';
  }

  @override
  String periodOngoingRange(String start) {
    return '$start देखि, अझै जारी';
  }

  @override
  String get periodOrphanTitle => 'नयाँ मितिबाहिरको रक्तस्राव हटाउने?';

  @override
  String periodOrphanBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '१ दिन',
    );
    return 'तपाईंले $_temp0 रक्तस्राव लग गर्नुभएको थियो, जुन अब यो महिनावारीभित्र पर्दैन। त्यहाँको रक्तस्राव हटाउने? तपाईंले लग गरेका अरू कुरा रहन्छन्।';
  }

  @override
  String get periodOrphanKeep => 'राख्नुहोस्';

  @override
  String get periodOrphanClear => 'हटाउनुहोस्';

  @override
  String get periodDelete => 'महिनावारी मेटाउनुहोस्';

  @override
  String get periodDeleteTitle => 'यो महिनावारी मेटाउने?';

  @override
  String periodDeleteBody(String range) {
    return '$range। अनुमानहरू अद्यावधिक हुनेछन्।';
  }

  @override
  String periodDeleteClearFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ती $count दिन',
      one: 'त्यो दिन',
    );
    return '$_temp0 लग गरिएको रक्तस्राव पनि हटाउनुहोस्';
  }

  @override
  String get periodSaved => 'महिनावारी सेभ भयो। अनुमानहरू अद्यावधिक भए।';

  @override
  String get periodDeleted => 'महिनावारी मेटियो। अनुमानहरू अद्यावधिक भए।';

  @override
  String get semPeriod => 'महिनावारी';

  @override
  String get semPredicted => 'अनुमानित महिनावारी';

  @override
  String get semFertile => 'गर्भधारण हुन सक्ने समयको अनुमान';

  @override
  String get semToday => 'आज';

  @override
  String get semLogged => 'लेखाइ छ';

  @override
  String get settingsAppearance => 'रूप';

  @override
  String get settingsPalette => 'रङ';

  @override
  String get settingsPaletteHint => 'एउटै नरम रङका हल्का र गाढा टोनहरू।';

  @override
  String get paletteDustyRose => 'धूमिल गुलाबी';

  @override
  String get palettePlum => 'प्लम';

  @override
  String get paletteLavender => 'ल्याभेन्डर';

  @override
  String get settingsName => 'तपाईंको नाम';

  @override
  String get settingsNameNone => 'राखिएको छैन। थप्न ट्याप गर्नुहोस्';

  @override
  String get settingsNameRemove => 'नाम हटाउनुहोस्';

  @override
  String get settingsTheme => 'थिम';

  @override
  String get themeSystem => 'फोनअनुसार';

  @override
  String get themeLight => 'उज्यालो';

  @override
  String get themeDark => 'अँध्यारो';

  @override
  String get settingsCycle => 'तपाईंको चक्र';

  @override
  String get settingsTypicalCycle => 'सामान्य चक्रको अवधि';

  @override
  String get settingsTypicalPeriod => 'सामान्य महिनावारीको अवधि';

  @override
  String get settingsLifeStage => 'मोड';

  @override
  String get settingsAbout => 'बारेमा';

  @override
  String get settingsPrivacy => 'गोपनीयता';

  @override
  String get settingsPrivacyBody =>
      'तपाईंले लेखेका सबै कुरा यही फोनमा इन्क्रिप्ट गरिएको डाटाबेसमा रहन्छन्। तिथिमा न खाता छ, न विज्ञापन, न ट्र्याकर, र यसले इन्टरनेटमा केही पठाउँदैन।';

  @override
  String get settingsDisclaimerTitle => 'स्वास्थ्यसम्बन्धी सूचना';

  @override
  String get settingsDisclaimerBody =>
      'तिथि जानकारी र आफ्नो हिसाब राख्नका लागि मात्र हो। यसले कुनै रोगको निदान, उपचार वा रोकथाम गर्दैन। यो गर्भनिरोधको उपाय होइन। आफ्नो स्वास्थ्यबारे योग्य स्वास्थ्यकर्मीसँग कुरा गर्नुहोस्।';

  @override
  String get symptom_irritability => 'झर्को लाग्ने';

  @override
  String get symptom_anxiety => 'चिन्ता वा तनाव';

  @override
  String get symptom_low_mood => 'मन उदास';

  @override
  String get symptom_mood_swings => 'मनस्थिति छिटो बदलिने';

  @override
  String get symptom_overwhelmed => 'अत्यधिक दबाब महसुस';

  @override
  String get symptom_poor_concentration => 'ध्यान दिन गाह्रो';

  @override
  String get symptom_pelvic_pain => 'कम्मरमुनि दुखाइ';

  @override
  String get symptom_painful_sex => 'यौनसम्पर्कमा दुखाइ';

  @override
  String get symptom_painful_bowel_movements => 'दिसा गर्दा दुखाइ';

  @override
  String get symptom_clots => 'रगतका डल्ला';

  @override
  String get symptom_vaginal_dryness => 'योनि सुख्खा';

  @override
  String get symptom_excess_hair_growth => 'बढी रौं आउने';

  @override
  String get symptom_hair_thinning => 'कपाल पातलो हुने';

  @override
  String get categoryPain => 'दुखाइ';

  @override
  String get categoryDigestion => 'पाचन र भोक';

  @override
  String get categorySkin => 'छाला र कपाल';

  @override
  String get categoryBody => 'शरीर';

  @override
  String get categoryMood => 'मन र मनस्थिति';

  @override
  String get categoryOther => 'तपाईंका आफ्नै';

  @override
  String get symptomHint =>
      'हल्का भए एक पटक, मध्यम भए फेरि, गम्भीर भए फेरि थिच्नुहोस्; हटाउन अझै एक पटक थिच्नुहोस्।';

  @override
  String get symptomAdd => 'आफ्नै थप्नुहोस्';

  @override
  String get symptomAddTitle => 'लक्षण थप्नुहोस्';

  @override
  String get symptomAddName => 'नाम';

  @override
  String get symptomAddGroup => 'समूह';

  @override
  String get symptomAddNameRequired => 'नाम लेख्नुहोस्';

  @override
  String get symptomSeverityMild => 'हल्का';

  @override
  String get symptomSeverityModerate => 'मध्यम';

  @override
  String get symptomSeveritySevere => 'गम्भीर';

  @override
  String symptomChipSemantics(String symptom, String state) {
    return '$symptom, $state';
  }

  @override
  String get symptomNotLogged => 'लेखिएको छैन';

  @override
  String get logMoreTitle => 'थप विवरण';

  @override
  String get logSleepTitle => 'निद्रा';

  @override
  String get logSleepHours => 'सुतेको घण्टा';

  @override
  String logSleepHoursValue(String hours) {
    return '$hours घण्टा';
  }

  @override
  String get logSleepQuality => 'निद्राको गुणस्तर';

  @override
  String get sleepQuality1 => 'धेरै नराम्रो';

  @override
  String get sleepQuality2 => 'नराम्रो';

  @override
  String get sleepQuality3 => 'ठीकै';

  @override
  String get sleepQuality4 => 'राम्रो';

  @override
  String get sleepQuality5 => 'धेरै राम्रो';

  @override
  String get logStressTitle => 'तनाव';

  @override
  String get logLibidoTitle => 'यौन इच्छा';

  @override
  String get level1 => 'धेरै कम';

  @override
  String get level2 => 'कम';

  @override
  String get level3 => 'मध्यम';

  @override
  String get level4 => 'बढी';

  @override
  String get level5 => 'धेरै बढी';

  @override
  String get logDischargeTitle => 'योनिस्राव';

  @override
  String get dischargeNone => 'छैन';

  @override
  String get dischargeDry => 'सुख्खा';

  @override
  String get dischargeSticky => 'टाँसिने';

  @override
  String get dischargeCreamy => 'क्रिमजस्तो';

  @override
  String get dischargeWatery => 'पानीजस्तो';

  @override
  String get dischargeEggWhite => 'अण्डाको सेतोजस्तो';

  @override
  String get dischargeUnusual => 'असामान्य रंग वा गन्ध';

  @override
  String get logBbtTitle => 'बिहानको शरीरको तापक्रम';

  @override
  String get logBbtHint => 'बिहान उठ्नुअघि सबैभन्दा पहिले नापिएको';

  @override
  String logBbtInvalid(String min, String max) {
    return '$min देखि $max सम्मको तापक्रम लेख्नुहोस्';
  }

  @override
  String get logBbtClear => 'तापक्रम हटाउनुहोस्';

  @override
  String get logOvulationTestTitle => 'डिम्बक्षरण परीक्षण';

  @override
  String get ovulationNegative => 'नेगेटिभ';

  @override
  String get ovulationPositive => 'पोजिटिभ';

  @override
  String get ovulationPeak => 'उच्चतम';

  @override
  String get logProductsTitle => 'महिनावारीका सामग्री';

  @override
  String get productPad => 'प्याड';

  @override
  String get productTampon => 'ट्याम्पोन';

  @override
  String get productCup => 'कप';

  @override
  String get productDisc => 'डिस्क';

  @override
  String get productPeriodUnderwear => 'महिनावारी कट्टु';

  @override
  String get productLiner => 'लाइनर';

  @override
  String get settingsTemperature => 'तापक्रमको एकाइ';

  @override
  String get unitCelsius => '°C';

  @override
  String get unitFahrenheit => '°F';

  @override
  String get settingsWeight => 'तौल ट्र्याक गर्नुहोस्';

  @override
  String get settingsWeightHint =>
      'ऐच्छिक, र तपाईंले नखोलेसम्म बन्द रहन्छ। तपाईंको तौल यही फोनमा रहन्छ।';

  @override
  String get settingsWeightUnit => 'तौलको एकाइ';

  @override
  String get settingsWeightOpen => 'तौलको लग र प्रवृत्ति';

  @override
  String get unitKg => 'केजी';

  @override
  String get unitLb => 'पाउन्ड';

  @override
  String get weightTitle => 'तौल';

  @override
  String get weightIntro =>
      'समयसँगै तपाईंका आफ्नै अङ्क मात्र। BMI छैन, तपाईंले नराखेसम्म कुनै लक्ष्य छैन।';

  @override
  String get weightOff =>
      'तौल ट्र्याकिङ बन्द छ। तौल लग गर्न र चक्रभरि यो कसरी बदलिन्छ हेर्न खोल्नुहोस्।';

  @override
  String get weightTurnOn => 'तौल ट्र्याकिङ खोल्नुहोस्';

  @override
  String get weightEmpty =>
      'अहिलेसम्म कुनै तौल लग गरिएको छैन। जहिले मन लाग्छ थप्नुहोस्; हरेक दिन तौलिनु पर्दैन।';

  @override
  String get weightAdd => 'तौल थप्नुहोस्';

  @override
  String get weightEdit => 'तौल सम्पादन गर्नुहोस्';

  @override
  String get weightField => 'तौल';

  @override
  String weightInvalid(String min, String max) {
    return '$min देखि $max सम्मको तौल लेख्नुहोस्';
  }

  @override
  String weightDateLabel(String date) {
    return 'मिति: $date';
  }

  @override
  String get weightReplaceNote =>
      'यो दिनको तौल पहिले नै छ। सेभ गर्दा त्यो बदलिन्छ।';

  @override
  String get weightDelete => 'तौल मेटाउनुहोस्';

  @override
  String get weightDeleted => 'तौल मेटाइयो';

  @override
  String get weightLatest => 'पछिल्लो';

  @override
  String weightLatestOn(String date) {
    return '$date मा';
  }

  @override
  String get weightChanges => 'परिवर्तन';

  @override
  String weightChangeOver(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'पछिल्ला $days दिन',
      one: 'पछिल्लो दिन',
    );
    return '$_temp0';
  }

  @override
  String weightSinceStart(String date) {
    return 'पहिलो तौलदेखि ($date)';
  }

  @override
  String get weightNoChange => 'अझै पर्याप्त तौल छैन';

  @override
  String get weightTrend => 'प्रवृत्ति';

  @override
  String weightChartLabel(
    int count,
    String from,
    String to,
    String low,
    String high,
  ) {
    return 'तौलको चार्ट: $from देखि $to सम्म $count वटा तौल। सबैभन्दा कम $low, सबैभन्दा बढी $high।';
  }

  @override
  String get weightWaterNote =>
      'महिनावारीअघिका दिनमा तौल अलिकति बढ्नु सामान्य हो, प्रायः शरीरले पानी रोक्ने भएकाले। महिनावारी सुरु भएपछि यो प्रायः घट्छ।';

  @override
  String get weightSharpNote =>
      'करिब एक महिनामा तपाईंको तौल ५% भन्दा बढी बदलिएको छ। यो अपेक्षित थिएन भने डाक्टरलाई भन्नु राम्रो हुन सक्छ।';

  @override
  String get weightPatternTitle => 'तौल र तपाईंको चक्र';

  @override
  String weightPatternRises(String amount, int count, int total) {
    return 'महिनावारीअघिको हप्तामा तपाईंको तौल प्रायः अलिकति बढी हुन्छ: त्यसपछिका दिनभन्दा करिब $amount बढी, $total मध्ये $count चक्रमा।';
  }

  @override
  String get weightPatternNone =>
      'अहिलेसम्म तपाईंको तौल र चक्रबीच स्पष्ट सम्बन्ध देखिएको छैन।';

  @override
  String get weightPatternWhy =>
      'यसरी हेरिन्छ: हरेक पूरा चक्रमा, महिनावारीअघिका ७ दिनको औसतलाई महिनावारी र ओभुलेसनबीचका दिनसँग तुलना गरिन्छ।';

  @override
  String weightNeedsCycles(int have, int need) {
    return '$need वटा पूरा चक्रमा महिनावारीअघि र पछि तौल चाहिन्छ; अहिलेसम्म $have वटा छन्।';
  }

  @override
  String get weightSamePhase => 'उही चरण, हालका चक्र';

  @override
  String get weightSamePhaseHint =>
      'हरेक चरणको औसत तौल, ताकि उस्तै समयसँग तुलना गर्न सकियोस्।';

  @override
  String weightSamePhaseCycle(String date) {
    return '$date देखिको चक्र';
  }

  @override
  String get weightGoal => 'लक्ष्य';

  @override
  String get weightGoalNone => 'कुनै लक्ष्य राखिएको छैन। लक्ष्य ऐच्छिक हो।';

  @override
  String weightGoalValue(String goal) {
    return 'लक्ष्य: $goal';
  }

  @override
  String weightGoalToGo(String amount) {
    return '$amount बाँकी';
  }

  @override
  String get weightGoalReached => 'पुगियो';

  @override
  String get weightGoalSet => 'लक्ष्य राख्नुहोस्';

  @override
  String get weightGoalChange => 'लक्ष्य बदल्नुहोस्';

  @override
  String get weightGoalRemove => 'लक्ष्य हटाउनुहोस्';

  @override
  String get weightEntries => 'प्रविष्टिहरू';

  @override
  String get weightInsightCard => 'तौल';

  @override
  String weightInsightLatest(String value) {
    return 'पछिल्लो: $value';
  }

  @override
  String get weightInsightNone => 'अहिलेसम्म कुनै तौल लग गरिएको छैन';

  @override
  String get logWeightTitle => 'तौल';

  @override
  String get logWeightHint => 'ऐच्छिक। हटाउन फिल्ड खाली गर्नुहोस्।';

  @override
  String get reportIncludeWeight => 'तौल समावेश गर्नुहोस्';

  @override
  String get reportIncludeWeightHint =>
      'यस अवधिका तपाईंका तौल सारांशमा थप्छ। तपाईंले नरोजेसम्म बन्द रहन्छ।';

  @override
  String get settingsConditions => 'स्वास्थ्य अवस्था';

  @override
  String get settingsConditionsHint =>
      'ऐच्छिक। तिथिले कुन टिप्पणी र सीमा प्रयोग गर्छ भन्ने बदल्छ, जस्तै चक्र कति लामो भएपछि ढिला भनिन्छ। तपाईंका लेखाइ कहिल्यै बदलिँदैनन्।';

  @override
  String get conditionPcos => 'PCOS';

  @override
  String get conditionEndometriosis => 'एन्डोमेट्रियोसिस';

  @override
  String get conditionFibroids => 'फाइब्रोइड';

  @override
  String get conditionPerimenopause => 'रजोनिवृत्तिको सुरुवात';

  @override
  String get conditionMenopause => 'रजोनिवृत्ति';

  @override
  String get noticeTitle => 'थाहा पाउनु राम्रो';

  @override
  String get noticeUrgentTitle => 'कृपया यो जाँच गर्नुहोस्';

  @override
  String get noticeNotDiagnosis => 'यो निदान होइन।';

  @override
  String noticeLongPeriod(int days) {
    return 'तपाईंको पछिल्लो महिनावारी $days दिनसम्म चल्यो। एक हप्ताभन्दा बढी रक्तस्राव भएमा डाक्टरलाई भन्नु राम्रो हुन्छ।';
  }

  @override
  String noticeVeryHeavyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'यो महिनावारीमा तपाईंले $count दिन धेरै नै रक्तस्राव लेख्नुभयो।',
      one: 'यो महिनावारीमा तपाईंले 1 दिन धेरै नै रक्तस्राव लेख्नुभयो।',
    );
    return '$_temp0 धेरै नै रक्तस्राव भएमा डाक्टरलाई भन्नु राम्रो हुन्छ।';
  }

  @override
  String noticeManyProducts(int count) {
    return 'तपाईंले एकै दिनमा $count वटा महिनावारी सामग्री लेख्नुभयो। हरेक एक-दुई घण्टामा सामग्री भिजिरहेको छ भने डाक्टरसँग कुरा गर्नुहोस्।';
  }

  @override
  String noticeSeverePain(int count) {
    return 'यो चक्रमा तपाईंले $count दिन गम्भीर दुखाइ लेख्नुभयो। दैनिक जीवनमा बाधा पुर्‍याउने दुखाइबारे डाक्टरसँग कुरा गर्नु राम्रो हुन्छ।';
  }

  @override
  String noticeCyclesShort(int days) {
    return 'तपाईंका पछिल्ला तीनमध्ये दुई चक्र $days दिनभन्दा छोटा थिए। यो कुरा डाक्टरलाई भन्ने विचार गर्नुहोस्।';
  }

  @override
  String noticeCyclesLong(int days) {
    return 'तपाईंका पछिल्ला तीनमध्ये दुई चक्र $days दिनभन्दा लामा थिए। यो कुरा डाक्टरलाई भन्ने विचार गर्नुहोस्।';
  }

  @override
  String noticeNoPeriod(int days) {
    return 'तपाईंको पछिल्लो महिनावारी सुरु भएको $days दिन भयो। गर्भवती हुन सक्नुहुन्छ भने परीक्षणले थाहा दिन्छ; नत्र डाक्टरसँग कुरा गर्ने विचार गर्नुहोस्।';
  }

  @override
  String noticeMenopauseMilestone(int days) {
    return 'तपाईंको पछिल्लो महिनावारी भएको $days दिन भयो। बाह्र महिनासम्म महिनावारी नभएपछि प्रायः रजोनिवृत्ति भएको मानिन्छ। डाक्टरले यसबारे तपाईंसँग कुरा गर्न सक्छन्।';
  }

  @override
  String get noticeBleedingInPregnancy =>
      'तपाईंले रक्तस्राव लेख्नुभयो। गर्भावस्थामा रक्तस्राव भए सधैं जाँच गराउनुपर्छ: कृपया आफ्नो मिडवाइफ वा डाक्टरलाई सम्पर्क गर्नुहोस्।';

  @override
  String get noticeBleedingAfterMenopause =>
      'तपाईंले रक्तस्राव लेख्नुभयो। रजोनिवृत्तिपछि रक्तस्राव भए सधैं डाक्टरलाई जाँच गराउनुपर्छ।';

  @override
  String noticeTtcCheckIn(int months) {
    return 'तपाईंले करिब $months महिनादेखि प्रयास गरिरहनुभएको छ। धेरैले 12 महिना प्रयासपछि, वा 35 वर्ष वा माथिका भए 6 महिनापछि डाक्टरसँग कुरा गर्छन्।';
  }

  @override
  String get pmsTitle => 'महिनावारीअघि';

  @override
  String pmsPattern(int count, int total) {
    return 'तपाईंका पछिल्ला $total चक्रमध्ये $count मा, महिनावारीअघिको हप्तामा लक्षण देखिए र महिनावारीपछि कम भए।';
  }

  @override
  String pmsPmddPattern(int count, int total) {
    return 'तपाईंका पछिल्ला $total चक्रमध्ये $count मा, महिनावारीअघिको हप्तामा मनस्थितिका कडा लक्षण देखिए र महिनावारीपछि कम भए। यो ढाँचा PMDD जस्तै हुन सक्छ। दैनिक जीवनमा असर परेमा डाक्टरले मद्दत गर्न सक्छन्; PMDD को निदान डाक्टरले मात्र गर्न सक्छन्।';
  }

  @override
  String pmsTopSymptoms(String symptoms) {
    return 'सबैभन्दा धेरै: $symptoms';
  }

  @override
  String get pmsHowMeasured =>
      'हरेक महिनावारीअघिका 7 दिनलाई चक्रको दिन 4 देखि 10 सँग तुलना गर्छ।';

  @override
  String pregnancyWeek(int week) {
    return 'गर्भावस्थाको हप्ता $week';
  }

  @override
  String pregnancyDue(String date) {
    return 'अनुमानित सुत्केरी मिति: $date';
  }

  @override
  String get pregnancyHint =>
      'पछिल्लो महिनावारी सुरु भएको दिनदेखि गनिएको। मिडवाइफ वा डाक्टरले दिएको मिति नै मान्य हुन्छ।';

  @override
  String postpartumWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'जन्मेको $weeks हप्ता',
      one: 'जन्मेको 1 हप्ता',
      zero: 'जन्मेको एक हप्ता नपुगेको',
    );
    return '$_temp0';
  }

  @override
  String get postpartumHint =>
      'बच्चा जन्मेपछि केही हप्तासम्म रक्तस्राव हुनु सामान्य हो। एक घण्टा वा कममै प्याड भिजेमा तुरुन्त डाक्टरलाई सम्पर्क गर्नुहोस्।';

  @override
  String get medsTitle => 'औषधि र गर्भनिरोध';

  @override
  String get medsSettingsHint => 'चक्की, प्याच, रिङ, सुई र पूरक';

  @override
  String get medsEmpty =>
      'अहिलेसम्म केही थपिएको छैन। मात्रा ट्र्याक गर्न चक्की, प्याच, रिङ, सुई वा पूरक थप्नुहोस्।';

  @override
  String get medsAdd => 'थप्नुहोस्';

  @override
  String get medsAddTitle => 'औषधि थप्नुहोस्';

  @override
  String get medsEditTitle => 'औषधि बदल्नुहोस्';

  @override
  String get medsName => 'नाम';

  @override
  String get medsNameRequired => 'नाम लेख्नुहोस्';

  @override
  String get medsKind => 'प्रकार';

  @override
  String get medKindPill => 'चक्की';

  @override
  String get medKindPatch => 'प्याच';

  @override
  String get medKindRing => 'रिङ';

  @override
  String get medKindInjection => 'सुई';

  @override
  String get medKindSupplement => 'पूरक';

  @override
  String get medKindOther => 'अन्य';

  @override
  String get medsSchedule => 'तालिका';

  @override
  String get scheduleDaily => 'हरेक दिन';

  @override
  String scheduleCyclic(int active, int pause) {
    return '$active दिन लिने, $pause दिन बिराम';
  }

  @override
  String scheduleEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'हरेक $days दिनमा',
      one: 'हरेक दिन',
    );
    return '$_temp0';
  }

  @override
  String get scheduleAsNeeded => 'आवश्यक पर्दा';

  @override
  String medsTime(String time) {
    return 'समय: $time';
  }

  @override
  String get medsInterval => 'कति दिनमा एक पटक';

  @override
  String get medsActiveDays => 'लिने दिन';

  @override
  String get medsBreakDays => 'बिरामका दिन';

  @override
  String medsStarts(String date) {
    return 'सुरु: $date';
  }

  @override
  String get medsToday => 'आज';

  @override
  String get medsNothingDue => 'आज केही लिनु छैन।';

  @override
  String get medsTaken => 'लिइयो';

  @override
  String get medsSkipped => 'छुट्यो';

  @override
  String get medsUndo => 'फिर्ता';

  @override
  String get medsStop => 'ट्र्याक गर्न बन्द गर्नुहोस्';

  @override
  String get medsStopped => 'बन्द गरिएको';

  @override
  String get medsAllTitle => 'सबै औषधि';

  @override
  String medsDoseSemantics(String name, String state) {
    return '$name: $state';
  }

  @override
  String get medsNotMarked => 'अझै चिनो लगाइएको छैन';

  @override
  String noticeCyclesVary(int days) {
    return 'तपाईंका हालका चक्रमा $days दिनसम्मको फरक देखियो। यति धेरै फरक पर्ने चक्रबारे डाक्टरलाई भन्नु राम्रो हुन्छ।';
  }

  @override
  String get navPlanner => 'योजना';

  @override
  String get navInsights => 'जानकारी';

  @override
  String get notifChannelName => 'रिमाइन्डर';

  @override
  String get notifChannelDescription =>
      'तपाईंले तिथिमा राखेका महिनावारी, गर्भधारण हुन सक्ने समय, औषधि र सामग्रीका रिमाइन्डर।';

  @override
  String get notifDiscreetTitle => 'तिथि';

  @override
  String get notifDiscreetBody => 'तपाईंलाई एउटा रिमाइन्डर छ।';

  @override
  String get notifPeriodTitle => 'महिनावारी नजिकिँदै';

  @override
  String notifPeriodBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'तपाईंको महिनावारी करिब $days दिनमा सुरु हुन सक्छ।',
      one: 'तपाईंको महिनावारी भोलि सुरु हुन सक्छ।',
      zero: 'तपाईंको महिनावारी आज सुरु हुन सक्छ।',
    );
    return '$_temp0';
  }

  @override
  String get notifFertileTitle => 'गर्भधारण हुन सक्ने समय';

  @override
  String notifFertileBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'तपाईंको अनुमानित गर्भधारण हुन सक्ने समय $days दिनमा सुरु हुन्छ।',
      one: 'तपाईंको अनुमानित गर्भधारण हुन सक्ने समय भोलि सुरु हुन्छ।',
      zero: 'तपाईंको अनुमानित गर्भधारण हुन सक्ने समय आज सुरु हुन्छ।',
    );
    return '$_temp0 यो अनुमान मात्र हो, गर्भनिरोधको उपाय होइन।';
  }

  @override
  String notifMedicationTitle(String name) {
    return '$name लिने समय';
  }

  @override
  String get notifMedicationBody => 'लिइयो भनेर चिनो लगाउन तिथि खोल्नुहोस्।';

  @override
  String get notifProductTitle => 'महिनावारी सामग्री जाँच्ने समय';

  @override
  String notifProductBody(int hours) {
    return 'करिब $hours घण्टा भयो। नियमित फेर्दा जलन र संक्रमणबाट बच्न मद्दत हुन्छ।';
  }

  @override
  String get notifLateTitle => 'के महिनावारी सुरु भयो?';

  @override
  String get notifLateBody =>
      'लेख्न ट्याप गर्नुहोस्, वा अहिलेसम्म सुरु नभएको Tithi लाई बताउनुहोस्।';

  @override
  String get notifTestTitle => 'परीक्षण रिमाइन्डर';

  @override
  String get notifTestBody => 'तिथिका रिमाइन्डर यस्ता देखिन्छन्।';

  @override
  String get remindersTitle => 'रिमाइन्डर';

  @override
  String get remindersIntro =>
      'तपाईंले नखोलेसम्म रिमाइन्डर बन्द रहन्छन्। यिनको हिसाब तपाईंको फोनमै हुन्छ; कतै केही पठाइँदैन।';

  @override
  String get reminderPeriod => 'महिनावारी';

  @override
  String get reminderPeriodHint => 'अर्को अनुमानित महिनावारीअघि';

  @override
  String get reminderFertile => 'गर्भधारण हुन सक्ने समय';

  @override
  String get reminderFertileHint =>
      'अनुमानित गर्भधारण हुन सक्ने समयअघि। गर्भनिरोधको उपाय होइन।';

  @override
  String get reminderMedication => 'औषधि';

  @override
  String get reminderMedicationHint =>
      'हरेक औषधिको आफ्नै समयमा, औषधि भागमा राखिएअनुसार';

  @override
  String get reminderProduct => 'सामग्री फेर्ने';

  @override
  String get reminderProductHint =>
      'आज प्याड, ट्याम्पोन, कप वा अन्य सामग्री लेखेको केही घण्टापछि';

  @override
  String get reminderLate => 'के महिनावारी सुरु भयो?';

  @override
  String get reminderLateHint =>
      'महिनावारी ढिला भएजस्तो लागे दिनमा एक पटक। लेख्नेबित्तिकै रोकिन्छ।';

  @override
  String get reminderTime => 'समय';

  @override
  String reminderDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन अघि',
      one: '1 दिन अघि',
      zero: 'सोही दिन',
    );
    return '$_temp0';
  }

  @override
  String reminderAfterHours(int hours) {
    return '$hours घण्टापछि';
  }

  @override
  String get reminderPermissionDenied =>
      'तिथिका लागि सूचना बन्द छन्। रिमाइन्डर पाउन फोनको सेटिङमा गएर खोल्नुहोस्।';

  @override
  String get reminderSyncError =>
      'रिमाइन्डर राख्न सकिएन। अर्को पटक खोल्दा तिथिले फेरि प्रयास गर्नेछ।';

  @override
  String get reminderNotPredicting =>
      'तिथिले महिनावारीको अनुमान नगरेको बेला (जस्तै गर्भावस्था वा रजोनिवृत्ति मोडमा) महिनावारी र गर्भधारण हुन सक्ने समयका रिमाइन्डर रोकिन्छन्।';

  @override
  String get reminderExactTitle => 'औषधिको ठ्याक्कै समय';

  @override
  String get reminderExactBody =>
      'ब्याट्री बचाउन एन्ड्रोइडले रिमाइन्डर केही मिनेट ढिला दिन सक्छ। औषधिका रिमाइन्डर समयमै आउन ठ्याक्कै समयको अलार्मलाई अनुमति दिनुहोस्।';

  @override
  String get reminderExactAllow => 'अनुमति दिनुहोस्';

  @override
  String get reminderTest => 'परीक्षण रिमाइन्डर पठाउनुहोस्';

  @override
  String get reminderTestSent => 'परीक्षण रिमाइन्डर पठाइयो।';

  @override
  String get reminderBatteryTitle => 'रिमाइन्डर आएनन् भने';

  @override
  String get reminderBatteryBody =>
      'केही फोनले ब्याट्री बचाउन पृष्ठभूमिका एप रोक्छन्। रिमाइन्डर ढिला वा नआएमा फोनको सेटिङमा तिथिको ब्याट्री प्रयोग Unrestricted मा राख्नुहोस्।';

  @override
  String get settingsRemindersHint =>
      'महिनावारी, गर्भधारण हुन सक्ने समय, औषधि, सामग्री';

  @override
  String get settingsDiscreet => 'गोप्य मोड';

  @override
  String get settingsHaptics => 'हल्का कम्पन';

  @override
  String get settingsHapticsHint =>
      'लग सेभ गर्दा, महिनावारी थप्दा वा स्विच फेर्दा हल्का ट्याप।';

  @override
  String get settingsDiscreetHint =>
      'सूचना र होम-स्क्रिन विजेटमा महिनावारी, चक्र वा औषधिको नाम कहिल्यै देखिँदैन।';

  @override
  String get insightsTitle => 'जानकारी';

  @override
  String get insightsIntro =>
      'तपाईंकै लेखाइबाट निस्केका ढाँचा। हरेकले कति पक्का छ र कति डाटा प्रयोग गर्छ देखाउँछ।';

  @override
  String get insightsCycles => 'तपाईंका चक्र';

  @override
  String insightsCycleAverage(int days) {
    return 'औसत चक्र: $days दिन';
  }

  @override
  String insightsCycleRange(int shortest, int longest) {
    return 'सबैभन्दा छोटो $shortest दिन, सबैभन्दा लामो $longest दिन';
  }

  @override
  String insightsPeriodAverage(int days) {
    return 'औसत महिनावारी: $days दिन';
  }

  @override
  String get insightsCyclesSteady => 'तपाईंका चक्रको अवधि प्रायः स्थिर छ।';

  @override
  String insightsCyclesVary(int days) {
    return 'तपाईंका चक्रको अवधिमा $days दिनसम्मको फरक छ। केही फरक सामान्य हो; प्रायः 7 देखि 9 दिनभन्दा बढी फरक पर्ने चक्रबारे डाक्टरलाई भन्नु राम्रो हुन्छ।';
  }

  @override
  String insightsBasedOnCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चक्रमा आधारित',
      one: '1 चक्रमा आधारित',
    );
    return '$_temp0';
  }

  @override
  String insightsBasedOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'लेखिएका $count दिनमा आधारित',
      one: 'लेखिएको 1 दिनमा आधारित',
    );
    return '$_temp0';
  }

  @override
  String insightsNeedsCycles(int have, int need) {
    return '$need वटा पूरा चक्र चाहिन्छ; अहिलेसम्म $have वटा छन्। महिनावारी लेखिरहनुहोस्।';
  }

  @override
  String insightsNeedsDays(int have, int need) {
    return 'कम्तीमा 2 पूरा चक्रमा लेखिएका $need दिन चाहिन्छ; अहिलेसम्म $have दिन छन्।';
  }

  @override
  String get insightsSymptomTiming => 'लक्षणको समय';

  @override
  String insightsSymptomInPhase(
    String symptom,
    String phase,
    int count,
    int total,
  ) {
    return '$symptom: प्रायः $phase मा ($total मध्ये $count चक्र)';
  }

  @override
  String get insightsNoSymptomTiming =>
      'अहिलेसम्म कुनै लक्षणले तपाईंको चक्र स्पष्ट रूपमा पछ्याउँदैन।';

  @override
  String get insightsMood => 'चक्रभरि मनस्थिति';

  @override
  String get insightsEnergy => 'चक्रभरि ऊर्जा';

  @override
  String insightsLowHigh(String lowest, String highest) {
    return 'प्रायः $lowest मा सबैभन्दा कम र $highest मा सबैभन्दा बढी।';
  }

  @override
  String get insightsSteady => 'चक्रभरि प्रायः स्थिर।';

  @override
  String insightsPhaseAverage(String phase, String value) {
    return '$phase: 5 मा $value';
  }

  @override
  String get insightsNoPms =>
      'तपाईंको लेखाइमा महिनावारीअघिको हप्तामा लक्षणको कुनै स्पष्ट ढाँचा देखिँदैन।';

  @override
  String get insightsHowMeasured =>
      'यसरी काम गर्छ: पुराना चक्रका चरण तपाईंले लेखेका महिनावारी सुरु मितिबाट अनुमान गरिन्छ, डिम्बक्षरण अर्को महिनावारीभन्दा करिब 14 दिनअघि मानेर। पूरा भएका चक्र मात्र प्रयोग हुन्छन्।';

  @override
  String get plannerTitle => 'योजना';

  @override
  String get plannerAdd => 'योजना थप्नुहोस्';

  @override
  String get plannerEdit => 'योजना बदल्नुहोस्';

  @override
  String get plannerWhat => 'के';

  @override
  String get plannerTitleRequired => 'योजनाको नाम दिनुहोस्।';

  @override
  String get plannerDay => 'दिन';

  @override
  String get planNotePeriod => 'त्यतिबेला तपाईंको महिनावारी सुरु हुन सक्छ।';

  @override
  String get planNoteFertile =>
      'यो तपाईंको अनुमानित गर्भधारण हुन सक्ने समयमा पर्न सक्छ। यो गर्भनिरोधको उपाय होइन।';

  @override
  String get planNoteRough => 'यो मोटामोटी अनुमान हो।';

  @override
  String get plannerNotes => 'टिपोट (ऐच्छिक)';

  @override
  String get plannerSave => 'सेभ गर्नुहोस्';

  @override
  String get plannerDelete => 'योजना मेटाउनुहोस्';

  @override
  String get plannerEmptyTitle => 'अहिलेसम्म कुनै योजना छैन';

  @override
  String get plannerEmptyBody =>
      'योजना थप्नुहोस् थिच्नुहोस्। दिन छान्दा, तिथिले तपाईंको योजनालाई प्रायः मिल्ने दिनहरू सुझाउन सक्छ।';

  @override
  String get plannerGoodDays => 'यसका लागि प्रायः उपयुक्त दिन';

  @override
  String get planCategoryWorkout => 'व्यायाम';

  @override
  String get planCategoryWork => 'काम';

  @override
  String get planCategorySocial => 'भेटघाट';

  @override
  String get planCategorySelfCare => 'आफ्नो हेरचाह';

  @override
  String get planCategoryTravel => 'यात्रा';

  @override
  String get planCategoryOther => 'अन्य';

  @override
  String get planWhyWorkout =>
      'फलिकुलर र डिम्बक्षरण चरणमा प्रायः ऊर्जा बढी हुन्छ।';

  @override
  String get planWhyWork =>
      'फलिकुलर र डिम्बक्षरण चरणमा प्रायः ध्यान र ऊर्जा बढी हुन्छ।';

  @override
  String get planWhySocial =>
      'धेरैलाई डिम्बक्षरणको वरिपरि सबैभन्दा बढी मिलनसार महसुस हुन्छ।';

  @override
  String get planWhySelfCare =>
      'महिनावारीको वरिपरि र लुटियल चरणको अन्ततिर आरामले प्रायः सबैभन्दा मद्दत गर्छ।';

  @override
  String get planWhyTravel => 'अनुमानित महिनावारीबाहिरका दिन।';

  @override
  String get planWhyPersonal => 'तपाईंकै ऊर्जाको लेखाइमा आधारित।';

  @override
  String get widgetFallback => 'आज लेख्न तिथि खोल्नुहोस्';

  @override
  String widgetCycleDay(int day) {
    return 'चक्रको दिन $day';
  }

  @override
  String widgetDiscreetDay(int day) {
    return 'दिन $day';
  }

  @override
  String widgetPhaseLine(String phase, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$phase · करिब $days दिनमा महिनावारी',
      one: '$phase · महिनावारी भोलि सुरु हुन सक्छ',
      zero: '$phase · महिनावारी आज सुरु हुन सक्छ',
    );
    return '$_temp0';
  }

  @override
  String widgetPeriodLine(int day) {
    return 'महिनावारी · दिन $day';
  }

  @override
  String get widgetPeriodExpected => 'महिनावारी अपेक्षित';

  @override
  String whyPersonal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'तपाईंका पछिल्ला $count चक्रबाट गरिएको व्यक्तिगत अनुमान।',
      one: 'तपाईंको पछिल्लो चक्रबाट गरिएको व्यक्तिगत अनुमान।',
    );
    return '$_temp0';
  }

  @override
  String get whyPersonalSignal =>
      'यसले यो चक्रमा तपाईंले लेखेको डिम्बक्षरणको संकेत पनि प्रयोग गर्छ।';

  @override
  String get mlModelTitle => 'अर्को महिनावारीको अनुमान कसरी हुन्छ';

  @override
  String mlModelPersonal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'तपाईंका पछिल्ला $count चक्रबाट तपाईंकै फोनमा निकालिएको व्यक्तिगत अनुमान।',
      one: 'तपाईंको पछिल्लो चक्रबाट तपाईंकै फोनमा निकालिएको व्यक्तिगत अनुमान।',
    );
    return '$_temp0';
  }

  @override
  String get mlModelSignal =>
      'यसले यो चक्रमा तपाईंले लेखेको डिम्बक्षरण परीक्षण वा तापक्रमको वृद्धि पनि प्रयोग गर्छ।';

  @override
  String mlModelLuteal(int days) {
    return 'तपाईंको पुरानो लेखाइअनुसार, तपाईंको महिनावारी प्रायः डिम्बक्षरणको करिब $days दिनपछि सुरु हुन्छ।';
  }

  @override
  String get mlModelColdStart =>
      'सामान्य अनुमान: 3 चक्र लेखेपछि व्यक्तिगत मोडेल सुरु हुन्छ।';

  @override
  String get mlModelUnsure =>
      'सामान्य अनुमान: तपाईंका हालका चक्र धेरै फरक भएकाले व्यक्तिगत मोडेल पक्का हुन सक्दैन, त्यसैले तिथिले हालका चक्रको औसत प्रयोग गर्छ।';

  @override
  String get mlModelStandard =>
      'सामान्य अनुमान: तपाईंका हालका चक्रको भारित औसत।';

  @override
  String get mlModelPaused => 'तपाईंको हालको मोडमा अनुमान रोकिएको छ।';

  @override
  String get mlModelNoData => 'अनुमान पाउन महिनावारी सुरु भएको दिन लेख्नुहोस्।';

  @override
  String get mlModelHow =>
      'दुवै अनुमान तपाईंको फोनमा मात्र चल्छन्। व्यक्तिगत मोडेल पर्याप्त पक्का भएमा मात्र प्रयोग हुन्छ; नत्र सामान्य अनुमान देखाइन्छ।';

  @override
  String get mlUnusualTitle => 'तपाईंका लागि असामान्य';

  @override
  String get mlUnusualNone =>
      'तपाईंको पछिल्लो चक्र र महिनावारी सामान्य दायराभित्रै थिए।';

  @override
  String mlUnusualCycle(int days, String usual) {
    return 'तपाईंको पछिल्लो चक्र $days दिनको थियो। तपाईंका चक्र प्रायः $usual दिनका हुन्छन्।';
  }

  @override
  String mlUnusualPeriod(int days, String usual) {
    return 'तपाईंको पछिल्लो महिनावारी $days दिन चल्यो। प्रायः $usual दिन चल्छ।';
  }

  @override
  String mlUnusualHeavy(int days, String usual) {
    return 'पछिल्लो महिनावारीमा तपाईंले $days दिन धेरै रक्तस्राव लेख्नुभयो। प्रायः $usual लेख्नुहुन्छ।';
  }

  @override
  String mlRange(int low, int high) {
    return '$low देखि $high';
  }

  @override
  String get mlUnusualAdvice =>
      'एउटा असामान्य चक्र प्रायः चिन्ताको विषय हुँदैन। बारम्बार भएमा वा अस्वस्थ महसुस भएमा डाक्टरसँग कुरा गर्ने विचार गर्नुहोस्।';

  @override
  String get mlLeadsTitle => 'लक्षण कहिले सुरु हुन्छन्';

  @override
  String mlLeadDays(String symptom, int days, int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '1 दिन',
    );
    return '$symptom प्रायः महिनावारीभन्दा करिब $_temp0 अघि सुरु हुन्छ ($total मध्ये $count चक्र)।';
  }

  @override
  String get mlLeadsNone =>
      'अहिलेसम्म कुनै लक्षण महिनावारीअघि एकै समयमा सुरु भएको स्पष्ट देखिँदैन।';

  @override
  String get mlLinksTitle => 'तपाईंको लेखाइमा सम्बन्ध';

  @override
  String get mlLinkSleepMoodUp =>
      'धेरै सुतेपछिका दिनमा तपाईंको मनस्थिति प्रायः राम्रो हुन्छ।';

  @override
  String get mlLinkSleepMoodDown =>
      'धेरै सुतेपछिका दिनमा तपाईंको मनस्थिति प्रायः कम हुन्छ।';

  @override
  String get mlLinkSleepEnergyUp =>
      'धेरै सुतेपछिका दिनमा तपाईंको ऊर्जा प्रायः बढी हुन्छ।';

  @override
  String get mlLinkSleepEnergyDown =>
      'धेरै सुतेपछिका दिनमा तपाईंको ऊर्जा प्रायः कम हुन्छ।';

  @override
  String get mlLinkStressMoodDown =>
      'बढी तनावका दिनमा तपाईंको मनस्थिति प्रायः कम हुन्छ।';

  @override
  String get mlLinkStressMoodUp =>
      'बढी तनावका दिनमा तपाईंको मनस्थिति प्रायः बढी हुन्छ।';

  @override
  String get mlLinkStrong => 'बलियो सम्बन्ध';

  @override
  String get mlLinkModerate => 'मध्यम सम्बन्ध';

  @override
  String mlLinkDays(String label, int days) {
    return '$label · $days दिन';
  }

  @override
  String get mlLinksNone =>
      'निद्रा, तनाव, मनस्थिति र ऊर्जाबीच अहिलेसम्म स्पष्ट सम्बन्ध देखिँदैन।';

  @override
  String mlLinksNeeds(int have, int need) {
    return 'मनस्थिति वा ऊर्जासँगै निद्रा वा तनाव लेखिएका $need दिन चाहिन्छ; अहिलेसम्म $have दिन छन्।';
  }

  @override
  String get mlLinksCaution =>
      'सम्बन्ध हुनुको अर्थ एउटाले अर्कोलाई निम्त्याउँछ भन्ने प्रमाण होइन।';

  @override
  String get mlForecastTitle => 'मनस्थिति र ऊर्जाको पूर्वानुमान';

  @override
  String get mlMetricMood => 'मनस्थिति';

  @override
  String get mlMetricEnergy => 'ऊर्जा';

  @override
  String mlForecastGood(String metric, String dates) {
    return '$metric: $dates मा सामान्यभन्दा राम्रो हुन सक्छ';
  }

  @override
  String mlForecastLow(String metric, String dates) {
    return '$metric: $dates मा सामान्यभन्दा कम हुन सक्छ';
  }

  @override
  String mlForecastSteady(String metric) {
    return '$metric: अर्को 2 हप्तामा खास उतारचढाव अपेक्षित छैन।';
  }

  @override
  String mlForecastAccuracy(int percent) {
    return 'तपाईंका पुराना चक्रमा जाँचिएको: औसत मात्र प्रयोग गर्नुभन्दा $percent% नजिक।';
  }

  @override
  String mlForecastNeeds(String metric, int have) {
    return '$metric: पूर्वानुमानका लागि अझै पुगेको छैन। कम्तीमा 3 पूरा चक्रमा 20 लेखाइ चाहिन्छ, र यसले तपाईंका पुराना दिन औसतभन्दा राम्रोसँग अनुमान गर्नुपर्छ। अहिलेसम्म $have लेखाइ छन्।';
  }

  @override
  String get mlForecastHow =>
      'पूर्वानुमान हो, वाचा होइन: चक्रभरि तपाईंको लेखाइ कसरी बदलिन्छ भन्ने हेरेर निकालिएको।';

  @override
  String get askTitle => 'तिथिलाई सोध्नुहोस्';

  @override
  String get askIntro =>
      'आफ्नो चक्रबारे सोध्नुहोस्। जवाफ सरल नियम प्रयोग गरेर तपाईंकै लेखाइबाट तपाईंको फोनमा निकालिन्छ। कतै केही पठाइँदैन।';

  @override
  String get askOpen => 'प्रश्न सोध्नुहोस्';

  @override
  String get askOptInTitle => 'तिथिलाई सोध्नुहोस् खोल्ने?';

  @override
  String get askOptInBody =>
      'तिथिलाई सोध्नुहोस्ले तपाईंकै डाटा प्रयोग गरेर तपाईंको फोनमै प्रश्नको जवाफ दिन्छ। यसले इन्टरनेट प्रयोग गर्दैन र तपाईंका प्रश्न राख्दैन। यसले कुनै निदान गर्न सक्दैन।';

  @override
  String get askTurnOn => 'खोल्नुहोस्';

  @override
  String get askTurnOff => 'तिथिलाई सोध्नुहोस् बन्द गर्नुहोस्';

  @override
  String get askHint => 'प्रश्न लेख्नुहोस्';

  @override
  String get askSend => 'पठाउनुहोस्';

  @override
  String get askSuggestions => 'यस्तो सोधेर हेर्नुहोस्';

  @override
  String get askQ_nextPeriod => 'मेरो अर्को महिनावारी कहिले हो?';

  @override
  String get askQ_late => 'मेरो महिनावारी किन ढिला भयो?';

  @override
  String get askQ_fertile => 'मेरो गर्भधारण हुन सक्ने समय कहिले हो?';

  @override
  String get askQ_regularity => 'मेरा चक्र कति नियमित छन्?';

  @override
  String get askQ_patterns => 'तपाईं कस्ता ढाँचा देख्नुहुन्छ?';

  @override
  String get askQ_mood => 'अर्को 2 हप्ता म कस्तो महसुस गर्न सक्छु?';

  @override
  String get askQ_doctor => 'मैले डाक्टरलाई के भन्नुपर्छ?';

  @override
  String get askQ_howItWorks => 'तपाईं अनुमान कसरी गर्नुहुन्छ?';

  @override
  String get askCrisis =>
      'तपाईंलाई यस्तो महसुस भइरहेकोमा साँच्चै दुःख लाग्यो। कृपया अहिले नै सम्पर्क गर्नुहोस्: आफ्नो स्थानीय आपतकालीन नम्बरमा फोन गर्नुहोस्, वा संकट सहायता लाइन वा आफूले भरोसा गर्ने कसैलाई सम्पर्क गर्नुहोस्। तपाईं यसमा एक्लै हुनुहुन्न।';

  @override
  String get askUrgent =>
      'यसलाई तुरुन्त उपचार चाहिन सक्छ। कृपया अहिले नै डाक्टरलाई सम्पर्क गर्नुहोस्, वा धेरै अस्वस्थ महसुस भएमा स्थानीय आपतकालीन नम्बरमा फोन गर्नुहोस्। हरेक घण्टा प्याड वा ट्याम्पोन भिज्ने, बेहोस हुने, कडा दुखाइ, उच्च ज्वरो, वा गर्भावस्थामा रक्तस्राव तुरुन्त सहायता चाहिने संकेत हुन्।';

  @override
  String askNextPeriod(String start, String end, String confidence) {
    return 'तपाईंको अर्को महिनावारी सम्भवतः $start र $end बीच हुन्छ। भरोसा: $confidence।';
  }

  @override
  String get askNoPrediction =>
      'म अहिले तपाईंको अर्को महिनावारीको अनुमान गर्न सक्दिनँ। महिनावारी सुरु भएको दिन लेख्नुहोस्, म अर्कोको अनुमान गर्नेछु।';

  @override
  String get askPaused =>
      'तपाईंको हालको मोडमा अनुमान रोकिएको छ, त्यसैले म अर्को महिनावारीको अनुमान गर्न सक्दिनँ।';

  @override
  String askLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'तपाईंको महिनावारी अनुमानित दायराभन्दा करिब $days दिन ढिला छ।',
      one: 'तपाईंको महिनावारी अनुमानित दायराभन्दा करिब 1 दिन ढिला छ।',
    );
    return '$_temp0';
  }

  @override
  String askNotLate(String start, String end) {
    return 'तपाईंको महिनावारी ढिला भएको छैन: $start र $end बीच अपेक्षित छ।';
  }

  @override
  String get askLateReasons =>
      'तनाव, बिरामी, यात्रा, तौल वा व्यायाममा परिवर्तन, स्तनपान वा गर्भनिरोधमा परिवर्तनले महिनावारी ढिला हुन सक्छ। गर्भवती हुन सक्नुहुन्छ भने परीक्षणले थाहा दिन्छ। महिनावारी प्रायः ढिला हुन्छ वा रोकिन्छ भने डाक्टरसँग कुरा गर्ने विचार गर्नुहोस्।';

  @override
  String askFertile(String start, String end, String ovulation) {
    return 'तपाईंको अनुमानित गर्भधारण हुन सक्ने समय $start देखि $end सम्म हो, र डिम्बक्षरण सम्भवतः $ovulation तिर हुन्छ।';
  }

  @override
  String get askNoFertile =>
      'म अहिले तपाईंको गर्भधारण हुन सक्ने समयको अनुमान गर्न सक्दिनँ।';

  @override
  String get askPatternsNone =>
      'अहिलेसम्म स्पष्ट ढाँचा देखिँदैन। जति धेरै लेख्नुहुन्छ, उति धेरै भन्न सक्छु।';

  @override
  String get askDoctorIntro => 'डाक्टरलाई भन्न सकिने कुराहरू:';

  @override
  String get askDoctorNothing =>
      'तपाईंको लेखाइमा केही खास देखिँदैन। यहाँ नभए पनि चिन्ता लागेको जुनसुकै कुरा भन्नुहोस्।';

  @override
  String get askHowItWorks =>
      'तिथिले तपाईंकै महिनावारीको इतिहासबाट अनुमान गर्छ: हालका चक्रको भारित औसत, र 3 वा बढी चक्र भएपछि सानो व्यक्तिगत मोडेल। डिम्बक्षरण परीक्षण वा तापक्रम लेख्नुभयो भने ती पनि प्रयोग हुन्छन्। सबै कुरा तपाईंको फोनमै चल्छ; कतै केही पठाइँदैन।';

  @override
  String get askUnknown =>
      'मैले बुझेँ कि बुझिनँ, पक्का छैन। यीमध्ये कुनै प्रश्न सोधेर हेर्नुहोस्:';

  @override
  String get askDisclaimer => 'तिथि डाक्टर होइन, र यो निदान होइन।';

  @override
  String get askYou => 'तपाईं';

  @override
  String get settingsAskTithi => 'तिथिलाई सोध्नुहोस्';

  @override
  String get settingsAskTithiHint =>
      'तपाईंकै डाटाबाट, तपाईंको फोनमै प्रश्नको जवाफ दिन्छ';

  @override
  String get settingsAskTipsAgain =>
      'तिथिलाई सोध्नुहोस्: सुझाव फेरि देखाउनुहोस्';

  @override
  String get settingsAskTipsAgainHint =>
      'अर्को पटक तिथिलाई सोध्नुहोस् खोल्दा सुझाइएका प्रश्नहरू देखिन्छन्';

  @override
  String get settingsAskTipsAgainDone =>
      'अर्को पटक तिथिलाई सोध्नुहोस् खोल्दा सुझावहरू देखिनेछन्।';

  @override
  String get settingsYourData => 'तपाईंको डाटा';

  @override
  String get settingsReport => 'डाक्टरका लागि रिपोर्ट (PDF)';

  @override
  String get settingsReportHint =>
      'डाक्टरका लागि तपाईंका चक्र, लक्षण र औषधिको सारांश';

  @override
  String get settingsExport => 'स्प्रेडसिटमा निकाल्नुहोस् (CSV)';

  @override
  String get settingsExportHint => 'लेखिएका सबै दिन एउटै फाइलमा';

  @override
  String get settingsImport => 'महिनावारीको इतिहास इम्पोर्ट गर्नुहोस् (CSV)';

  @override
  String get settingsImportHint => 'अर्को एप वा Tithi को एक्सपोर्टबाट';

  @override
  String get importTitle => 'महिनावारीको इतिहास इम्पोर्ट';

  @override
  String get importIntro =>
      'CSV फाइलबाट पुराना महिनावारी ल्याउनुहोस्, जस्तै अर्को एप वा Tithi बाट एक्सपोर्ट गरिएको फाइल। फाइल यही फोनमा पढिन्छ, कहीँ अपलोड हुँदैन। Tithi मा पहिलेदेखि भएको केही पनि बदलिँदैन।';

  @override
  String get importPick => 'CSV फाइल छान्नुहोस्';

  @override
  String importLast(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पछिल्लो इम्पोर्ट: $date, $count महिनावारी',
      one: 'पछिल्लो इम्पोर्ट: $date, १ महिनावारी',
    );
    return '$_temp0';
  }

  @override
  String get importUndo => 'पछिल्लो इम्पोर्ट रद्द गर्नुहोस्';

  @override
  String get importUndoTitle => 'पछिल्लो इम्पोर्ट रद्द गर्ने?';

  @override
  String get importUndoBody =>
      'यसले इम्पोर्टले थपेका महिनावारी र रक्तस्राव हटाउँछ। त्यसपछि तपाईंले आफैं बदलेको वा लेखेको कुरा रहन्छ।';

  @override
  String get importUndoConfirm => 'इम्पोर्ट रद्द गर्नुहोस्';

  @override
  String get importUndoDone => 'पछिल्लो इम्पोर्ट रद्द गरियो।';

  @override
  String get importErrorEmpty => 'यो फाइल खाली छ।';

  @override
  String get importErrorTooLarge =>
      'यो फाइल धेरै ठूलो छ। Tithi ले ५ MB र ५०,००० पङ्क्तिसम्मका CSV फाइल पढ्छ।';

  @override
  String get importErrorMalformed => 'यो फाइल CSV को रूपमा पढ्न सकिएन।';

  @override
  String get importErrorOpen => 'फाइल खोल्न सकिएन।';

  @override
  String get importErrorSave => 'इम्पोर्ट सेभ गर्न सकिएन। केही पनि बदलिएन।';

  @override
  String importFile(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name: $count पङ्क्ति',
      one: '$name: १ पङ्क्ति',
    );
    return '$_temp0';
  }

  @override
  String get importTithiPreset =>
      'यो Tithi कै एक्सपोर्ट हो: स्तम्भहरू तपाईंका लागि मिलाइएका छन्।';

  @override
  String get importLayout => 'यस फाइलको हरेक पङ्क्ति';

  @override
  String get importLayoutPeriods => 'एउटा महिनावारी';

  @override
  String get importLayoutDays => 'एउटा दिन';

  @override
  String get importColStart => 'सुरु मिति';

  @override
  String get importColEnd => 'अन्त्य मिति (ऐच्छिक)';

  @override
  String get importColDate => 'मिति';

  @override
  String get importColFlow => 'रक्तस्राव (ऐच्छिक)';

  @override
  String get importColPeriod => 'महिनावारी हो/होइन (ऐच्छिक)';

  @override
  String get importColNone => 'यो फाइलमा छैन';

  @override
  String get importNeedFlow =>
      'कुन दिन महिनावारी थियो भनी Tithi ले थाहा पाउन रक्तस्राव वा महिनावारीको स्तम्भ छान्नुहोस्।';

  @override
  String get importDateFormat => 'मितिहरू';

  @override
  String get importDateAsk => 'यी मिति दुई तरिकाले पढ्न सकिन्छ। कुन सही हो?';

  @override
  String get importDayFirst => 'पहिले दिन (31/12/2025)';

  @override
  String get importMonthFirst => 'पहिले महिना (12/31/2025)';

  @override
  String get importDateNone =>
      'यस स्तम्भमा कुनै मिति चिनिएन। स्तम्भ जाँच्नुहोस्, वा 2025-12-31 जस्ता मिति प्रयोग गर्नुहोस्।';

  @override
  String importDateRead(String raw, String date) {
    return '$raw → $date';
  }

  @override
  String get importNotADate => 'मिति होइन';

  @override
  String get importPreviewButton => 'पूर्वावलोकन';

  @override
  String importWillAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नयाँ महिनावारी',
      one: '१ नयाँ महिनावारी',
      zero: 'कुनै नयाँ महिनावारी छैन',
    );
    return '$_temp0';
  }

  @override
  String importWillFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिनको रक्तस्राव',
      one: '१ दिनको रक्तस्राव',
    );
    return '$_temp0';
  }

  @override
  String importRange(String start, String end) {
    return '$start देखि $end सम्म';
  }

  @override
  String importNoEnd(String start) {
    return '$start (अन्त्य मिति छैन)';
  }

  @override
  String importMorePeriods(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'र अरू $count',
      one: 'र अरू १',
    );
    return '$_temp0';
  }

  @override
  String importFlowKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count दिनमा पहिले नै केही लेखिएको थियो: तपाईंका लेखाइ राखिएका छन्।',
      one: '१ दिनमा पहिले नै केही लेखिएको थियो: तपाईंको लेखाइ राखिएको छ।',
    );
    return '$_temp0';
  }

  @override
  String importUnknownFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'रक्तस्रावका $count मान चिनिएनन् र छोडिए।',
      one: 'रक्तस्रावको १ मान चिनिएन र छोडियो।',
    );
    return '$_temp0';
  }

  @override
  String importEstimated(int days) {
    return 'सबैभन्दा नयाँ महिनावारीको अन्त्य मिति छैन, त्यसैले यसलाई तपाईंको सामान्य अवधि ($days दिन) सहित सेभ गरिन्छ। तपाईं क्यालेन्डरमा यसलाई बदल्न सक्नुहुन्छ।';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पङ्क्ति छोडिए',
      one: '१ पङ्क्ति छोडियो',
    );
    return '$_temp0';
  }

  @override
  String importSkipLine(int line, String reason) {
    return 'पङ्क्ति $line: $reason';
  }

  @override
  String get importReasonNoDate => 'मिति छैन';

  @override
  String get importReasonBadDate => 'मिति चिनिएन';

  @override
  String get importReasonEndBeforeStart => 'सुरु हुनुअघि नै अन्त्य';

  @override
  String get importReasonFuture => 'भविष्यको मिति';

  @override
  String get importReasonDuplicateInFile => 'अघिल्लो पङ्क्ति दोहोरिएको';

  @override
  String get importReasonOverlapsInFile => 'अघिल्लो पङ्क्तिसँग खप्टिएको';

  @override
  String get importReasonAlreadyInTithi => 'Tithi मा पहिले नै छ';

  @override
  String get importReasonOverlapsTithi =>
      'Tithi मा भएको महिनावारीसँग खप्टिएको, जुन जस्ताको तस्तै राखिएको छ';

  @override
  String get importNothing => 'इम्पोर्ट गर्न केही नयाँ छैन।';

  @override
  String get importConfirm => 'इम्पोर्ट गर्नुहोस्';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महिनावारी इम्पोर्ट भए। तपाईंको अनुमान अपडेट भयो।',
      one: '१ महिनावारी इम्पोर्ट भयो। तपाईंको अनुमान अपडेट भयो।',
      zero: 'केही पनि इम्पोर्ट भएन।',
    );
    return '$_temp0';
  }

  @override
  String get importDoneButton => 'सकियो';

  @override
  String get settingsBackup => 'इन्क्रिप्टेड ब्याकअप';

  @override
  String get settingsBackupHint =>
      'सबै डाटा तपाईंको पासवर्डले मात्र खुल्ने फाइलमा सेभ गर्नुहोस्, वा ब्याकअपबाट फर्काउनुहोस्';

  @override
  String get settingsPartner => 'पार्टनरसँग साझा गर्नुहोस्';

  @override
  String get settingsPartnerHint =>
      'QR कोड वा सन्देशमा देखाउन केही विवरण छान्नुहोस्';

  @override
  String get exportRange => 'समेटिएको समय';

  @override
  String get rangeMonths3 => 'पछिल्ला 3 महिना';

  @override
  String get rangeMonths6 => 'पछिल्ला 6 महिना';

  @override
  String get rangeYear => 'पछिल्ला 12 महिना';

  @override
  String get rangeAll => 'सबै';

  @override
  String get exportSave => 'फोनमा सेभ गर्नुहोस्';

  @override
  String get exportShare => 'साझा गर्नुहोस्';

  @override
  String get exportSaved => 'सेभ भयो।';

  @override
  String get exportFailed => 'फाइल सेभ वा साझा गर्न सकिएन। केही बदलिएको छैन।';

  @override
  String get exportNothing => 'यो समयमा अहिलेसम्म केही लेखिएको छैन।';

  @override
  String get exportWorking => 'फाइल बनाउँदै…';

  @override
  String get reportTitle => 'डाक्टरका लागि रिपोर्ट';

  @override
  String get reportIntro =>
      'तपाईंका चक्र, रक्तस्राव, लक्षण, दुखाइ र औषधिको स्पष्ट PDF सारांश। यो तपाईंको फोनमै बन्छ; कहीँ अपलोड हुँदैन।';

  @override
  String get reportName => 'नाम (ऐच्छिक)';

  @override
  String get reportNameHint => 'कहीँ सेभ हुँदैन';

  @override
  String get reportIncludeNotes => 'तपाईंका टिपोट समावेश गर्नुहोस्';

  @override
  String get reportIncludeNotesHint =>
      'टिपोट निजी हुन सक्छन्। डाक्टरले पढून् भन्ने नचाहेसम्म यो बन्द राख्नुहोस्।';

  @override
  String get reportLanguage =>
      'रिपोर्ट अंग्रेजीमा बन्छ, किनकि धेरैजसो क्लिनिकले यही भाषा प्रयोग गर्छन्।';

  @override
  String get csvTitle => 'स्प्रेडसिटमा निकाल्नुहोस्';

  @override
  String get csvIntro =>
      'केही लेखिएको हरेक दिनको एउटा पङ्क्ति: रक्तस्राव, मनस्थिति, लक्षण, दुखाइ, सामग्री, औषधि र टिपोट। जुनसुकै स्प्रेडसिट एपमा खुल्छ।';

  @override
  String get csvWarning =>
      'यो फाइल इन्क्रिप्ट गरिएको छैन: जसले पाउँछ उसले पढ्न सक्छ।';

  @override
  String get backupTitle => 'इन्क्रिप्टेड ब्याकअप';

  @override
  String get backupIntro =>
      'तपाईंले लेखेका सबै कुरा पासवर्डले बन्द गरिएको एउटै फाइलमा सेभ गर्नुहोस्। कम्प्युटरजस्तो सुरक्षित ठाउँमा राख्नुहोस्। यही फोन वा नयाँ फोनमा फर्काउन सक्नुहुन्छ।';

  @override
  String get backupCreate => 'ब्याकअप बनाउनुहोस्';

  @override
  String get backupPassword => 'पासवर्ड';

  @override
  String get backupConfirm => 'पासवर्ड दोहोर्याउनुहोस्';

  @override
  String backupPasswordShort(int min) {
    return 'कम्तीमा $min अक्षर प्रयोग गर्नुहोस्';
  }

  @override
  String get backupPasswordMismatch => 'पासवर्ड मिलेन';

  @override
  String get backupWarning =>
      'यो पासवर्ड बिर्सनुभयो भने कसैले पनि ब्याकअप खोल्न सक्दैन, हामीले पनि सक्दैनौँ। सुरक्षित ठाउँमा लेखेर राख्नुहोस्।';

  @override
  String get backupSave => 'ब्याकअप सेभ गर्नुहोस्';

  @override
  String get backupShare => 'ब्याकअप साझा गर्नुहोस्';

  @override
  String get backupWorking => 'तपाईंको डाटा बन्द गर्दै…';

  @override
  String get backupSaved => 'ब्याकअप सेभ भयो।';

  @override
  String get restoreTitle => 'ब्याकअपबाट फर्काउनुहोस्';

  @override
  String get restoreBody =>
      'यो फोनमा भएका सबै कुरा ब्याकअप फाइलको डाटाले बदलिन्छ।';

  @override
  String get restoreChoose => 'ब्याकअप फाइल छान्नुहोस्';

  @override
  String restoreChosen(String name) {
    return 'फाइल: $name';
  }

  @override
  String get restorePassword => 'ब्याकअपको पासवर्ड';

  @override
  String get restoreOpen => 'ब्याकअप खोल्नुहोस्';

  @override
  String get restoreWorking => 'ब्याकअप खोल्दै…';

  @override
  String get restoreConfirmTitle => 'तपाईंको डाटा बदल्ने?';

  @override
  String restoreConfirmBody(String date, int periods, int days) {
    return 'यो ब्याकअप $date मा बनेको हो। यसमा $periods महिनावारी र लेखिएका $days दिन छन्। अहिले यो फोनमा भएका सबै कुरा बदलिनेछन्, र यो फिर्ता गर्न सकिँदैन।';
  }

  @override
  String get restoreReplace => 'बदल्नुहोस्';

  @override
  String get restoreDone => 'तपाईंको डाटा फर्काइयो।';

  @override
  String get backupErrNotABackup =>
      'यो फाइल तिथिको ब्याकअप होइन। केही बदलिएको छैन।';

  @override
  String get backupErrNewer =>
      'यो ब्याकअप तिथिको नयाँ संस्करणले बनाएको हो। एप अपडेट गरेर फेरि प्रयास गर्नुहोस्। केही बदलिएको छैन।';

  @override
  String get backupErrDamaged =>
      'यो ब्याकअप फाइल बिग्रेको वा अधुरो छ। केही बदलिएको छैन।';

  @override
  String get backupErrPassword =>
      'ब्याकअप खोल्न सकिएन: पासवर्ड गलत छ, वा फाइल बदलिएको वा बिग्रेको छ। केही बदलिएको छैन।';

  @override
  String get backupErrRestore =>
      'ब्याकअप खुल्यो, तर यसको डाटा फर्काउन सकिएन। तपाईंको डाटा जस्ताको तस्तै राखिएको छ।';

  @override
  String get backupErrRead => 'त्यो फाइल पढ्न सकिएन। केही बदलिएको छैन।';

  @override
  String get partnerTitle => 'पार्टनरसँग साझा गर्नुहोस्';

  @override
  String get partnerIntro =>
      'के साझा गर्ने छान्नुहोस्। सन्देश वा तस्बिरको रूपमा पठाउनुहोस्, वा तपाईंको पार्टनरले फोनको क्यामेराले QR कोड स्क्यान गर्न सक्छन्। सुरुमा केही पनि छानिएको हुँदैन। कहीँ अपलोड हुँदैन, र उनले तपाईंले छानेको कुरा मात्र, आजको अवस्थामा देख्छन्।';

  @override
  String get partnerFields => 'के साझा गर्ने';

  @override
  String get partnerFieldNextPeriod => 'अर्को महिनावारी कहिले अपेक्षित छ';

  @override
  String get partnerFieldPeriodNow => 'अहिले महिनावारी भइरहेको छ कि छैन';

  @override
  String get partnerFieldPhase => 'आज तपाईंको चक्रको चरण';

  @override
  String get partnerFieldFertile => 'तपाईंको अनुमानित गर्भधारण हुन सक्ने समय';

  @override
  String get partnerFieldMood => 'आज तपाईंको मनस्थिति र ऊर्जा';

  @override
  String get partnerFieldSymptoms => 'आज लेखेका लक्षण';

  @override
  String get partnerPreview => 'उनले के देख्छन्';

  @override
  String get partnerNothing => 'साझा गर्न कम्तीमा एउटा कुरा छान्नुहोस्।';

  @override
  String get partnerSend => 'सन्देशमा पठाउनुहोस्';

  @override
  String get partnerQrHint => 'फोनको क्यामेराले स्क्यान गर्नुहोस्';

  @override
  String partnerHeader(String date) {
    return 'तिथिबाट, $date:';
  }

  @override
  String partnerNextPeriod(String start, String end) {
    return 'अर्को महिनावारी $start देखि $end सम्म अपेक्षित।';
  }

  @override
  String get partnerNextPeriodUnknown =>
      'अर्को महिनावारी: अझै अनुमान गरिएको छैन।';

  @override
  String partnerPeriodOn(int day) {
    return 'महिनावारी: अहिले भइरहेको (दिन $day)।';
  }

  @override
  String get partnerPeriodOff => 'महिनावारी: अहिले छैन।';

  @override
  String partnerPhase(String phase) {
    return 'चक्रको चरण: $phase।';
  }

  @override
  String get partnerPhaseUnknown => 'चक्रको चरण: अझै थाहा छैन।';

  @override
  String partnerFertile(String start, String end) {
    return 'गर्भधारण हुन सक्ने समय (अनुमान): $start देखि $end सम्म। यो गर्भनिरोधको उपाय होइन।';
  }

  @override
  String get partnerFertileUnknown =>
      'गर्भधारण हुन सक्ने समय: अहिले अनुमान गरिएको छैन।';

  @override
  String partnerMood(String mood, String energy) {
    return 'आज: मनस्थिति $mood, ऊर्जा $energy।';
  }

  @override
  String get partnerNotLogged => 'लेखिएको छैन';

  @override
  String partnerSymptoms(String list) {
    return 'आजका लक्षण: $list।';
  }

  @override
  String get partnerNoSymptoms => 'आजका लक्षण: केही लेखिएको छैन।';

  @override
  String get partnerOptions => 'कसरी पढिन्छ';

  @override
  String get partnerNeutral => 'तटस्थ शब्द';

  @override
  String get partnerNeutralHint =>
      '\"महिनावारी\" जस्ता शब्द हटाउँछ, अरूले पनि देख्न सक्ने सन्देशका लागि।';

  @override
  String get partnerFertileNeutral => 'तटस्थ शब्दमा उपलब्ध छैन';

  @override
  String get partnerIncludeName => 'मेरो नाम समावेश गर्नुहोस्';

  @override
  String partnerIncludeNameHint(String name) {
    return 'सन्देशमा \"$name\" थप्छ।';
  }

  @override
  String get partnerNoName => 'यो प्रयोग गर्न सेटिङमा आफ्नो नाम थप्नुहोस्।';

  @override
  String get partnerSupportSwitch => '\"कसरी साथ दिने\" लाइन थप्नुहोस्';

  @override
  String get partnerSupportSwitchHint =>
      'तपाईंको पार्टनरका लागि छोटो, सामान्य सुझाव।';

  @override
  String get partnerShareImage => 'तस्बिरको रूपमा सेयर गर्नुहोस्';

  @override
  String get partnerCardLabel => 'सारांश कार्ड';

  @override
  String partnerHeaderNamed(String name, String date) {
    return '$name बाट, Tithi मार्फत, $date:';
  }

  @override
  String partnerHeaderNeutral(String date) {
    return 'छोटो अपडेट, $date:';
  }

  @override
  String partnerHeaderNeutralNamed(String name, String date) {
    return '$name बाट छोटो अपडेट, $date:';
  }

  @override
  String partnerNeutralNext(String start, String end) {
    return 'अर्को आरामका दिन सम्भवतः $start देखि $end सम्म।';
  }

  @override
  String get partnerNeutralNextUnknown => 'अर्को आरामका दिन: अझै थाहा छैन।';

  @override
  String partnerNeutralOn(int day) {
    return 'आज: आरामको दिन (दिन $day)।';
  }

  @override
  String get partnerNeutralOff => 'आज: आरामको दिन होइन।';

  @override
  String partnerNeutralPhase(String label) {
    return 'यो हप्ता: $label।';
  }

  @override
  String get partnerNeutralPhaseUnknown => 'यो हप्ता: अझै थाहा छैन।';

  @override
  String get partnerNeutralRest => 'आरामका दिन';

  @override
  String get partnerNeutralBuilding => 'ऊर्जा बढ्दै';

  @override
  String get partnerNeutralHigh => 'धेरै ऊर्जाका दिन';

  @override
  String get partnerNeutralWinding => 'बिस्तारै शान्त हुँदै';

  @override
  String get partnerNeutralUnwell => 'आज: पूरा ठीक महसुस छैन।';

  @override
  String get partnerNeutralFine => 'आज: खास केही छैन।';

  @override
  String get partnerSupport =>
      'कसरी साथ दिने: आज के ले मद्दत गर्छ सोध्नुहोस्, र सुन्नुहोस्। तातो पेय, शान्त साँझ वा एउटा काम आफैँ गरिदिनु जस्ता साना कुराले पनि फरक पार्छ।';

  @override
  String get pdfTitle => 'Cycle health summary';

  @override
  String pdfName(String name) {
    return 'Name: $name';
  }

  @override
  String pdfCovers(String from, String to) {
    return 'Covers $from to $to';
  }

  @override
  String pdfPrepared(String date) {
    return 'Prepared on $date';
  }

  @override
  String get pdfSource =>
      'Made by the patient from their own logs in the Tithi app. Tithi does not diagnose any condition.';

  @override
  String get pdfGlance => 'At a glance';

  @override
  String get pdfPeriodsStarted => 'Periods started in this time';

  @override
  String get pdfLoggedDays => 'Days with logs';

  @override
  String get pdfTypicalCycle => 'Typical cycle length (median)';

  @override
  String pdfCycleValue(String median, int low, int high, int count) {
    return '$median days, range $low to $high, from $count cycles';
  }

  @override
  String pdfCycleOne(int days) {
    return '$days days, from 1 cycle';
  }

  @override
  String get pdfVariation => 'Cycle-to-cycle variation';

  @override
  String pdfRegular(int days) {
    return 'Regular: recent cycles differ by $days days';
  }

  @override
  String pdfIrregular(int days) {
    return 'Irregular: recent cycles differ by $days days';
  }

  @override
  String pdfStdDev(String sd) {
    return 'standard deviation $sd days';
  }

  @override
  String get pdfTypicalPeriod => 'Typical period length (median)';

  @override
  String pdfDays(String days) {
    return '$days days';
  }

  @override
  String get pdfNextPeriod => 'Next period expected';

  @override
  String pdfDateRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String get pdfMode => 'Tracking mode';

  @override
  String get pdfConditions => 'Conditions noted by the patient';

  @override
  String get pdfNone => 'None';

  @override
  String get pdfNotEnough => 'Not enough data';

  @override
  String get pdfCycles => 'Cycle history';

  @override
  String get pdfColStart => 'Period started';

  @override
  String get pdfColPeriod => 'Period days';

  @override
  String get pdfColCycle => 'Cycle length';

  @override
  String get pdfColNotes => 'Notes';

  @override
  String get pdfCurrent => 'Current cycle';

  @override
  String get pdfShort => 'Short cycle (under 21 days)';

  @override
  String get pdfLong => 'Long cycle (over 35 days)';

  @override
  String get pdfExUser => 'Left out of averages by the patient';

  @override
  String get pdfExPause => 'Pregnancy or postpartum';

  @override
  String get pdfExMissed => 'Probably a missed log';

  @override
  String get pdfExShort => 'Under 10 days: probably not a period';

  @override
  String get pdfNoCycles => 'No periods started in this time.';

  @override
  String get pdfBleeding => 'Bleeding';

  @override
  String get pdfHeavyDays => 'Heavy or very heavy days per period (average)';

  @override
  String get pdfMostProducts => 'Most period products used in one day';

  @override
  String get pdfSymptoms => 'Symptoms';

  @override
  String get pdfColSymptom => 'Symptom';

  @override
  String get pdfColDays => 'Days';

  @override
  String get pdfColSeverity => 'Usual severity (1 mild to 3 severe)';

  @override
  String get pdfColBefore => 'In the 7 days before a period';

  @override
  String get pdfNoSymptoms => 'No symptoms logged in this time.';

  @override
  String get pdfPain => 'Pain';

  @override
  String get pdfColArea => 'Area';

  @override
  String get pdfColHighest => 'Highest (1 to 10)';

  @override
  String get pdfColAverage => 'Average';

  @override
  String get pdfNoPain => 'No pain logged in this time.';

  @override
  String get pdfPms => 'Premenstrual symptoms (PMS and PMDD screen)';

  @override
  String get pdfPmsNotEnough => 'Not enough logged cycles to check.';

  @override
  String pdfPmsNone(int symptomatic, int analyzed) {
    return 'Symptoms were not clearly worse before periods (worse in $symptomatic of $analyzed cycles).';
  }

  @override
  String pdfPmsFound(int symptomatic, int analyzed) {
    return 'Symptoms were clearly worse in the week before periods and eased after, in $symptomatic of $analyzed cycles.';
  }

  @override
  String pdfPmdd(int symptomatic, int analyzed) {
    return 'A pattern similar to PMDD: several symptoms, including strong mood symptoms, in the week before periods in $symptomatic of $analyzed cycles. Only a clinician can diagnose PMDD.';
  }

  @override
  String pdfPmsTop(String list) {
    return 'Most common before periods: $list';
  }

  @override
  String get pdfUnusual =>
      'Unusual changes compared with the patient\'s own history';

  @override
  String get pdfUnusualNone =>
      'Nothing unusual in the latest cycle and period.';

  @override
  String pdfUnusualNeedsMore(int need, int have) {
    return 'Needs $need finished cycles to compare; has $have.';
  }

  @override
  String get pdfMedications => 'Medications and supplements';

  @override
  String get pdfColName => 'Name';

  @override
  String get pdfColType => 'Type';

  @override
  String get pdfColTaken => 'Taken';

  @override
  String get pdfColSkipped => 'Skipped';

  @override
  String get pdfColLate => 'Late';

  @override
  String get pdfNoMedications => 'None recorded.';

  @override
  String get pdfWeight => 'Weight';

  @override
  String get pdfWeightNone => 'No weights logged in this time.';

  @override
  String pdfWeightSummary(int count, String low, String high) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weights logged, from $low to $high',
      one: '1 weight logged: $low',
    );
    return '$_temp0';
  }

  @override
  String pdfWeightChange(String amount) {
    return 'Change from the first to the last weight in this time: $amount';
  }

  @override
  String get pdfColWeight => 'Weight';

  @override
  String get pdfNotes => 'Patient\'s notes';

  @override
  String get pdfColDate => 'Date';

  @override
  String get pdfColNote => 'Note';

  @override
  String pdfFooter(int page, int pages) {
    return 'Tithi cycle health summary · page $page of $pages';
  }

  @override
  String get pdfDisclaimer =>
      'This summary comes from self-logged data and simple calculations made on the patient\'s phone. It is not a diagnosis.';

  @override
  String get settingsSecurity => 'गोपनीयता र सुरक्षा';

  @override
  String get settingsSecurityHint =>
      'एप लक, हालका एप, गोप्य आइकन, सबै डाटा मेटाउने';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get languageSystem => 'फोनको भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNepali => 'नेपाली';

  @override
  String get lockTitle => 'एप लक';

  @override
  String get lockHint =>
      'लकले तपाईंको फोन चलाउने अरू मानिसलाई तिथि खोल्न दिँदैन। जे भए पनि तपाईंको डाटा इन्क्रिप्ट गरिएकै हुन्छ।';

  @override
  String get lockOff => 'बन्द';

  @override
  String get lockPin => 'PIN';

  @override
  String get lockBiometric => 'PIN र औंठाछाप';

  @override
  String get lockBiometricUnavailable =>
      'यो फोनमा औंठाछाप वा अनुहारबाट खोल्ने सुविधा सेटअप गरिएको छैन।';

  @override
  String get lockChangePin => 'PIN बदल्नुहोस्';

  @override
  String get lockAutoLock => 'फेरि लक हुने समय';

  @override
  String get lockAutoNow => 'तुरुन्तै';

  @override
  String lockAutoMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes मिनेट',
      one: '1 मिनेट',
    );
    return '$_temp0';
  }

  @override
  String get lockOnDone => 'एप लक खुला छ।';

  @override
  String get lockOffDone => 'एप लक बन्द छ।';

  @override
  String get lockPinChanged => 'PIN बदलियो।';

  @override
  String get recentsTitle => 'हालका एपमा लुकाउनुहोस्';

  @override
  String get recentsHint => 'एप बदल्ने स्क्रिनमा खाली झलक देखाउँछ।';

  @override
  String get recentsForced => 'एप लक खुला हुँदा सधैं चालु।';

  @override
  String get discreetIconTitle => 'गोप्य आइकन';

  @override
  String get discreetIconHint =>
      'होम स्क्रिनमा \"Planner\" नामको साधारण पात्रो आइकन देखाउँछ। लन्चर अपडेट हुन केही बेर लाग्न सक्छ।';

  @override
  String get pinEnterTitle => 'आफ्नो PIN लेख्नुहोस्';

  @override
  String get pinNewTitle => 'PIN छान्नुहोस्';

  @override
  String pinNewHint(int min, int max) {
    return '$min देखि $max अंक';
  }

  @override
  String get pinConfirmTitle => 'उही PIN फेरि लेख्नुहोस्';

  @override
  String get pinMismatch => 'PIN मिलेन। फेरि प्रयास गर्नुहोस्।';

  @override
  String pinTooShort(int min) {
    return 'कम्तीमा $min अंक प्रयोग गर्नुहोस्';
  }

  @override
  String get pinWrong => 'गलत PIN';

  @override
  String pinWrongLeft(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'गलत PIN। केही बेर पर्खनुअघि अझै $left पटक।',
      one: 'गलत PIN। केही बेर पर्खनुअघि अझै 1 पटक।',
    );
    return '$_temp0';
  }

  @override
  String pinBlocked(String time) {
    return 'धेरै पटक प्रयास भयो। $time मा फेरि प्रयास गर्नुहोस्।';
  }

  @override
  String get pinUnlock => 'खोल्नुहोस्';

  @override
  String get pinNext => 'अर्को';

  @override
  String get pinBackspace => 'अन्तिम अंक मेटाउनुहोस्';

  @override
  String pinEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अंक लेखिए',
      one: '1 अंक लेखियो',
      zero: 'कुनै अंक लेखिएको छैन',
    );
    return '$_temp0';
  }

  @override
  String get lockScreenTitle => 'लक गरिएको';

  @override
  String get lockUseBiometric => 'औंठाछाप प्रयोग गर्नुहोस्';

  @override
  String get lockBiometricReason => 'जारी राख्न खोल्नुहोस्';

  @override
  String get lockForgot => 'PIN बिर्सनुभयो?';

  @override
  String get lockForgotTitle => 'आफ्नो PIN बिर्सनुभयो?';

  @override
  String get lockForgotBody =>
      'तपाईंको PIN फर्काउन सकिँदैन, र यसलाई छल्ने कुनै उपाय छैन: यसैले तपाईंको डाटा निजी रहन्छ। तपाईं यो फोनका सबै डाटा मेटाएर फेरि सुरु गर्न सक्नुहुन्छ। ब्याकअप फाइल छ भने पछि फर्काउन सक्नुहुन्छ।';

  @override
  String get privacyTitle => 'गोपनीयता';

  @override
  String get privacyStoredTitle => 'तिथिले के राख्छ, र कहाँ';

  @override
  String get privacyStored =>
      'तपाईंले लेखेका सबै कुरा यही फोनमा AES-256 ले इन्क्रिप्ट गरिएको डाटाबेसमा रहन्छन्। यसको साँचो Android Keystore ले सुरक्षित राख्छ। तपाईंको PIN कहिल्यै सेभ हुँदैन, यसको मिसाइएको जाँच मात्र राखिन्छ।';

  @override
  String get privacyNeverTitle => 'तिथिले कहिल्यै नगर्ने कुरा';

  @override
  String get privacyNever =>
      'न खाता, न विज्ञापन, न एनालिटिक्स, न ट्र्याकर। तिथिलाई इन्टरनेट प्रयोग गर्ने अनुमति नै छैन, त्यसैले तपाईं आफैंले फाइल सेभ वा साझा नगरेसम्म तपाईंले लेखेको कुनै कुरा फोनबाट बाहिर जान सक्दैन।';

  @override
  String get privacyPermissionsTitle => 'अनुमतिहरू';

  @override
  String get privacyPermissions =>
      'सूचना, तपाईंले खोलेका रिमाइन्डरका लागि। अलार्म, तपाईंले अनुमति दिएमा औषधिको ठ्याक्कै समयको रिमाइन्डरका लागि। औंठाछाप, औंठाछापबाट खोल्ने सुविधा खोलेमा मात्र। अरू केही होइन: न स्थान, न सम्पर्क, न क्यामेरा, न स्टोरेज।';

  @override
  String get privacyFilesTitle => 'तपाईंले बनाउने फाइल';

  @override
  String get privacyFiles =>
      'रिपोर्ट, स्प्रेडसिट र ब्याकअप तपाईंले छानेको ठाउँमा मात्र सेभ हुन्छन्, र तिथिले कुनै प्रति राख्दैन। ब्याकअप तपाईंको पासवर्डले बन्द हुन्छ; रिपोर्ट र स्प्रेडसिट इन्क्रिप्ट गरिँदैनन्। तपाईंले इम्पोर्ट गर्ने CSV फाइल यही फोनमा पढिन्छ र राखिँदैन: इम्पोर्ट गरिएका महिनावारी र फ्लो मात्र सेभ हुन्छन्।';

  @override
  String get deleteTitle => 'सबै डाटा मेटाउनुहोस्';

  @override
  String get deleteHint => 'तिथिले यो फोनमा राखेका सबै कुरा हटाउँछ';

  @override
  String get deleteBody =>
      'यसले यो फोनबाट तपाईंका सबै लेखाइ, सेटिङ, रिमाइन्डर, PIN र इन्क्रिप्सनका साँचो मेटाउँछ, र तिथिका अस्थायी फाइल सफा गर्छ। यो फिर्ता गर्न सकिँदैन। अन्त कतै सेभ गरेका ब्याकअप फाइल छोइँदैनन्, र पछि फर्काउन सकिन्छ।';

  @override
  String get deleteConfirm => 'यो फिर्ता गर्न सकिँदैन भन्ने मैले बुझेँ';

  @override
  String get deleteButton => 'सबै मेटाउनुहोस्';

  @override
  String get deleteBackupFirst => 'पहिले ब्याकअप बनाउनुहोस्';

  @override
  String get deleteWorking => 'मेटाउँदै…';

  @override
  String deleteFailed(String steps) {
    return 'केही डाटा मेटाउन सकिएन ($steps)। फेरि प्रयास गर्नुहोस्, वा सबै हटाउन तिथि अनइन्स्टल गर्नुहोस्।';
  }
}
