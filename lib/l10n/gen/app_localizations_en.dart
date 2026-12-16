// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tithi';

  @override
  String get navToday => 'Today';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navSettings => 'Settings';

  @override
  String get actionNext => 'Next';

  @override
  String get actionBack => 'Back';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionDone => 'Done';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionSave => 'Save';

  @override
  String get onboardingWelcomeTitle => 'Welcome to Tithi';

  @override
  String get onboardingWelcomeBody =>
      'A calm, private space to understand your cycle.';

  @override
  String get onboardingPrivacyOnDevice =>
      'Your data stays on this phone, encrypted.';

  @override
  String get onboardingPrivacyNoAccount => 'No account, no ads, no trackers.';

  @override
  String get onboardingDisclaimer =>
      'Tithi is for information only. It is not a diagnosis and not a method of contraception.';

  @override
  String get onboardingGetStarted => 'Get started';

  @override
  String get onboardingSkipSetup => 'Skip setup';

  @override
  String get onboardingLastPeriodTitle => 'When did your last period start?';

  @override
  String get onboardingLastPeriodHint =>
      'An estimate is fine. You can change it later.';

  @override
  String get onboardingPickDate => 'Choose a date';

  @override
  String get onboardingDontRemember => 'I don\'t remember';

  @override
  String get onboardingCycleTitle => 'How long is your cycle, usually?';

  @override
  String get onboardingCycleHint =>
      'From the first day of one period to the first day of the next. Not sure? Keep 28: Tithi learns from what you log.';

  @override
  String get onboardingPeriodLengthLabel => 'Period length';

  @override
  String get onboardingCycleLengthLabel => 'Cycle length';

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get onboardingGoalTitle => 'What brings you to Tithi?';

  @override
  String get onboardingGoalHint =>
      'This changes tips and predictions. You can switch any time.';

  @override
  String get onboardingFinish => 'Start using Tithi';

  @override
  String decreaseLabel(String label) {
    return 'Decrease $label';
  }

  @override
  String increaseLabel(String label) {
    return 'Increase $label';
  }

  @override
  String get lifeStageTrack => 'Track my cycle';

  @override
  String get lifeStageTryingToConceive => 'Trying to conceive';

  @override
  String get lifeStagePregnancy => 'Pregnant';

  @override
  String get lifeStagePostpartum => 'Postpartum';

  @override
  String get lifeStagePerimenopause => 'Perimenopause';

  @override
  String get lifeStageMenopause => 'Menopause';

  @override
  String get phaseMenstrual => 'Menstrual phase';

  @override
  String get phaseFollicular => 'Follicular phase';

  @override
  String get phaseOvulatory => 'Ovulatory phase';

  @override
  String get phaseLuteal => 'Luteal phase';

  @override
  String cycleDay(int day) {
    return 'Day $day';
  }

  @override
  String moonSemantics(int day, String phase) {
    return 'Cycle day $day, $phase';
  }

  @override
  String get homeNextPeriodTitle => 'Next period';

  @override
  String homeNextPeriodRange(String start, String end) {
    return 'Likely $start – $end';
  }

  @override
  String homeNextPeriodInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In about $count days',
      one: 'In about 1 day',
      zero: 'Could start today',
    );
    return '$_temp0';
  }

  @override
  String get confidenceLow => 'Low confidence';

  @override
  String get confidenceMedium => 'Medium confidence';

  @override
  String get confidenceHigh => 'High confidence';

  @override
  String whyBasedOnCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Based on your last $count cycles.',
      two: 'Based on your last 2 cycles and the length you entered.',
      one: 'Based on your last cycle and the length you entered.',
    );
    return '$_temp0';
  }

  @override
  String get whyColdStart =>
      'Based on the cycle length you entered. Predictions get more personal after 3 cycles.';

  @override
  String get whyIrregular => 'Your recent cycles vary, so the range is wider.';

  @override
  String homeLateTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Your period is $_temp0 later than expected';
  }

  @override
  String get homeLateBody =>
      'Cycles naturally vary. If you\'re concerned, or this keeps happening, consider talking to a doctor. This is not a diagnosis.';

  @override
  String get homeNoDataTitle => 'Log your period to begin';

  @override
  String get homeNoDataBody =>
      'Tap \"Log today\" or pick a day in the calendar. Predictions appear after your first logged period.';

  @override
  String get homePausedTitle => 'Predictions are paused';

  @override
  String get homePausedBody =>
      'Period predictions pause during pregnancy and postpartum. You can still log how you feel.';

  @override
  String get homeMenopauseTitle => 'Menopause mode';

  @override
  String get homeMenopauseBody =>
      'Tithi won\'t predict periods. You can still log symptoms and any bleeding.';

  @override
  String get homeFertileTitle => 'Fertile window (estimate)';

  @override
  String homeFertileRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get homeFertileDisclaimer =>
      'An estimate only. Not a method of contraception.';

  @override
  String get homeTipTitle => 'For this phase';

  @override
  String get homeLogToday => 'Log today';

  @override
  String get homeEditToday => 'Edit today\'s log';

  @override
  String get tipCategoryMove => 'Move';

  @override
  String get tipCategoryNourish => 'Nourish';

  @override
  String get tipCategoryFocus => 'Focus';

  @override
  String get tipCategorySocial => 'Social energy';

  @override
  String get tipMenstrualMove =>
      'Gentle movement like walking, stretching or yoga can feel good. Rest is productive too.';

  @override
  String get tipMenstrualNourish =>
      'Warm meals, water and iron-rich foods such as lentils and leafy greens.';

  @override
  String get tipMenstrualFocus =>
      'A good time to reflect, review and plan rather than start big new things.';

  @override
  String get tipMenstrualSocial =>
      'It\'s okay to keep plans small and say no to extra commitments.';

  @override
  String get tipFollicularMove =>
      'Energy often rises: try something new or build up intensity.';

  @override
  String get tipFollicularNourish =>
      'Fresh, colourful foods and protein to support rising energy.';

  @override
  String get tipFollicularFocus =>
      'Curiosity tends to be high: start projects and learn new skills.';

  @override
  String get tipFollicularSocial =>
      'A natural time to reach out, meet people and make plans.';

  @override
  String get tipOvulatoryMove =>
      'Many people feel strongest now: a good time for your harder workouts.';

  @override
  String get tipOvulatoryNourish =>
      'Fibre-rich vegetables and plenty of water.';

  @override
  String get tipOvulatoryFocus =>
      'Communication often flows: presentations, conversations, pitching ideas.';

  @override
  String get tipOvulatorySocial =>
      'Social energy usually peaks: enjoy time with others.';

  @override
  String get tipLutealMove =>
      'Steady, moderate movement; ease off as your period approaches.';

  @override
  String get tipLutealNourish =>
      'Regular meals with complex carbs, and magnesium-rich foods like nuts and seeds.';

  @override
  String get tipLutealFocus =>
      'Good for finishing tasks, organising and detail work.';

  @override
  String get tipLutealSocial =>
      'Protect quiet time; cosy plans can feel better than big ones.';

  @override
  String get logTitleToday => 'Today';

  @override
  String get logFlowTitle => 'Flow';

  @override
  String get flowNone => 'None';

  @override
  String get flowSpotting => 'Spotting';

  @override
  String get flowLight => 'Light';

  @override
  String get flowMedium => 'Medium';

  @override
  String get flowHeavy => 'Heavy';

  @override
  String get flowVeryHeavy => 'Very heavy';

  @override
  String get logMoodTitle => 'Mood';

  @override
  String get mood1 => 'Very low';

  @override
  String get mood2 => 'Low';

  @override
  String get mood3 => 'Okay';

  @override
  String get mood4 => 'Good';

  @override
  String get mood5 => 'Great';

  @override
  String get logEnergyTitle => 'Energy';

  @override
  String get energy1 => 'Exhausted';

  @override
  String get energy2 => 'Tired';

  @override
  String get energy3 => 'Steady';

  @override
  String get energy4 => 'Energetic';

  @override
  String get energy5 => 'Full of energy';

  @override
  String get logSymptomsTitle => 'Symptoms';

  @override
  String get logPainMap => 'Pain map';

  @override
  String logPainMapCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count areas marked',
      one: '1 area marked',
      zero: 'Tap to mark where it hurts',
    );
    return '$_temp0';
  }

  @override
  String get logNotesTitle => 'Notes';

  @override
  String get logNotesHint => 'Anything else about today?';

  @override
  String get logSaveFailed => 'Couldn\'t save that change. Please try again.';

  @override
  String get symptom_cramps => 'Cramps';

  @override
  String get symptom_headache => 'Headache';

  @override
  String get symptom_back_pain => 'Back pain';

  @override
  String get symptom_breast_tenderness => 'Breast tenderness';

  @override
  String get symptom_joint_pain => 'Joint pain';

  @override
  String get symptom_bloating => 'Bloating';

  @override
  String get symptom_nausea => 'Nausea';

  @override
  String get symptom_constipation => 'Constipation';

  @override
  String get symptom_diarrhea => 'Diarrhoea';

  @override
  String get symptom_cravings => 'Cravings';

  @override
  String get symptom_acne => 'Acne';

  @override
  String get symptom_oily_skin => 'Oily skin';

  @override
  String get symptom_dry_skin => 'Dry skin';

  @override
  String get symptom_fatigue => 'Fatigue';

  @override
  String get symptom_dizziness => 'Dizziness';

  @override
  String get symptom_hot_flashes => 'Hot flashes';

  @override
  String get symptom_night_sweats => 'Night sweats';

  @override
  String get symptom_insomnia => 'Trouble sleeping';

  @override
  String get painMapTitle => 'Where does it hurt?';

  @override
  String get painFront => 'Front';

  @override
  String get painBack => 'Back';

  @override
  String painIntensity(int value) {
    return 'Intensity: $value of 10';
  }

  @override
  String get painSelectRegion => 'Tap an area of the body.';

  @override
  String painRegionSemantics(String region, String state) {
    return '$region, $state';
  }

  @override
  String get painNotMarked => 'not marked';

  @override
  String painMarked(int value) {
    return 'pain $value of 10';
  }

  @override
  String get region_head => 'Head';

  @override
  String get region_chest => 'Chest';

  @override
  String get region_upperAbdomen => 'Upper abdomen';

  @override
  String get region_lowerAbdomenLeft => 'Lower abdomen, left';

  @override
  String get region_lowerAbdomenCenter => 'Lower abdomen, centre';

  @override
  String get region_lowerAbdomenRight => 'Lower abdomen, right';

  @override
  String get region_pelvis => 'Pelvis';

  @override
  String get region_thighs => 'Thighs';

  @override
  String get region_upperBack => 'Upper back';

  @override
  String get region_lowerBack => 'Lower back';

  @override
  String get region_buttocks => 'Buttocks';

  @override
  String get region_legs => 'Legs';

  @override
  String get calendarPrevMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get legendPeriod => 'Period';

  @override
  String get legendPredicted => 'Predicted period';

  @override
  String get legendFertile => 'Fertile window (estimate)';

  @override
  String get legendToday => 'Today';

  @override
  String get legendLogged => 'Something logged';

  @override
  String get semPeriod => 'period';

  @override
  String get semPredicted => 'predicted period';

  @override
  String get semFertile => 'fertile window estimate';

  @override
  String get semToday => 'today';

  @override
  String get semLogged => 'has a log';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsCycle => 'Your cycle';

  @override
  String get settingsTypicalCycle => 'Typical cycle length';

  @override
  String get settingsTypicalPeriod => 'Typical period length';

  @override
  String get settingsLifeStage => 'Mode';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyBody =>
      'Everything you log stays on this phone in an encrypted database. Tithi has no account, no ads and no trackers, and sends nothing over the internet.';

  @override
  String get settingsDisclaimerTitle => 'Medical disclaimer';

  @override
  String get settingsDisclaimerBody =>
      'Tithi is for information and self-tracking only. It does not diagnose, treat or prevent any condition. It is not a method of contraception. Talk to a qualified health professional about your health.';

  @override
  String get symptom_irritability => 'Irritability';

  @override
  String get symptom_anxiety => 'Anxiety or tension';

  @override
  String get symptom_low_mood => 'Low mood';

  @override
  String get symptom_mood_swings => 'Mood swings';

  @override
  String get symptom_overwhelmed => 'Feeling overwhelmed';

  @override
  String get symptom_poor_concentration => 'Hard to concentrate';

  @override
  String get symptom_pelvic_pain => 'Pelvic pain';

  @override
  String get symptom_painful_sex => 'Pain during sex';

  @override
  String get symptom_painful_bowel_movements => 'Painful bowel movements';

  @override
  String get symptom_clots => 'Clots';

  @override
  String get symptom_vaginal_dryness => 'Vaginal dryness';

  @override
  String get symptom_excess_hair_growth => 'Extra hair growth';

  @override
  String get symptom_hair_thinning => 'Hair thinning';

  @override
  String get categoryPain => 'Pain';

  @override
  String get categoryDigestion => 'Digestion and appetite';

  @override
  String get categorySkin => 'Skin and hair';

  @override
  String get categoryBody => 'Body';

  @override
  String get categoryMood => 'Mood and mind';

  @override
  String get categoryOther => 'Your own';

  @override
  String get symptomHint =>
      'Tap once for mild, again for moderate, again for severe, and once more to clear.';

  @override
  String get symptomAdd => 'Add your own';

  @override
  String get symptomAddTitle => 'Add a symptom';

  @override
  String get symptomAddName => 'Name';

  @override
  String get symptomAddGroup => 'Group';

  @override
  String get symptomAddNameRequired => 'Enter a name';

  @override
  String get symptomSeverityMild => 'mild';

  @override
  String get symptomSeverityModerate => 'moderate';

  @override
  String get symptomSeveritySevere => 'severe';

  @override
  String symptomChipSemantics(String symptom, String state) {
    return '$symptom, $state';
  }

  @override
  String get symptomNotLogged => 'not logged';

  @override
  String get logMoreTitle => 'More details';

  @override
  String get logSleepTitle => 'Sleep';

  @override
  String get logSleepHours => 'Hours slept';

  @override
  String logSleepHoursValue(String hours) {
    return '$hours h';
  }

  @override
  String get logSleepQuality => 'Sleep quality';

  @override
  String get sleepQuality1 => 'Very poor';

  @override
  String get sleepQuality2 => 'Poor';

  @override
  String get sleepQuality3 => 'Okay';

  @override
  String get sleepQuality4 => 'Good';

  @override
  String get sleepQuality5 => 'Great';

  @override
  String get logStressTitle => 'Stress';

  @override
  String get logLibidoTitle => 'Sex drive';

  @override
  String get level1 => 'Very low';

  @override
  String get level2 => 'Low';

  @override
  String get level3 => 'Medium';

  @override
  String get level4 => 'High';

  @override
  String get level5 => 'Very high';

  @override
  String get logDischargeTitle => 'Discharge';

  @override
  String get dischargeNone => 'None';

  @override
  String get dischargeDry => 'Dry';

  @override
  String get dischargeSticky => 'Sticky';

  @override
  String get dischargeCreamy => 'Creamy';

  @override
  String get dischargeWatery => 'Watery';

  @override
  String get dischargeEggWhite => 'Egg white';

  @override
  String get dischargeUnusual => 'Unusual colour or smell';

  @override
  String get logBbtTitle => 'Basal body temperature';

  @override
  String get logBbtHint =>
      'Taken first thing in the morning, before getting up';

  @override
  String logBbtInvalid(String min, String max) {
    return 'Enter a temperature from $min to $max';
  }

  @override
  String get logBbtClear => 'Clear temperature';

  @override
  String get logOvulationTestTitle => 'Ovulation test';

  @override
  String get ovulationNegative => 'Negative';

  @override
  String get ovulationPositive => 'Positive';

  @override
  String get ovulationPeak => 'Peak';

  @override
  String get logProductsTitle => 'Period products';

  @override
  String get productPad => 'Pads';

  @override
  String get productTampon => 'Tampons';

  @override
  String get productCup => 'Cup';

  @override
  String get productDisc => 'Disc';

  @override
  String get productPeriodUnderwear => 'Period underwear';

  @override
  String get productLiner => 'Liners';

  @override
  String get settingsTemperature => 'Temperature unit';

  @override
  String get unitCelsius => '°C';

  @override
  String get unitFahrenheit => '°F';

  @override
  String get settingsConditions => 'Health conditions';

  @override
  String get settingsConditionsHint =>
      'Optional. Changes which notes and limits Tithi uses, for example how long a cycle can be before it is called late. Your logs are never changed.';

  @override
  String get conditionPcos => 'PCOS';

  @override
  String get conditionEndometriosis => 'Endometriosis';

  @override
  String get conditionFibroids => 'Fibroids';

  @override
  String get conditionPerimenopause => 'Perimenopause';

  @override
  String get conditionMenopause => 'Menopause';

  @override
  String get noticeTitle => 'Worth knowing';

  @override
  String get noticeUrgentTitle => 'Please check this';

  @override
  String get noticeNotDiagnosis => 'This is not a diagnosis.';

  @override
  String noticeLongPeriod(int days) {
    return 'Your last period lasted $days days. Bleeding for more than a week is worth mentioning to a doctor.';
  }

  @override
  String noticeVeryHeavyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You logged $count very heavy days this period.',
      one: 'You logged 1 very heavy day this period.',
    );
    return '$_temp0 Very heavy bleeding is worth mentioning to a doctor.';
  }

  @override
  String noticeManyProducts(int count) {
    return 'You logged $count period products in one day. If you are soaking through a product every hour or two, please talk to a doctor.';
  }

  @override
  String noticeSeverePain(int count) {
    return 'You logged severe pain on $count days this cycle. Pain that gets in the way of daily life is worth talking to a doctor about.';
  }

  @override
  String noticeCyclesShort(int days) {
    return 'Two of your last three cycles were shorter than $days days. Consider mentioning this to a doctor.';
  }

  @override
  String noticeCyclesLong(int days) {
    return 'Two of your last three cycles were longer than $days days. Consider mentioning this to a doctor.';
  }

  @override
  String noticeNoPeriod(int days) {
    return 'It has been $days days since your last period started. If you could be pregnant, a test can tell you; otherwise consider talking to a doctor.';
  }

  @override
  String noticeMenopauseMilestone(int days) {
    return 'It has been $days days since your last period. Twelve months without a period is how menopause is usually recognised. A doctor can talk it through with you.';
  }

  @override
  String get noticeBleedingInPregnancy =>
      'You logged bleeding. Bleeding during pregnancy should always be checked: please contact your midwife or doctor.';

  @override
  String get noticeBleedingAfterMenopause =>
      'You logged bleeding. Bleeding after menopause should always be checked by a doctor.';

  @override
  String noticeTtcCheckIn(int months) {
    return 'You have been trying for about $months months. Many people talk to a doctor after 12 months of trying, or after 6 months if they are 35 or older.';
  }

  @override
  String get pmsTitle => 'Before your period';

  @override
  String pmsPattern(int count, int total) {
    return 'In $count of your last $total cycles, your logs show symptoms in the week before your period that ease after it.';
  }

  @override
  String pmsPmddPattern(int count, int total) {
    return 'In $count of your last $total cycles, your logs show strong mood symptoms in the week before your period that ease after it. This pattern can be similar to PMDD. If it affects your daily life, a doctor can help; only a doctor can diagnose PMDD.';
  }

  @override
  String pmsTopSymptoms(String symptoms) {
    return 'Most common: $symptoms';
  }

  @override
  String get pmsHowMeasured =>
      'Compares the 7 days before each period with days 4 to 10 of the cycle.';

  @override
  String pregnancyWeek(int week) {
    return 'Week $week of pregnancy';
  }

  @override
  String pregnancyDue(String date) {
    return 'Estimated due date: $date';
  }

  @override
  String get pregnancyHint =>
      'Counted from the start of your last period. The dates from your midwife or doctor come first.';

  @override
  String postpartumWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks since birth',
      one: '1 week since birth',
      zero: 'Less than a week since birth',
    );
    return '$_temp0';
  }

  @override
  String get postpartumHint =>
      'Bleeding for several weeks after birth is common. If you soak through a pad in an hour or less, contact a doctor straight away.';

  @override
  String get medsTitle => 'Medications and birth control';

  @override
  String get medsSettingsHint =>
      'Pills, patches, rings, injections and supplements';

  @override
  String get medsEmpty =>
      'Nothing added yet. Add a pill, patch, ring, injection or supplement to keep track of doses.';

  @override
  String get medsAdd => 'Add';

  @override
  String get medsAddTitle => 'Add medication';

  @override
  String get medsEditTitle => 'Edit medication';

  @override
  String get medsName => 'Name';

  @override
  String get medsNameRequired => 'Enter a name';

  @override
  String get medsKind => 'Type';

  @override
  String get medKindPill => 'Pill';

  @override
  String get medKindPatch => 'Patch';

  @override
  String get medKindRing => 'Ring';

  @override
  String get medKindInjection => 'Injection';

  @override
  String get medKindSupplement => 'Supplement';

  @override
  String get medKindOther => 'Other';

  @override
  String get medsSchedule => 'Schedule';

  @override
  String get scheduleDaily => 'Every day';

  @override
  String scheduleCyclic(int active, int pause) {
    return '$active days on, $pause days off';
  }

  @override
  String scheduleEveryNDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Every $days days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get scheduleAsNeeded => 'When needed';

  @override
  String medsTime(String time) {
    return 'Time: $time';
  }

  @override
  String get medsInterval => 'Every how many days';

  @override
  String get medsActiveDays => 'Days on';

  @override
  String get medsBreakDays => 'Days off';

  @override
  String medsStarts(String date) {
    return 'Starts: $date';
  }

  @override
  String get medsToday => 'Today';

  @override
  String get medsNothingDue => 'Nothing due today.';

  @override
  String get medsTaken => 'Taken';

  @override
  String get medsSkipped => 'Skipped';

  @override
  String get medsUndo => 'Undo';

  @override
  String get medsStop => 'Stop tracking';

  @override
  String get medsStopped => 'Stopped';

  @override
  String get medsAllTitle => 'All medications';

  @override
  String medsDoseSemantics(String name, String state) {
    return '$name: $state';
  }

  @override
  String get medsNotMarked => 'not marked yet';

  @override
  String noticeCyclesVary(int days) {
    return 'Your recent cycles varied by $days days. Cycles that vary this much are worth mentioning to a doctor.';
  }

  @override
  String get navPlanner => 'Planner';

  @override
  String get navInsights => 'Insights';

  @override
  String get notifChannelName => 'Reminders';

  @override
  String get notifChannelDescription =>
      'Period, fertile window, medication and product reminders you set up in Tithi.';

  @override
  String get notifDiscreetTitle => 'Tithi';

  @override
  String get notifDiscreetBody => 'You have a reminder.';

  @override
  String get notifPeriodTitle => 'Period coming up';

  @override
  String notifPeriodBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your period may start in about $days days.',
      one: 'Your period may start tomorrow.',
      zero: 'Your period may start today.',
    );
    return '$_temp0';
  }

  @override
  String get notifFertileTitle => 'Fertile window';

  @override
  String notifFertileBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your estimated fertile window starts in $days days.',
      one: 'Your estimated fertile window starts tomorrow.',
      zero: 'Your estimated fertile window starts today.',
    );
    return '$_temp0 It is an estimate, not a method of contraception.';
  }

  @override
  String notifMedicationTitle(String name) {
    return 'Time for $name';
  }

  @override
  String get notifMedicationBody => 'Open Tithi to mark it taken.';

  @override
  String get notifProductTitle => 'Time to check your period product';

  @override
  String notifProductBody(int hours) {
    return 'It has been about $hours hours. Changing regularly helps prevent irritation and infection.';
  }

  @override
  String get notifTestTitle => 'Test reminder';

  @override
  String get notifTestBody => 'Reminders from Tithi will look like this.';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersIntro =>
      'Reminders are off until you turn them on. They are worked out on your phone; nothing is sent anywhere.';

  @override
  String get reminderPeriod => 'Period';

  @override
  String get reminderPeriodHint => 'Before your next predicted period';

  @override
  String get reminderFertile => 'Fertile window';

  @override
  String get reminderFertileHint =>
      'Before your estimated fertile window. Not a method of contraception.';

  @override
  String get reminderMedication => 'Medications';

  @override
  String get reminderMedicationHint =>
      'At each medication\'s own time, set in Medications';

  @override
  String get reminderProduct => 'Product change';

  @override
  String get reminderProductHint =>
      'A few hours after you log a pad, tampon, cup or other product today';

  @override
  String get reminderTime => 'Time';

  @override
  String reminderDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
      zero: 'On the day',
    );
    return '$_temp0';
  }

  @override
  String reminderAfterHours(int hours) {
    return 'After $hours hours';
  }

  @override
  String get reminderPermissionDenied =>
      'Notifications are turned off for Tithi. Turn them on in your phone\'s settings to get reminders.';

  @override
  String get reminderSyncError =>
      'Reminders could not be scheduled. Tithi will try again the next time you open it.';

  @override
  String get reminderNotPredicting =>
      'Period and fertile window reminders are paused while Tithi is not predicting periods (for example in pregnancy or menopause mode).';

  @override
  String get reminderExactTitle => 'Exact medication times';

  @override
  String get reminderExactBody =>
      'To save battery, Android may deliver reminders a few minutes late. Allow exact alarms so medication reminders arrive on time.';

  @override
  String get reminderExactAllow => 'Allow';

  @override
  String get reminderTest => 'Send a test reminder';

  @override
  String get reminderTestSent => 'Test reminder sent.';

  @override
  String get reminderBatteryTitle => 'If reminders don\'t arrive';

  @override
  String get reminderBatteryBody =>
      'Some phones stop apps in the background to save battery. If reminders are late or missing, set Tithi\'s battery use to Unrestricted in your phone\'s settings.';

  @override
  String get settingsRemindersHint =>
      'Period, fertile window, medications, products';

  @override
  String get settingsDiscreet => 'Discreet mode';

  @override
  String get settingsDiscreetHint =>
      'Notifications and the home-screen widget never mention periods, cycles or medication names.';

  @override
  String get insightsTitle => 'Insights';

  @override
  String get insightsIntro =>
      'Patterns from your own logs. Each one shows how sure it is and how much data it uses.';

  @override
  String get insightsCycles => 'Your cycles';

  @override
  String insightsCycleAverage(int days) {
    return 'Average cycle: $days days';
  }

  @override
  String insightsCycleRange(int shortest, int longest) {
    return 'Shortest $shortest days, longest $longest days';
  }

  @override
  String insightsPeriodAverage(int days) {
    return 'Average period: $days days';
  }

  @override
  String get insightsCyclesSteady =>
      'Your cycle lengths have been fairly steady.';

  @override
  String insightsCyclesVary(int days) {
    return 'Your cycle lengths vary by $days days. Some variation is common; cycles that often vary by more than 7 to 9 days are worth mentioning to a doctor.';
  }

  @override
  String insightsBasedOnCycles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Based on $count cycles',
      one: 'Based on 1 cycle',
    );
    return '$_temp0';
  }

  @override
  String insightsBasedOnDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Based on $count logged days',
      one: 'Based on 1 logged day',
    );
    return '$_temp0';
  }

  @override
  String insightsNeedsCycles(int have, int need) {
    return 'Needs $need finished cycles; you have $have so far. Keep logging your periods.';
  }

  @override
  String insightsNeedsDays(int have, int need) {
    return 'Needs $need logged days across at least 2 finished cycles; you have $have so far.';
  }

  @override
  String get insightsSymptomTiming => 'Symptom timing';

  @override
  String insightsSymptomInPhase(
    String symptom,
    String phase,
    int count,
    int total,
  ) {
    return '$symptom: mostly in the $phase ($count of $total cycles)';
  }

  @override
  String get insightsNoSymptomTiming =>
      'No symptom clearly follows your cycle yet.';

  @override
  String get insightsMood => 'Mood across your cycle';

  @override
  String get insightsEnergy => 'Energy across your cycle';

  @override
  String insightsLowHigh(String lowest, String highest) {
    return 'Usually lowest in the $lowest and highest in the $highest.';
  }

  @override
  String get insightsSteady => 'Fairly steady across your cycle.';

  @override
  String insightsPhaseAverage(String phase, String value) {
    return '$phase: $value out of 5';
  }

  @override
  String get insightsNoPms =>
      'Your logs show no clear pattern of symptoms in the week before your period.';

  @override
  String get insightsHowMeasured =>
      'How this works: the phases of past cycles are estimated from your logged period starts, with ovulation about 14 days before the next period. Only finished cycles are used.';

  @override
  String get plannerTitle => 'Planner';

  @override
  String get plannerIntro =>
      'Plan around your cycle. Phases are estimates, and everyone is different.';

  @override
  String get plannerNoForecast =>
      'Phases show here when Tithi can predict your cycle.';

  @override
  String get plannerToday => 'Today';

  @override
  String get plannerPeriodLikely => 'period likely';

  @override
  String get plannerFertile => 'fertile window (estimate)';

  @override
  String get plannerRough => 'rough estimate';

  @override
  String get plannerLater => 'Later';

  @override
  String get plannerAdd => 'Add plan';

  @override
  String plannerAddOn(String date) {
    return 'Add a plan on $date';
  }

  @override
  String get plannerEdit => 'Edit plan';

  @override
  String get plannerWhat => 'What';

  @override
  String get plannerTitleRequired => 'Give your plan a name.';

  @override
  String get plannerDay => 'Day';

  @override
  String get plannerNotes => 'Notes (optional)';

  @override
  String get plannerSave => 'Save';

  @override
  String get plannerDelete => 'Delete plan';

  @override
  String get plannerGoodDays => 'Days that often suit this';

  @override
  String get planCategoryWorkout => 'Workout';

  @override
  String get planCategoryWork => 'Work';

  @override
  String get planCategorySocial => 'Social';

  @override
  String get planCategorySelfCare => 'Self-care';

  @override
  String get planCategoryTravel => 'Travel';

  @override
  String get planCategoryOther => 'Other';

  @override
  String get planWhyWorkout =>
      'Energy is often higher in the follicular and ovulatory phases.';

  @override
  String get planWhyWork =>
      'Focus and energy are often higher in the follicular and ovulatory phases.';

  @override
  String get planWhySocial => 'Many people feel most social around ovulation.';

  @override
  String get planWhySelfCare =>
      'Rest often helps most around your period and late in the luteal phase.';

  @override
  String get planWhyTravel => 'Days outside your predicted period.';

  @override
  String get planWhyPersonal => 'Based on your own energy logs.';

  @override
  String get widgetFallback => 'Open Tithi to log today';

  @override
  String widgetCycleDay(int day) {
    return 'Cycle day $day';
  }

  @override
  String widgetDiscreetDay(int day) {
    return 'Day $day';
  }

  @override
  String widgetPhaseLine(String phase, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$phase · period in about $days days',
      one: '$phase · period may start tomorrow',
      zero: '$phase · period may start today',
    );
    return '$_temp0';
  }

  @override
  String widgetPeriodLine(int day) {
    return 'Period · day $day';
  }

  @override
  String get widgetPeriodExpected => 'Period expected';
}
