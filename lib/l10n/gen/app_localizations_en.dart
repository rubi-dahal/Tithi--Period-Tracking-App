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
}
