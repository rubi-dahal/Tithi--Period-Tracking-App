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
  String get onboardingNameTitle => 'What should we call you?';

  @override
  String get onboardingNameHint =>
      'Used only to greet you in the app. It stays on this phone and never appears in notifications or the widget.';

  @override
  String get onboardingNameSkip => 'Skip';

  @override
  String get nameLabel => 'Your name';

  @override
  String get nameHelper => 'Optional';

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
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get greetingNight => 'Good night';

  @override
  String greetingWithName(String greeting, String name) {
    return '$greeting, $name';
  }

  @override
  String get todayCardLabel => 'Today';

  @override
  String get lateAskTitle => 'Is your period here?';

  @override
  String lateAskBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'It was expected about $count days ago.',
      one: 'It was expected about 1 day ago.',
    );
    return '$_temp0';
  }

  @override
  String lateAskBodyDiscreet(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'About $count days past the usual date.',
      one: 'About 1 day past the usual date.',
    );
    return '$_temp0';
  }

  @override
  String get lateAskTitleDiscreet => 'Has it started?';

  @override
  String get lateYesToday => 'Yes, it started today';

  @override
  String get lateYesEarlier => 'It started earlier';

  @override
  String get lateNotYet => 'Not yet';

  @override
  String get lateTomorrow => 'Remind me tomorrow';

  @override
  String get lateEarlierHelp => 'When did it start?';

  @override
  String get lateSaved => 'Saved. Your predictions are updated.';

  @override
  String get lateNotYetDone => 'Okay. Tithi will ask again in 2 days.';

  @override
  String get lateTomorrowDone => 'Okay. Tithi will ask again tomorrow.';

  @override
  String get lateInfoTitle => 'Cycles can be late for many reasons';

  @override
  String get lateInfoBody =>
      'Stress, poor sleep, travel, illness, changes in weight or exercise, hormones and pregnancy can all delay a period. If you could be pregnant, a home pregnancy test can tell you. If your period is often late or doesn\'t come, consider talking to a doctor. This is not a diagnosis.';

  @override
  String get lateInfoAsk => 'Ask Tithi about this';

  @override
  String get lateInfoShow => 'Learn more';

  @override
  String get todayLogTitle => 'How are you today?';

  @override
  String get todayLogBody => 'Log your flow, mood or symptoms in a few taps.';

  @override
  String get todayLogBodyDiscreet => 'Add today\'s notes in a few taps.';

  @override
  String get todayLoggedLink => 'Edit today\'s log';

  @override
  String todayMedTitle(String name) {
    return '$name is due today';
  }

  @override
  String get todayMedTitleDiscreet => 'Something to take today';

  @override
  String get todayMedTaken => 'Mark as taken';

  @override
  String get todayMedDone => 'Marked as taken.';

  @override
  String get todayTipDiscreet =>
      'Drink some water, move a little and rest when you can.';

  @override
  String get todayNewTitle => 'Welcome to Tithi';

  @override
  String get todayNewBody =>
      'Add the first day of your last period to see your cycle day and predictions.';

  @override
  String get todayNewBodyDiscreet => 'Add your first date to get started.';

  @override
  String get todayNewButton => 'Add a period';

  @override
  String get todayNewButtonDiscreet => 'Add a date';

  @override
  String get todayPausedBody => 'Log how you feel whenever you like.';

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
  String get calendarAddPeriod => 'Add period';

  @override
  String get calendarChooseMonth => 'choose a month';

  @override
  String get calendarThisMonth => 'This month';

  @override
  String get dayActionLog => 'Log this day';

  @override
  String get dayActionEditPeriod => 'Edit this period';

  @override
  String get dayActionStart => 'Period started this day';

  @override
  String get dayActionEnd => 'Period ended this day';

  @override
  String get periodAddTitle => 'Add period';

  @override
  String get periodEditTitle => 'Edit period';

  @override
  String get periodEditorIntro =>
      'Add any past period, even from earlier years. Predictions update as soon as you save.';

  @override
  String get periodStartLabel => 'Started';

  @override
  String get periodEndLabel => 'Ended';

  @override
  String get periodOngoing => 'Still going';

  @override
  String get periodOngoingHint => 'No end date yet';

  @override
  String periodLength(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String periodLengthSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days so far',
      one: 'Day 1 so far',
    );
    return '$_temp0';
  }

  @override
  String get periodProblemEndBeforeStart =>
      'The end can\'t be before the start.';

  @override
  String get periodProblemStartInFuture => 'The start can\'t be in the future.';

  @override
  String get periodProblemEndInFuture =>
      'The end can\'t be in the future. If it\'s still going, turn on Still going.';

  @override
  String get periodProblemOngoingNotLatest =>
      'Only your most recent period can still be going. Please add an end date.';

  @override
  String get periodWarningLong =>
      'That\'s longer than 10 days. You can still save it. If bleeding often lasts this long, it\'s worth mentioning to a doctor.';

  @override
  String get periodOverlapNote =>
      'This overlaps a period you already logged. Saving will offer to merge them.';

  @override
  String get periodMergeTitle => 'Merge periods?';

  @override
  String periodMergeBody(int count, String range) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count periods you logged',
      one: 'a period you logged',
    );
    return 'This overlaps $_temp0. Merge them into one period: $range?';
  }

  @override
  String get periodMerge => 'Merge';

  @override
  String periodRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String periodOngoingRange(String start) {
    return '$start, still going';
  }

  @override
  String get periodOrphanTitle => 'Clear flow outside the new dates?';

  @override
  String periodOrphanBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days that are',
      one: '1 day that is',
    );
    return 'You logged bleeding on $_temp0 no longer in this period. Clear the flow there? Everything else you logged stays.';
  }

  @override
  String get periodOrphanKeep => 'Keep';

  @override
  String get periodOrphanClear => 'Clear';

  @override
  String get periodDelete => 'Delete period';

  @override
  String get periodDeleteTitle => 'Delete this period?';

  @override
  String periodDeleteBody(String range) {
    return '$range. Predictions will update.';
  }

  @override
  String periodDeleteClearFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'those $count days',
      one: 'that day',
    );
    return 'Also clear the flow logged on $_temp0';
  }

  @override
  String get periodSaved => 'Period saved. Predictions updated.';

  @override
  String get periodDeleted => 'Period deleted. Predictions updated.';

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
  String get settingsPalette => 'Colour';

  @override
  String get settingsPaletteHint => 'One soft colour in light and deep tones.';

  @override
  String get paletteDustyRose => 'Dusty Rose';

  @override
  String get palettePlum => 'Plum';

  @override
  String get paletteLavender => 'Lavender';

  @override
  String get settingsName => 'Your name';

  @override
  String get settingsNameNone => 'Not set. Tap to add one';

  @override
  String get settingsNameRemove => 'Remove name';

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
  String get settingsWeight => 'Track weight';

  @override
  String get settingsWeightHint =>
      'Optional and off unless you turn it on. Your weights stay on this phone.';

  @override
  String get settingsWeightUnit => 'Weight unit';

  @override
  String get settingsWeightOpen => 'Weight log and trend';

  @override
  String get unitKg => 'kg';

  @override
  String get unitLb => 'lb';

  @override
  String get weightTitle => 'Weight';

  @override
  String get weightIntro =>
      'Just your own numbers over time. No BMI, no targets unless you set one.';

  @override
  String get weightOff =>
      'Weight tracking is off. Turn it on to log your weight and see how it changes across your cycle.';

  @override
  String get weightTurnOn => 'Turn on weight tracking';

  @override
  String get weightEmpty =>
      'No weights logged yet. Add one whenever you like; there is no need to weigh every day.';

  @override
  String get weightAdd => 'Add weight';

  @override
  String get weightEdit => 'Edit weight';

  @override
  String get weightField => 'Weight';

  @override
  String weightInvalid(String min, String max) {
    return 'Enter a weight from $min to $max';
  }

  @override
  String weightDateLabel(String date) {
    return 'Date: $date';
  }

  @override
  String get weightReplaceNote =>
      'There is already a weight for this day. Saving replaces it.';

  @override
  String get weightDelete => 'Delete weight';

  @override
  String get weightDeleted => 'Weight deleted';

  @override
  String get weightLatest => 'Latest';

  @override
  String weightLatestOn(String date) {
    return 'on $date';
  }

  @override
  String get weightChanges => 'Changes';

  @override
  String weightChangeOver(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last $days days',
      one: 'Last day',
    );
    return '$_temp0';
  }

  @override
  String weightSinceStart(String date) {
    return 'Since your first weight ($date)';
  }

  @override
  String get weightNoChange => 'Not enough weights yet';

  @override
  String get weightTrend => 'Trend';

  @override
  String weightChartLabel(
    int count,
    String from,
    String to,
    String low,
    String high,
  ) {
    return 'Weight chart: $count weights from $from to $to. Lowest $low, highest $high.';
  }

  @override
  String get weightWaterNote =>
      'Weight often goes up a little in the days before a period, mostly from water the body holds. That is common and usually passes once the period starts.';

  @override
  String get weightSharpNote =>
      'Your weight has changed by more than 5% in about a month. If that was not expected, it may be worth mentioning to a doctor.';

  @override
  String get weightPatternTitle => 'Weight and your cycle';

  @override
  String weightPatternRises(String amount, int count, int total) {
    return 'Your weight is usually a little higher in the week before your period: about $amount more than in the days after it, in $count of $total cycles.';
  }

  @override
  String get weightPatternNone =>
      'No clear link between your weight and your cycle so far.';

  @override
  String get weightPatternWhy =>
      'How this works: for each finished cycle, the average of the 7 days before the period is compared with the days between the period and ovulation.';

  @override
  String weightNeedsCycles(int have, int need) {
    return 'Needs weights before and after the period in $need finished cycles; you have $have so far.';
  }

  @override
  String get weightSamePhase => 'Same phase, recent cycles';

  @override
  String get weightSamePhaseHint =>
      'Average weight in each phase, so you can compare like with like.';

  @override
  String weightSamePhaseCycle(String date) {
    return 'Cycle from $date';
  }

  @override
  String get weightGoal => 'Goal';

  @override
  String get weightGoalNone => 'No goal set. A goal is optional.';

  @override
  String weightGoalValue(String goal) {
    return 'Goal: $goal';
  }

  @override
  String weightGoalToGo(String amount) {
    return '$amount to go';
  }

  @override
  String get weightGoalReached => 'Reached';

  @override
  String get weightGoalSet => 'Set goal';

  @override
  String get weightGoalChange => 'Change goal';

  @override
  String get weightGoalRemove => 'Remove goal';

  @override
  String get weightEntries => 'Entries';

  @override
  String get weightInsightCard => 'Weight';

  @override
  String weightInsightLatest(String value) {
    return 'Latest: $value';
  }

  @override
  String get weightInsightNone => 'No weights logged yet';

  @override
  String get logWeightTitle => 'Weight';

  @override
  String get logWeightHint => 'Optional. Clear the field to remove it.';

  @override
  String get reportIncludeWeight => 'Include weight';

  @override
  String get reportIncludeWeightHint =>
      'Adds your weights in this time to the summary. Off unless you choose it.';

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
  String get notifLateTitle => 'Is your period here?';

  @override
  String get notifLateBody =>
      'Tap to log it, or let Tithi know it hasn\'t started yet.';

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
  String get reminderLate => 'Is your period here?';

  @override
  String get reminderLateHint =>
      'Once a day when your period seems late. Stops as soon as you log it.';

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
  String get settingsHaptics => 'Gentle vibrations';

  @override
  String get settingsHapticsHint =>
      'A light tap when you save a log, add a period or flip a switch.';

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
  String get plannerAdd => 'Add plan';

  @override
  String get plannerEdit => 'Edit plan';

  @override
  String get plannerWhat => 'What';

  @override
  String get plannerTitleRequired => 'Give your plan a name.';

  @override
  String get plannerDay => 'Day';

  @override
  String get planNotePeriod => 'Your period may start around then.';

  @override
  String get planNoteFertile =>
      'This may be in your estimated fertile window. It is not a method of contraception.';

  @override
  String get planNoteRough => 'This is a rough estimate.';

  @override
  String get plannerNotes => 'Notes (optional)';

  @override
  String get plannerSave => 'Save';

  @override
  String get plannerDelete => 'Delete plan';

  @override
  String get plannerEmptyTitle => 'No plans yet';

  @override
  String get plannerEmptyBody =>
      'Tap Add plan. When you choose a day, Tithi can suggest days that often suit your plan.';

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

  @override
  String whyPersonal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Personal estimate from your last $count cycles.',
      one: 'Personal estimate from your last cycle.',
    );
    return '$_temp0';
  }

  @override
  String get whyPersonalSignal =>
      'It also uses the ovulation sign you logged this cycle.';

  @override
  String get mlModelTitle => 'How your next period is predicted';

  @override
  String mlModelPersonal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Personal estimate, worked out on your phone from your last $count cycles.',
      one: 'Personal estimate, worked out on your phone from your last cycle.',
    );
    return '$_temp0';
  }

  @override
  String get mlModelSignal =>
      'It also uses the ovulation test or temperature rise you logged this cycle.';

  @override
  String mlModelLuteal(int days) {
    return 'From your past logs, your period usually starts about $days days after ovulation.';
  }

  @override
  String get mlModelColdStart =>
      'Standard estimate: the personal model starts once you have 3 cycles logged.';

  @override
  String get mlModelUnsure =>
      'Standard estimate: your recent cycles vary too much for the personal model to be sure, so Tithi uses the average of your recent cycles.';

  @override
  String get mlModelStandard =>
      'Standard estimate: a weighted average of your recent cycles.';

  @override
  String get mlModelPaused => 'Predictions are paused in your current mode.';

  @override
  String get mlModelNoData => 'Log a period start to get a prediction.';

  @override
  String get mlModelHow =>
      'Both estimates run only on your phone. The personal model is used only when it is sure enough; otherwise the standard estimate is shown.';

  @override
  String get mlUnusualTitle => 'Unusual for you';

  @override
  String get mlUnusualNone =>
      'Your latest cycle and period were within your usual range.';

  @override
  String mlUnusualCycle(int days, String usual) {
    return 'Your last cycle was $days days. Yours are usually $usual days.';
  }

  @override
  String mlUnusualPeriod(int days, String usual) {
    return 'Your last period lasted $days days. Yours usually last $usual days.';
  }

  @override
  String mlUnusualHeavy(int days, String usual) {
    return 'You logged $days heavy days in your last period. You usually log $usual.';
  }

  @override
  String mlRange(int low, int high) {
    return '$low to $high';
  }

  @override
  String get mlUnusualAdvice =>
      'One unusual cycle is often nothing to worry about. If it keeps happening, or you feel unwell, consider talking to a doctor.';

  @override
  String get mlLeadsTitle => 'When symptoms start';

  @override
  String mlLeadDays(String symptom, int days, int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$symptom tends to start about $_temp0 before your period ($count of $total cycles).';
  }

  @override
  String get mlLeadsNone =>
      'No symptom clearly starts at the same time before your period yet.';

  @override
  String get mlLinksTitle => 'Links in your logs';

  @override
  String get mlLinkSleepMoodUp =>
      'On days after more sleep, your mood tends to be better.';

  @override
  String get mlLinkSleepMoodDown =>
      'On days after more sleep, your mood tends to be lower.';

  @override
  String get mlLinkSleepEnergyUp =>
      'On days after more sleep, your energy tends to be higher.';

  @override
  String get mlLinkSleepEnergyDown =>
      'On days after more sleep, your energy tends to be lower.';

  @override
  String get mlLinkStressMoodDown =>
      'On more stressful days, your mood tends to be lower.';

  @override
  String get mlLinkStressMoodUp =>
      'On more stressful days, your mood tends to be higher.';

  @override
  String get mlLinkStrong => 'Strong link';

  @override
  String get mlLinkModerate => 'Moderate link';

  @override
  String mlLinkDays(String label, int days) {
    return '$label · $days days';
  }

  @override
  String get mlLinksNone =>
      'No clear links between sleep, stress, mood and energy yet.';

  @override
  String mlLinksNeeds(int have, int need) {
    return 'Needs $need days with sleep or stress logged together with mood or energy; you have $have so far.';
  }

  @override
  String get mlLinksCaution => 'A link is not proof that one causes the other.';

  @override
  String get mlForecastTitle => 'Mood and energy forecast';

  @override
  String get mlMetricMood => 'Mood';

  @override
  String get mlMetricEnergy => 'Energy';

  @override
  String mlForecastGood(String metric, String dates) {
    return '$metric: likely better than usual on $dates';
  }

  @override
  String mlForecastLow(String metric, String dates) {
    return '$metric: may be lower than usual on $dates';
  }

  @override
  String mlForecastSteady(String metric) {
    return '$metric: no clear ups or downs expected in the next 2 weeks.';
  }

  @override
  String mlForecastAccuracy(int percent) {
    return 'Checked on your past cycles: $percent% closer than just using your average.';
  }

  @override
  String mlForecastNeeds(String metric, int have) {
    return '$metric: not enough to forecast yet. It needs at least 20 logs over 3 finished cycles, and must predict your past days better than your average does. You have $have logs so far.';
  }

  @override
  String get mlForecastHow =>
      'A forecast, not a promise: worked out from how your logs change across your cycle.';

  @override
  String get askTitle => 'Ask Tithi';

  @override
  String get askIntro =>
      'Ask about your cycle. Answers are worked out on your phone from your own logs, using simple rules. Nothing is sent anywhere.';

  @override
  String get askOpen => 'Ask a question';

  @override
  String get askOptInTitle => 'Turn on Ask Tithi?';

  @override
  String get askOptInBody =>
      'Ask Tithi answers questions using your own data, on your phone. It does not use the internet and does not keep your questions. It cannot diagnose anything.';

  @override
  String get askTurnOn => 'Turn on';

  @override
  String get askTurnOff => 'Turn off Ask Tithi';

  @override
  String get askHint => 'Type a question';

  @override
  String get askSend => 'Send';

  @override
  String get askSuggestions => 'Try asking';

  @override
  String get askQ_nextPeriod => 'When is my next period?';

  @override
  String get askQ_late => 'Why is my period late?';

  @override
  String get askQ_fertile => 'When is my fertile window?';

  @override
  String get askQ_regularity => 'How regular are my cycles?';

  @override
  String get askQ_patterns => 'What patterns do you see?';

  @override
  String get askQ_mood => 'How might I feel in the next 2 weeks?';

  @override
  String get askQ_doctor => 'What should I tell my doctor?';

  @override
  String get askQ_howItWorks => 'How do you make predictions?';

  @override
  String get askCrisis =>
      'I\'m really sorry you\'re feeling this way. Please reach out now: call your local emergency number, or contact a crisis line or someone you trust. You don\'t have to go through this alone.';

  @override
  String get askUrgent =>
      'That may need urgent care. Please contact a doctor now, or your local emergency number if you feel very unwell. Signs that need help quickly include soaking through a pad or tampon every hour, fainting, severe pain, a high fever, or bleeding during pregnancy.';

  @override
  String askNextPeriod(String start, String end, String confidence) {
    return 'Your next period is likely between $start and $end. Confidence: $confidence.';
  }

  @override
  String get askNoPrediction =>
      'I can\'t predict your next period yet. Log a period start and I\'ll estimate the next one.';

  @override
  String get askPaused =>
      'Predictions are paused in your current mode, so I can\'t estimate your next period.';

  @override
  String askLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your period is about $days days later than the predicted range.',
      one: 'Your period is about 1 day later than the predicted range.',
    );
    return '$_temp0';
  }

  @override
  String askNotLate(String start, String end) {
    return 'Your period isn\'t late: it\'s expected between $start and $end.';
  }

  @override
  String get askLateReasons =>
      'Periods can come late because of stress, illness, travel, changes in weight or exercise, breastfeeding or changes in contraception. If you could be pregnant, a test can tell you. If your periods are often late or stop, consider talking to a doctor.';

  @override
  String askFertile(String start, String end, String ovulation) {
    return 'Your estimated fertile window is $start to $end, with ovulation likely around $ovulation.';
  }

  @override
  String get askNoFertile => 'I can\'t estimate your fertile window right now.';

  @override
  String get askPatternsNone =>
      'I don\'t see clear patterns yet. The more you log, the more I can tell you.';

  @override
  String get askDoctorIntro => 'Things you could mention to your doctor:';

  @override
  String get askDoctorNothing =>
      'Nothing in your logs stands out. Mention anything that worries you, even if it isn\'t here.';

  @override
  String get askHowItWorks =>
      'Tithi predicts from your own period history: a weighted average of your recent cycles, and a small personal model once you have 3 or more cycles. If you log ovulation tests or temperature, it uses those too. Everything runs on your phone; nothing is sent anywhere.';

  @override
  String get askUnknown =>
      'I\'m not sure I understood. Try one of these questions:';

  @override
  String get askDisclaimer =>
      'Tithi is not a doctor, and this is not a diagnosis.';

  @override
  String get askYou => 'You';

  @override
  String get settingsAskTithi => 'Ask Tithi';

  @override
  String get settingsAskTithiHint =>
      'Answers questions from your own data, on your phone';

  @override
  String get settingsAskTipsAgain => 'Show Ask Tithi tips again';

  @override
  String get settingsAskTipsAgainHint =>
      'The suggested questions appear the next time you open Ask Tithi';

  @override
  String get settingsAskTipsAgainDone =>
      'Tips will show the next time you open Ask Tithi.';

  @override
  String get settingsYourData => 'Your data';

  @override
  String get settingsReport => 'Doctor report (PDF)';

  @override
  String get settingsReportHint =>
      'A summary of your cycles, symptoms and medications for a doctor';

  @override
  String get settingsExport => 'Export to a spreadsheet (CSV)';

  @override
  String get settingsExportHint => 'Every logged day in one file';

  @override
  String get settingsImport => 'Import period history (CSV)';

  @override
  String get settingsImportHint => 'From another app or a Tithi export';

  @override
  String get importTitle => 'Import period history';

  @override
  String get importIntro =>
      'Bring in past periods from a CSV file, for example one exported from another app or from Tithi. The file is read on this phone and never uploaded. Nothing already in Tithi is changed.';

  @override
  String get importPick => 'Choose a CSV file';

  @override
  String importLast(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last import: $date, $count periods',
      one: 'Last import: $date, 1 period',
    );
    return '$_temp0';
  }

  @override
  String get importUndo => 'Undo last import';

  @override
  String get importUndoTitle => 'Undo the last import?';

  @override
  String get importUndoBody =>
      'This removes the periods and the flow it added. Anything you have changed or logged yourself since stays.';

  @override
  String get importUndoConfirm => 'Undo import';

  @override
  String get importUndoDone => 'The last import was undone.';

  @override
  String get importErrorEmpty => 'This file is empty.';

  @override
  String get importErrorTooLarge =>
      'This file is too large. Tithi reads CSV files up to 5 MB and 50,000 rows.';

  @override
  String get importErrorMalformed =>
      'This file couldn\'t be read as a CSV file.';

  @override
  String get importErrorOpen => 'The file couldn\'t be opened.';

  @override
  String get importErrorSave =>
      'The import couldn\'t be saved. Nothing was changed.';

  @override
  String importFile(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name: $count rows',
      one: '$name: 1 row',
    );
    return '$_temp0';
  }

  @override
  String get importTithiPreset =>
      'This is Tithi\'s own export: the columns are set for you.';

  @override
  String get importLayout => 'Each row in this file is';

  @override
  String get importLayoutPeriods => 'A period';

  @override
  String get importLayoutDays => 'A day';

  @override
  String get importColStart => 'Start date';

  @override
  String get importColEnd => 'End date (optional)';

  @override
  String get importColDate => 'Date';

  @override
  String get importColFlow => 'Flow (optional)';

  @override
  String get importColPeriod => 'Period yes/no (optional)';

  @override
  String get importColNone => 'Not in this file';

  @override
  String get importNeedFlow =>
      'Pick a flow or a period column, so Tithi can tell which days were period days.';

  @override
  String get importDateFormat => 'Dates';

  @override
  String get importDateAsk =>
      'These dates can be read two ways. Which is right?';

  @override
  String get importDayFirst => 'Day first (31/12/2025)';

  @override
  String get importMonthFirst => 'Month first (12/31/2025)';

  @override
  String get importDateNone =>
      'No dates were recognised in this column. Check the column, or use dates like 2025-12-31.';

  @override
  String importDateRead(String raw, String date) {
    return '$raw → $date';
  }

  @override
  String get importNotADate => 'not a date';

  @override
  String get importPreviewButton => 'Preview';

  @override
  String importWillAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new periods',
      one: '1 new period',
      zero: 'No new periods',
    );
    return '$_temp0';
  }

  @override
  String importWillFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Flow for $count days',
      one: 'Flow for 1 day',
    );
    return '$_temp0';
  }

  @override
  String importRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String importNoEnd(String start) {
    return '$start (no end date)';
  }

  @override
  String importMorePeriods(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'and $count more',
      one: 'and 1 more',
    );
    return '$_temp0';
  }

  @override
  String importFlowKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days already had something logged: your entries are kept.',
      one: '1 day already had something logged: your entry is kept.',
    );
    return '$_temp0';
  }

  @override
  String importUnknownFlow(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flow values weren\'t recognised and were left out.',
      one: '1 flow value wasn\'t recognised and was left out.',
    );
    return '$_temp0';
  }

  @override
  String importEstimated(int days) {
    return 'The newest period has no end date, so it is saved with your typical length ($days days). You can change it in the calendar.';
  }

  @override
  String importSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows skipped',
      one: '1 row skipped',
    );
    return '$_temp0';
  }

  @override
  String importSkipLine(int line, String reason) {
    return 'Line $line: $reason';
  }

  @override
  String get importReasonNoDate => 'no date';

  @override
  String get importReasonBadDate => 'date not recognised';

  @override
  String get importReasonEndBeforeStart => 'ends before it starts';

  @override
  String get importReasonFuture => 'in the future';

  @override
  String get importReasonDuplicateInFile => 'repeats an earlier row';

  @override
  String get importReasonOverlapsInFile => 'overlaps an earlier row';

  @override
  String get importReasonAlreadyInTithi => 'already in Tithi';

  @override
  String get importReasonOverlapsTithi =>
      'overlaps a period already in Tithi, which is kept as it is';

  @override
  String get importNothing => 'Nothing new to import.';

  @override
  String get importConfirm => 'Import';

  @override
  String importDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count periods. Your predictions are updated.',
      one: 'Imported 1 period. Your predictions are updated.',
      zero: 'Nothing was imported.',
    );
    return '$_temp0';
  }

  @override
  String get importDoneButton => 'Done';

  @override
  String get settingsBackup => 'Encrypted backup';

  @override
  String get settingsBackupHint =>
      'Save all your data to a file only your password opens, or restore one';

  @override
  String get settingsPartner => 'Share with a partner';

  @override
  String get settingsPartnerHint =>
      'Pick a few details to show as a QR code or a message';

  @override
  String get exportRange => 'Time covered';

  @override
  String get rangeMonths3 => 'Last 3 months';

  @override
  String get rangeMonths6 => 'Last 6 months';

  @override
  String get rangeYear => 'Last 12 months';

  @override
  String get rangeAll => 'Everything';

  @override
  String get exportSave => 'Save to phone';

  @override
  String get exportShare => 'Share';

  @override
  String get exportSaved => 'Saved.';

  @override
  String get exportFailed =>
      'Couldn\'t save or share the file. Nothing was changed.';

  @override
  String get exportNothing => 'Nothing is logged in this time yet.';

  @override
  String get exportWorking => 'Making your file…';

  @override
  String get reportTitle => 'Doctor report';

  @override
  String get reportIntro =>
      'A clear PDF summary of your cycles, bleeding, symptoms, pain and medications. It is made on your phone; nothing is uploaded.';

  @override
  String get reportName => 'Name (optional)';

  @override
  String get reportNameHint => 'Not saved anywhere';

  @override
  String get reportIncludeNotes => 'Include your notes';

  @override
  String get reportIncludeNotesHint =>
      'Notes can be personal. Leave this off unless you want your doctor to read them.';

  @override
  String get reportLanguage =>
      'The report is in English, the language most clinics use.';

  @override
  String get csvTitle => 'Export to a spreadsheet';

  @override
  String get csvIntro =>
      'One row for each day with anything logged: flow, mood, symptoms, pain, products, medications and notes. It opens in any spreadsheet app.';

  @override
  String get csvWarning =>
      'The file is not encrypted: anyone who gets it can read it.';

  @override
  String get backupTitle => 'Encrypted backup';

  @override
  String get backupIntro =>
      'Save everything you\'ve logged to one file, locked with a password. Keep it somewhere safe, like your computer. You can restore it on this phone or a new one.';

  @override
  String get backupCreate => 'Make a backup';

  @override
  String get backupPassword => 'Password';

  @override
  String get backupConfirm => 'Repeat password';

  @override
  String backupPasswordShort(int min) {
    return 'Use at least $min characters';
  }

  @override
  String get backupPasswordMismatch => 'The passwords don\'t match';

  @override
  String get backupWarning =>
      'If you forget this password, nobody can open the backup, not even us. Write it down somewhere safe.';

  @override
  String get backupSave => 'Save backup';

  @override
  String get backupShare => 'Share backup';

  @override
  String get backupWorking => 'Locking your data…';

  @override
  String get backupSaved => 'Backup saved.';

  @override
  String get restoreTitle => 'Restore from a backup';

  @override
  String get restoreBody =>
      'Replaces everything on this phone with the data in a backup file.';

  @override
  String get restoreChoose => 'Choose a backup file';

  @override
  String restoreChosen(String name) {
    return 'File: $name';
  }

  @override
  String get restorePassword => 'Backup password';

  @override
  String get restoreOpen => 'Open backup';

  @override
  String get restoreWorking => 'Unlocking the backup…';

  @override
  String get restoreConfirmTitle => 'Replace your data?';

  @override
  String restoreConfirmBody(String date, int periods, int days) {
    return 'This backup was made on $date. It holds $periods periods and $days logged days. Everything on this phone now will be replaced, and this can\'t be undone.';
  }

  @override
  String get restoreReplace => 'Replace';

  @override
  String get restoreDone => 'Your data was restored.';

  @override
  String get backupErrNotABackup =>
      'This file isn\'t a Tithi backup. Nothing was changed.';

  @override
  String get backupErrNewer =>
      'This backup was made by a newer version of Tithi. Update the app, then try again. Nothing was changed.';

  @override
  String get backupErrDamaged =>
      'This backup file is damaged or incomplete. Nothing was changed.';

  @override
  String get backupErrPassword =>
      'Couldn\'t open the backup: the password is wrong, or the file was changed or damaged. Nothing was changed.';

  @override
  String get backupErrRestore =>
      'The backup opened, but its data couldn\'t be restored. Your data was kept exactly as it was.';

  @override
  String get backupErrRead => 'Couldn\'t read that file. Nothing was changed.';

  @override
  String get partnerTitle => 'Share with a partner';

  @override
  String get partnerIntro =>
      'Pick what to share. Send it as a message or an image, or let your partner scan the QR code with their phone camera. Nothing is picked until you pick it. Nothing is uploaded, and they only see what you pick, as it is today.';

  @override
  String get partnerFields => 'What to share';

  @override
  String get partnerFieldNextPeriod => 'When your next period is expected';

  @override
  String get partnerFieldPeriodNow => 'Whether your period is on now';

  @override
  String get partnerFieldPhase => 'Your cycle phase today';

  @override
  String get partnerFieldFertile => 'Your estimated fertile window';

  @override
  String get partnerFieldMood => 'Your mood and energy today';

  @override
  String get partnerFieldSymptoms => 'Symptoms you logged today';

  @override
  String get partnerPreview => 'What they\'ll see';

  @override
  String get partnerNothing => 'Pick at least one thing to share.';

  @override
  String get partnerSend => 'Send as a message';

  @override
  String get partnerQrHint => 'Scan with a phone camera';

  @override
  String partnerHeader(String date) {
    return 'From Tithi, $date:';
  }

  @override
  String partnerNextPeriod(String start, String end) {
    return 'Next period expected $start to $end.';
  }

  @override
  String get partnerNextPeriodUnknown => 'Next period: not predicted yet.';

  @override
  String partnerPeriodOn(int day) {
    return 'Period: on now (day $day).';
  }

  @override
  String get partnerPeriodOff => 'Period: not on now.';

  @override
  String partnerPhase(String phase) {
    return 'Cycle phase: $phase.';
  }

  @override
  String get partnerPhaseUnknown => 'Cycle phase: not known yet.';

  @override
  String partnerFertile(String start, String end) {
    return 'Fertile window (estimate): $start to $end. This is not a method of contraception.';
  }

  @override
  String get partnerFertileUnknown =>
      'Fertile window: not estimated right now.';

  @override
  String partnerMood(String mood, String energy) {
    return 'Today: mood $mood, energy $energy.';
  }

  @override
  String get partnerNotLogged => 'not logged';

  @override
  String partnerSymptoms(String list) {
    return 'Symptoms today: $list.';
  }

  @override
  String get partnerNoSymptoms => 'Symptoms today: none logged.';

  @override
  String get partnerOptions => 'How it reads';

  @override
  String get partnerNeutral => 'Neutral wording';

  @override
  String get partnerNeutralHint =>
      'Leaves out words like \"period\", for a message other people might see.';

  @override
  String get partnerFertileNeutral => 'Not available with neutral wording';

  @override
  String get partnerIncludeName => 'Include my name';

  @override
  String partnerIncludeNameHint(String name) {
    return 'Adds \"$name\" to the message.';
  }

  @override
  String get partnerNoName => 'Add your name in Settings to use this.';

  @override
  String get partnerSupportSwitch => 'Add a \"how to support\" line';

  @override
  String get partnerSupportSwitchHint =>
      'A short, general tip for your partner.';

  @override
  String get partnerShareImage => 'Share as an image';

  @override
  String get partnerCardLabel => 'Summary card';

  @override
  String partnerHeaderNamed(String name, String date) {
    return 'From $name, via Tithi, $date:';
  }

  @override
  String partnerHeaderNeutral(String date) {
    return 'A quick update, $date:';
  }

  @override
  String partnerHeaderNeutralNamed(String name, String date) {
    return 'A quick update from $name, $date:';
  }

  @override
  String partnerNeutralNext(String start, String end) {
    return 'Next rest days likely $start to $end.';
  }

  @override
  String get partnerNeutralNextUnknown => 'Next rest days: not known yet.';

  @override
  String partnerNeutralOn(int day) {
    return 'Today: a rest day (day $day).';
  }

  @override
  String get partnerNeutralOff => 'Today: not a rest day.';

  @override
  String partnerNeutralPhase(String label) {
    return 'This week: $label.';
  }

  @override
  String get partnerNeutralPhaseUnknown => 'This week: not known yet.';

  @override
  String get partnerNeutralRest => 'rest days';

  @override
  String get partnerNeutralBuilding => 'energy building';

  @override
  String get partnerNeutralHigh => 'high-energy days';

  @override
  String get partnerNeutralWinding => 'winding down';

  @override
  String get partnerNeutralUnwell => 'Today: not feeling 100%.';

  @override
  String get partnerNeutralFine => 'Today: nothing to flag.';

  @override
  String get partnerSupport =>
      'How to support: ask what would help today, and listen. Small things count, like a warm drink, a quiet evening or taking a chore off the list.';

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
  String get settingsSecurity => 'Privacy and security';

  @override
  String get settingsSecurityHint =>
      'App lock, recent apps, discreet icon, delete all data';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'Phone\'s language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNepali => 'नेपाली';

  @override
  String get lockTitle => 'App lock';

  @override
  String get lockHint =>
      'The lock keeps other people who use your phone out of Tithi. Your data is encrypted either way.';

  @override
  String get lockOff => 'Off';

  @override
  String get lockPin => 'PIN';

  @override
  String get lockBiometric => 'PIN and fingerprint';

  @override
  String get lockBiometricUnavailable =>
      'Fingerprint or face unlock isn\'t set up on this phone.';

  @override
  String get lockChangePin => 'Change PIN';

  @override
  String get lockAutoLock => 'Lock again after';

  @override
  String get lockAutoNow => 'Immediately';

  @override
  String lockAutoMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get lockOnDone => 'App lock is on.';

  @override
  String get lockOffDone => 'App lock is off.';

  @override
  String get lockPinChanged => 'PIN changed.';

  @override
  String get recentsTitle => 'Hide in recent apps';

  @override
  String get recentsHint => 'Shows a blank preview in the app switcher.';

  @override
  String get recentsForced => 'Always on while the app lock is on.';

  @override
  String get discreetIconTitle => 'Discreet icon';

  @override
  String get discreetIconHint =>
      'Shows a plain calendar icon named \"Planner\" on your home screen. Your launcher may take a moment to update.';

  @override
  String get pinEnterTitle => 'Enter your PIN';

  @override
  String get pinNewTitle => 'Choose a PIN';

  @override
  String pinNewHint(int min, int max) {
    return '$min to $max digits';
  }

  @override
  String get pinConfirmTitle => 'Enter the same PIN again';

  @override
  String get pinMismatch => 'The PINs didn\'t match. Try again.';

  @override
  String pinTooShort(int min) {
    return 'Use at least $min digits';
  }

  @override
  String get pinWrong => 'Wrong PIN';

  @override
  String pinWrongLeft(int left) {
    String _temp0 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'Wrong PIN. $left more tries before a short wait.',
      one: 'Wrong PIN. 1 more try before a short wait.',
    );
    return '$_temp0';
  }

  @override
  String pinBlocked(String time) {
    return 'Too many tries. Try again at $time.';
  }

  @override
  String get pinUnlock => 'Unlock';

  @override
  String get pinNext => 'Next';

  @override
  String get pinBackspace => 'Delete last digit';

  @override
  String pinEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count digits entered',
      one: '1 digit entered',
      zero: 'No digits entered',
    );
    return '$_temp0';
  }

  @override
  String get lockScreenTitle => 'Locked';

  @override
  String get lockUseBiometric => 'Use fingerprint';

  @override
  String get lockBiometricReason => 'Unlock to continue';

  @override
  String get lockForgot => 'Forgot PIN?';

  @override
  String get lockForgotTitle => 'Forgot your PIN?';

  @override
  String get lockForgotBody =>
      'Your PIN can\'t be recovered, and there is no way around it: that is what keeps your data private. You can delete all data on this phone and start again. If you have a backup file, you can restore it afterwards.';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyStoredTitle => 'What Tithi keeps, and where';

  @override
  String get privacyStored =>
      'Everything you log stays on this phone, in a database encrypted with AES-256. Its key is protected by the Android Keystore. Your PIN itself is never stored, only a scrambled check of it.';

  @override
  String get privacyNeverTitle => 'What Tithi never does';

  @override
  String get privacyNever =>
      'No account, no ads, no analytics, no trackers. Tithi doesn\'t have permission to use the internet, so nothing you log can leave the phone unless you save or share a file yourself.';

  @override
  String get privacyPermissionsTitle => 'Permissions';

  @override
  String get privacyPermissions =>
      'Notifications, for reminders you turn on. Alarms, for medication reminders at exact times, if you allow it. Fingerprint, only if you turn on fingerprint unlock. Nothing else: no location, contacts, camera or storage.';

  @override
  String get privacyFilesTitle => 'Files you make';

  @override
  String get privacyFiles =>
      'Reports, spreadsheets and backups are saved only where you choose, and Tithi keeps no copy. Backups are locked with your password; reports and spreadsheets are not encrypted. A CSV file you import is read on this phone and not kept: only the periods and flow you import are saved.';

  @override
  String get deleteTitle => 'Delete all data';

  @override
  String get deleteHint => 'Removes everything Tithi has stored on this phone';

  @override
  String get deleteBody =>
      'This deletes all your logs, settings, reminders, your PIN and the encryption keys from this phone, and clears Tithi\'s temporary files. It can\'t be undone. Backup files you saved elsewhere are not touched, and you can restore one later.';

  @override
  String get deleteConfirm => 'I understand this can\'t be undone';

  @override
  String get deleteButton => 'Delete everything';

  @override
  String get deleteBackupFirst => 'Make a backup first';

  @override
  String get deleteWorking => 'Deleting…';

  @override
  String deleteFailed(String steps) {
    return 'Some data couldn\'t be deleted ($steps). Try again, or uninstall Tithi to remove everything.';
  }
}
