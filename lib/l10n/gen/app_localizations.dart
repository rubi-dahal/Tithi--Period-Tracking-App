import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Tithi'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get actionSkip;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Tithi'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A calm, private space to understand your cycle.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingPrivacyOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Your data stays on this phone, encrypted.'**
  String get onboardingPrivacyOnDevice;

  /// No description provided for @onboardingPrivacyNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account, no ads, no trackers.'**
  String get onboardingPrivacyNoAccount;

  /// No description provided for @onboardingDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Tithi is for information only. It is not a diagnosis and not a method of contraception.'**
  String get onboardingDisclaimer;

  /// No description provided for @onboardingGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// No description provided for @onboardingSkipSetup.
  ///
  /// In en, this message translates to:
  /// **'Skip setup'**
  String get onboardingSkipSetup;

  /// No description provided for @onboardingLastPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'When did your last period start?'**
  String get onboardingLastPeriodTitle;

  /// No description provided for @onboardingLastPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'An estimate is fine. You can change it later.'**
  String get onboardingLastPeriodHint;

  /// No description provided for @onboardingPickDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get onboardingPickDate;

  /// No description provided for @onboardingDontRemember.
  ///
  /// In en, this message translates to:
  /// **'I don\'t remember'**
  String get onboardingDontRemember;

  /// No description provided for @onboardingCycleTitle.
  ///
  /// In en, this message translates to:
  /// **'How long is your cycle, usually?'**
  String get onboardingCycleTitle;

  /// No description provided for @onboardingCycleHint.
  ///
  /// In en, this message translates to:
  /// **'From the first day of one period to the first day of the next. Not sure? Keep 28: Tithi learns from what you log.'**
  String get onboardingCycleHint;

  /// No description provided for @onboardingPeriodLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Period length'**
  String get onboardingPeriodLengthLabel;

  /// No description provided for @onboardingCycleLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Cycle length'**
  String get onboardingCycleLengthLabel;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String daysCount(int count);

  /// No description provided for @onboardingGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'What brings you to Tithi?'**
  String get onboardingGoalTitle;

  /// No description provided for @onboardingGoalHint.
  ///
  /// In en, this message translates to:
  /// **'This changes tips and predictions. You can switch any time.'**
  String get onboardingGoalHint;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Start using Tithi'**
  String get onboardingFinish;

  /// No description provided for @decreaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Decrease {label}'**
  String decreaseLabel(String label);

  /// No description provided for @increaseLabel.
  ///
  /// In en, this message translates to:
  /// **'Increase {label}'**
  String increaseLabel(String label);

  /// No description provided for @lifeStageTrack.
  ///
  /// In en, this message translates to:
  /// **'Track my cycle'**
  String get lifeStageTrack;

  /// No description provided for @lifeStageTryingToConceive.
  ///
  /// In en, this message translates to:
  /// **'Trying to conceive'**
  String get lifeStageTryingToConceive;

  /// No description provided for @lifeStagePregnancy.
  ///
  /// In en, this message translates to:
  /// **'Pregnant'**
  String get lifeStagePregnancy;

  /// No description provided for @lifeStagePostpartum.
  ///
  /// In en, this message translates to:
  /// **'Postpartum'**
  String get lifeStagePostpartum;

  /// No description provided for @lifeStagePerimenopause.
  ///
  /// In en, this message translates to:
  /// **'Perimenopause'**
  String get lifeStagePerimenopause;

  /// No description provided for @lifeStageMenopause.
  ///
  /// In en, this message translates to:
  /// **'Menopause'**
  String get lifeStageMenopause;

  /// No description provided for @phaseMenstrual.
  ///
  /// In en, this message translates to:
  /// **'Menstrual phase'**
  String get phaseMenstrual;

  /// No description provided for @phaseFollicular.
  ///
  /// In en, this message translates to:
  /// **'Follicular phase'**
  String get phaseFollicular;

  /// No description provided for @phaseOvulatory.
  ///
  /// In en, this message translates to:
  /// **'Ovulatory phase'**
  String get phaseOvulatory;

  /// No description provided for @phaseLuteal.
  ///
  /// In en, this message translates to:
  /// **'Luteal phase'**
  String get phaseLuteal;

  /// No description provided for @cycleDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String cycleDay(int day);

  /// No description provided for @moonSemantics.
  ///
  /// In en, this message translates to:
  /// **'Cycle day {day}, {phase}'**
  String moonSemantics(int day, String phase);

  /// No description provided for @homeNextPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Next period'**
  String get homeNextPeriodTitle;

  /// No description provided for @homeNextPeriodRange.
  ///
  /// In en, this message translates to:
  /// **'Likely {start} – {end}'**
  String homeNextPeriodRange(String start, String end);

  /// No description provided for @homeNextPeriodInDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Could start today} =1{In about 1 day} other{In about {count} days}}'**
  String homeNextPeriodInDays(int count);

  /// No description provided for @confidenceLow.
  ///
  /// In en, this message translates to:
  /// **'Low confidence'**
  String get confidenceLow;

  /// No description provided for @confidenceMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium confidence'**
  String get confidenceMedium;

  /// No description provided for @confidenceHigh.
  ///
  /// In en, this message translates to:
  /// **'High confidence'**
  String get confidenceHigh;

  /// No description provided for @whyBasedOnCycles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Based on your last cycle and the length you entered.} =2{Based on your last 2 cycles and the length you entered.} other{Based on your last {count} cycles.}}'**
  String whyBasedOnCycles(int count);

  /// No description provided for @whyColdStart.
  ///
  /// In en, this message translates to:
  /// **'Based on the cycle length you entered. Predictions get more personal after 3 cycles.'**
  String get whyColdStart;

  /// No description provided for @whyIrregular.
  ///
  /// In en, this message translates to:
  /// **'Your recent cycles vary, so the range is wider.'**
  String get whyIrregular;

  /// No description provided for @homeLateTitle.
  ///
  /// In en, this message translates to:
  /// **'Your period is {count, plural, =1{1 day} other{{count} days}} later than expected'**
  String homeLateTitle(int count);

  /// No description provided for @homeLateBody.
  ///
  /// In en, this message translates to:
  /// **'Cycles naturally vary. If you\'re concerned, or this keeps happening, consider talking to a doctor. This is not a diagnosis.'**
  String get homeLateBody;

  /// No description provided for @homeNoDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Log your period to begin'**
  String get homeNoDataTitle;

  /// No description provided for @homeNoDataBody.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Log today\" or pick a day in the calendar. Predictions appear after your first logged period.'**
  String get homeNoDataBody;

  /// No description provided for @homePausedTitle.
  ///
  /// In en, this message translates to:
  /// **'Predictions are paused'**
  String get homePausedTitle;

  /// No description provided for @homePausedBody.
  ///
  /// In en, this message translates to:
  /// **'Period predictions pause during pregnancy and postpartum. You can still log how you feel.'**
  String get homePausedBody;

  /// No description provided for @homeMenopauseTitle.
  ///
  /// In en, this message translates to:
  /// **'Menopause mode'**
  String get homeMenopauseTitle;

  /// No description provided for @homeMenopauseBody.
  ///
  /// In en, this message translates to:
  /// **'Tithi won\'t predict periods. You can still log symptoms and any bleeding.'**
  String get homeMenopauseBody;

  /// No description provided for @homeFertileTitle.
  ///
  /// In en, this message translates to:
  /// **'Fertile window (estimate)'**
  String get homeFertileTitle;

  /// No description provided for @homeFertileRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String homeFertileRange(String start, String end);

  /// No description provided for @homeFertileDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'An estimate only. Not a method of contraception.'**
  String get homeFertileDisclaimer;

  /// No description provided for @homeTipTitle.
  ///
  /// In en, this message translates to:
  /// **'For this phase'**
  String get homeTipTitle;

  /// No description provided for @homeLogToday.
  ///
  /// In en, this message translates to:
  /// **'Log today'**
  String get homeLogToday;

  /// No description provided for @homeEditToday.
  ///
  /// In en, this message translates to:
  /// **'Edit today\'s log'**
  String get homeEditToday;

  /// No description provided for @tipCategoryMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get tipCategoryMove;

  /// No description provided for @tipCategoryNourish.
  ///
  /// In en, this message translates to:
  /// **'Nourish'**
  String get tipCategoryNourish;

  /// No description provided for @tipCategoryFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get tipCategoryFocus;

  /// No description provided for @tipCategorySocial.
  ///
  /// In en, this message translates to:
  /// **'Social energy'**
  String get tipCategorySocial;

  /// No description provided for @tipMenstrualMove.
  ///
  /// In en, this message translates to:
  /// **'Gentle movement like walking, stretching or yoga can feel good. Rest is productive too.'**
  String get tipMenstrualMove;

  /// No description provided for @tipMenstrualNourish.
  ///
  /// In en, this message translates to:
  /// **'Warm meals, water and iron-rich foods such as lentils and leafy greens.'**
  String get tipMenstrualNourish;

  /// No description provided for @tipMenstrualFocus.
  ///
  /// In en, this message translates to:
  /// **'A good time to reflect, review and plan rather than start big new things.'**
  String get tipMenstrualFocus;

  /// No description provided for @tipMenstrualSocial.
  ///
  /// In en, this message translates to:
  /// **'It\'s okay to keep plans small and say no to extra commitments.'**
  String get tipMenstrualSocial;

  /// No description provided for @tipFollicularMove.
  ///
  /// In en, this message translates to:
  /// **'Energy often rises: try something new or build up intensity.'**
  String get tipFollicularMove;

  /// No description provided for @tipFollicularNourish.
  ///
  /// In en, this message translates to:
  /// **'Fresh, colourful foods and protein to support rising energy.'**
  String get tipFollicularNourish;

  /// No description provided for @tipFollicularFocus.
  ///
  /// In en, this message translates to:
  /// **'Curiosity tends to be high: start projects and learn new skills.'**
  String get tipFollicularFocus;

  /// No description provided for @tipFollicularSocial.
  ///
  /// In en, this message translates to:
  /// **'A natural time to reach out, meet people and make plans.'**
  String get tipFollicularSocial;

  /// No description provided for @tipOvulatoryMove.
  ///
  /// In en, this message translates to:
  /// **'Many people feel strongest now: a good time for your harder workouts.'**
  String get tipOvulatoryMove;

  /// No description provided for @tipOvulatoryNourish.
  ///
  /// In en, this message translates to:
  /// **'Fibre-rich vegetables and plenty of water.'**
  String get tipOvulatoryNourish;

  /// No description provided for @tipOvulatoryFocus.
  ///
  /// In en, this message translates to:
  /// **'Communication often flows: presentations, conversations, pitching ideas.'**
  String get tipOvulatoryFocus;

  /// No description provided for @tipOvulatorySocial.
  ///
  /// In en, this message translates to:
  /// **'Social energy usually peaks: enjoy time with others.'**
  String get tipOvulatorySocial;

  /// No description provided for @tipLutealMove.
  ///
  /// In en, this message translates to:
  /// **'Steady, moderate movement; ease off as your period approaches.'**
  String get tipLutealMove;

  /// No description provided for @tipLutealNourish.
  ///
  /// In en, this message translates to:
  /// **'Regular meals with complex carbs, and magnesium-rich foods like nuts and seeds.'**
  String get tipLutealNourish;

  /// No description provided for @tipLutealFocus.
  ///
  /// In en, this message translates to:
  /// **'Good for finishing tasks, organising and detail work.'**
  String get tipLutealFocus;

  /// No description provided for @tipLutealSocial.
  ///
  /// In en, this message translates to:
  /// **'Protect quiet time; cosy plans can feel better than big ones.'**
  String get tipLutealSocial;

  /// No description provided for @logTitleToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get logTitleToday;

  /// No description provided for @logFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Flow'**
  String get logFlowTitle;

  /// No description provided for @flowNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get flowNone;

  /// No description provided for @flowSpotting.
  ///
  /// In en, this message translates to:
  /// **'Spotting'**
  String get flowSpotting;

  /// No description provided for @flowLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get flowLight;

  /// No description provided for @flowMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get flowMedium;

  /// No description provided for @flowHeavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get flowHeavy;

  /// No description provided for @flowVeryHeavy.
  ///
  /// In en, this message translates to:
  /// **'Very heavy'**
  String get flowVeryHeavy;

  /// No description provided for @logMoodTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get logMoodTitle;

  /// No description provided for @mood1.
  ///
  /// In en, this message translates to:
  /// **'Very low'**
  String get mood1;

  /// No description provided for @mood2.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get mood2;

  /// No description provided for @mood3.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get mood3;

  /// No description provided for @mood4.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get mood4;

  /// No description provided for @mood5.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get mood5;

  /// No description provided for @logEnergyTitle.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get logEnergyTitle;

  /// No description provided for @energy1.
  ///
  /// In en, this message translates to:
  /// **'Exhausted'**
  String get energy1;

  /// No description provided for @energy2.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get energy2;

  /// No description provided for @energy3.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get energy3;

  /// No description provided for @energy4.
  ///
  /// In en, this message translates to:
  /// **'Energetic'**
  String get energy4;

  /// No description provided for @energy5.
  ///
  /// In en, this message translates to:
  /// **'Full of energy'**
  String get energy5;

  /// No description provided for @logSymptomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get logSymptomsTitle;

  /// No description provided for @logPainMap.
  ///
  /// In en, this message translates to:
  /// **'Pain map'**
  String get logPainMap;

  /// No description provided for @logPainMapCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Tap to mark where it hurts} =1{1 area marked} other{{count} areas marked}}'**
  String logPainMapCount(int count);

  /// No description provided for @logNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get logNotesTitle;

  /// No description provided for @logNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else about today?'**
  String get logNotesHint;

  /// No description provided for @logSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save that change. Please try again.'**
  String get logSaveFailed;

  /// No description provided for @symptom_cramps.
  ///
  /// In en, this message translates to:
  /// **'Cramps'**
  String get symptom_cramps;

  /// No description provided for @symptom_headache.
  ///
  /// In en, this message translates to:
  /// **'Headache'**
  String get symptom_headache;

  /// No description provided for @symptom_back_pain.
  ///
  /// In en, this message translates to:
  /// **'Back pain'**
  String get symptom_back_pain;

  /// No description provided for @symptom_breast_tenderness.
  ///
  /// In en, this message translates to:
  /// **'Breast tenderness'**
  String get symptom_breast_tenderness;

  /// No description provided for @symptom_joint_pain.
  ///
  /// In en, this message translates to:
  /// **'Joint pain'**
  String get symptom_joint_pain;

  /// No description provided for @symptom_bloating.
  ///
  /// In en, this message translates to:
  /// **'Bloating'**
  String get symptom_bloating;

  /// No description provided for @symptom_nausea.
  ///
  /// In en, this message translates to:
  /// **'Nausea'**
  String get symptom_nausea;

  /// No description provided for @symptom_constipation.
  ///
  /// In en, this message translates to:
  /// **'Constipation'**
  String get symptom_constipation;

  /// No description provided for @symptom_diarrhea.
  ///
  /// In en, this message translates to:
  /// **'Diarrhoea'**
  String get symptom_diarrhea;

  /// No description provided for @symptom_cravings.
  ///
  /// In en, this message translates to:
  /// **'Cravings'**
  String get symptom_cravings;

  /// No description provided for @symptom_acne.
  ///
  /// In en, this message translates to:
  /// **'Acne'**
  String get symptom_acne;

  /// No description provided for @symptom_oily_skin.
  ///
  /// In en, this message translates to:
  /// **'Oily skin'**
  String get symptom_oily_skin;

  /// No description provided for @symptom_dry_skin.
  ///
  /// In en, this message translates to:
  /// **'Dry skin'**
  String get symptom_dry_skin;

  /// No description provided for @symptom_fatigue.
  ///
  /// In en, this message translates to:
  /// **'Fatigue'**
  String get symptom_fatigue;

  /// No description provided for @symptom_dizziness.
  ///
  /// In en, this message translates to:
  /// **'Dizziness'**
  String get symptom_dizziness;

  /// No description provided for @symptom_hot_flashes.
  ///
  /// In en, this message translates to:
  /// **'Hot flashes'**
  String get symptom_hot_flashes;

  /// No description provided for @symptom_night_sweats.
  ///
  /// In en, this message translates to:
  /// **'Night sweats'**
  String get symptom_night_sweats;

  /// No description provided for @symptom_insomnia.
  ///
  /// In en, this message translates to:
  /// **'Trouble sleeping'**
  String get symptom_insomnia;

  /// No description provided for @painMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Where does it hurt?'**
  String get painMapTitle;

  /// No description provided for @painFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get painFront;

  /// No description provided for @painBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get painBack;

  /// No description provided for @painIntensity.
  ///
  /// In en, this message translates to:
  /// **'Intensity: {value} of 10'**
  String painIntensity(int value);

  /// No description provided for @painSelectRegion.
  ///
  /// In en, this message translates to:
  /// **'Tap an area of the body.'**
  String get painSelectRegion;

  /// No description provided for @painRegionSemantics.
  ///
  /// In en, this message translates to:
  /// **'{region}, {state}'**
  String painRegionSemantics(String region, String state);

  /// No description provided for @painNotMarked.
  ///
  /// In en, this message translates to:
  /// **'not marked'**
  String get painNotMarked;

  /// No description provided for @painMarked.
  ///
  /// In en, this message translates to:
  /// **'pain {value} of 10'**
  String painMarked(int value);

  /// No description provided for @region_head.
  ///
  /// In en, this message translates to:
  /// **'Head'**
  String get region_head;

  /// No description provided for @region_chest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get region_chest;

  /// No description provided for @region_upperAbdomen.
  ///
  /// In en, this message translates to:
  /// **'Upper abdomen'**
  String get region_upperAbdomen;

  /// No description provided for @region_lowerAbdomenLeft.
  ///
  /// In en, this message translates to:
  /// **'Lower abdomen, left'**
  String get region_lowerAbdomenLeft;

  /// No description provided for @region_lowerAbdomenCenter.
  ///
  /// In en, this message translates to:
  /// **'Lower abdomen, centre'**
  String get region_lowerAbdomenCenter;

  /// No description provided for @region_lowerAbdomenRight.
  ///
  /// In en, this message translates to:
  /// **'Lower abdomen, right'**
  String get region_lowerAbdomenRight;

  /// No description provided for @region_pelvis.
  ///
  /// In en, this message translates to:
  /// **'Pelvis'**
  String get region_pelvis;

  /// No description provided for @region_thighs.
  ///
  /// In en, this message translates to:
  /// **'Thighs'**
  String get region_thighs;

  /// No description provided for @region_upperBack.
  ///
  /// In en, this message translates to:
  /// **'Upper back'**
  String get region_upperBack;

  /// No description provided for @region_lowerBack.
  ///
  /// In en, this message translates to:
  /// **'Lower back'**
  String get region_lowerBack;

  /// No description provided for @region_buttocks.
  ///
  /// In en, this message translates to:
  /// **'Buttocks'**
  String get region_buttocks;

  /// No description provided for @region_legs.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get region_legs;

  /// No description provided for @calendarPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPrevMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @legendPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get legendPeriod;

  /// No description provided for @legendPredicted.
  ///
  /// In en, this message translates to:
  /// **'Predicted period'**
  String get legendPredicted;

  /// No description provided for @legendFertile.
  ///
  /// In en, this message translates to:
  /// **'Fertile window (estimate)'**
  String get legendFertile;

  /// No description provided for @legendToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get legendToday;

  /// No description provided for @legendLogged.
  ///
  /// In en, this message translates to:
  /// **'Something logged'**
  String get legendLogged;

  /// No description provided for @semPeriod.
  ///
  /// In en, this message translates to:
  /// **'period'**
  String get semPeriod;

  /// No description provided for @semPredicted.
  ///
  /// In en, this message translates to:
  /// **'predicted period'**
  String get semPredicted;

  /// No description provided for @semFertile.
  ///
  /// In en, this message translates to:
  /// **'fertile window estimate'**
  String get semFertile;

  /// No description provided for @semToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get semToday;

  /// No description provided for @semLogged.
  ///
  /// In en, this message translates to:
  /// **'has a log'**
  String get semLogged;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsCycle.
  ///
  /// In en, this message translates to:
  /// **'Your cycle'**
  String get settingsCycle;

  /// No description provided for @settingsTypicalCycle.
  ///
  /// In en, this message translates to:
  /// **'Typical cycle length'**
  String get settingsTypicalCycle;

  /// No description provided for @settingsTypicalPeriod.
  ///
  /// In en, this message translates to:
  /// **'Typical period length'**
  String get settingsTypicalPeriod;

  /// No description provided for @settingsLifeStage.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get settingsLifeStage;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Everything you log stays on this phone in an encrypted database. Tithi has no account, no ads and no trackers, and sends nothing over the internet.'**
  String get settingsPrivacyBody;

  /// No description provided for @settingsDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical disclaimer'**
  String get settingsDisclaimerTitle;

  /// No description provided for @settingsDisclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'Tithi is for information and self-tracking only. It does not diagnose, treat or prevent any condition. It is not a method of contraception. Talk to a qualified health professional about your health.'**
  String get settingsDisclaimerBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
