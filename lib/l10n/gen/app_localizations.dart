import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne'),
  ];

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

  /// No description provided for @onboardingNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get onboardingNameTitle;

  /// No description provided for @onboardingNameHint.
  ///
  /// In en, this message translates to:
  /// **'Used only to greet you in the app. It stays on this phone and never appears in notifications or the widget.'**
  String get onboardingNameHint;

  /// No description provided for @onboardingNameSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingNameSkip;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get nameLabel;

  /// No description provided for @nameHelper.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get nameHelper;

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

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @greetingNight.
  ///
  /// In en, this message translates to:
  /// **'Good night'**
  String get greetingNight;

  /// No description provided for @greetingWithName.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String greetingWithName(String greeting, String name);

  /// No description provided for @todayCardLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayCardLabel;

  /// No description provided for @lateAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Is your period here?'**
  String get lateAskTitle;

  /// No description provided for @lateAskBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{It was expected about 1 day ago.} other{It was expected about {count} days ago.}}'**
  String lateAskBody(int count);

  /// No description provided for @lateAskBodyDiscreet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{About 1 day past the usual date.} other{About {count} days past the usual date.}}'**
  String lateAskBodyDiscreet(int count);

  /// No description provided for @lateAskTitleDiscreet.
  ///
  /// In en, this message translates to:
  /// **'Has it started?'**
  String get lateAskTitleDiscreet;

  /// No description provided for @lateYesToday.
  ///
  /// In en, this message translates to:
  /// **'Yes, it started today'**
  String get lateYesToday;

  /// No description provided for @lateYesEarlier.
  ///
  /// In en, this message translates to:
  /// **'It started earlier'**
  String get lateYesEarlier;

  /// No description provided for @lateNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get lateNotYet;

  /// No description provided for @lateTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Remind me tomorrow'**
  String get lateTomorrow;

  /// No description provided for @lateEarlierHelp.
  ///
  /// In en, this message translates to:
  /// **'When did it start?'**
  String get lateEarlierHelp;

  /// No description provided for @lateSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved. Your predictions are updated.'**
  String get lateSaved;

  /// No description provided for @lateNotYetDone.
  ///
  /// In en, this message translates to:
  /// **'Okay. Tithi will ask again in 2 days.'**
  String get lateNotYetDone;

  /// No description provided for @lateTomorrowDone.
  ///
  /// In en, this message translates to:
  /// **'Okay. Tithi will ask again tomorrow.'**
  String get lateTomorrowDone;

  /// No description provided for @lateInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycles can be late for many reasons'**
  String get lateInfoTitle;

  /// No description provided for @lateInfoBody.
  ///
  /// In en, this message translates to:
  /// **'Stress, poor sleep, travel, illness, changes in weight or exercise, hormones and pregnancy can all delay a period. If you could be pregnant, a home pregnancy test can tell you. If your period is often late or doesn\'t come, consider talking to a doctor. This is not a diagnosis.'**
  String get lateInfoBody;

  /// No description provided for @lateInfoAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask Tithi about this'**
  String get lateInfoAsk;

  /// No description provided for @lateInfoShow.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get lateInfoShow;

  /// No description provided for @todayLogTitle.
  ///
  /// In en, this message translates to:
  /// **'How are you today?'**
  String get todayLogTitle;

  /// No description provided for @todayLogBody.
  ///
  /// In en, this message translates to:
  /// **'Log your flow, mood or symptoms in a few taps.'**
  String get todayLogBody;

  /// No description provided for @todayLogBodyDiscreet.
  ///
  /// In en, this message translates to:
  /// **'Add today\'s notes in a few taps.'**
  String get todayLogBodyDiscreet;

  /// No description provided for @todayLoggedLink.
  ///
  /// In en, this message translates to:
  /// **'Edit today\'s log'**
  String get todayLoggedLink;

  /// No description provided for @todayMedTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} is due today'**
  String todayMedTitle(String name);

  /// No description provided for @todayMedTitleDiscreet.
  ///
  /// In en, this message translates to:
  /// **'Something to take today'**
  String get todayMedTitleDiscreet;

  /// No description provided for @todayMedTaken.
  ///
  /// In en, this message translates to:
  /// **'Mark as taken'**
  String get todayMedTaken;

  /// No description provided for @todayMedDone.
  ///
  /// In en, this message translates to:
  /// **'Marked as taken.'**
  String get todayMedDone;

  /// No description provided for @todayTipDiscreet.
  ///
  /// In en, this message translates to:
  /// **'Drink some water, move a little and rest when you can.'**
  String get todayTipDiscreet;

  /// No description provided for @todayNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Tithi'**
  String get todayNewTitle;

  /// No description provided for @todayNewBody.
  ///
  /// In en, this message translates to:
  /// **'Add the first day of your last period to see your cycle day and predictions.'**
  String get todayNewBody;

  /// No description provided for @todayNewBodyDiscreet.
  ///
  /// In en, this message translates to:
  /// **'Add your first date to get started.'**
  String get todayNewBodyDiscreet;

  /// No description provided for @todayNewButton.
  ///
  /// In en, this message translates to:
  /// **'Add a period'**
  String get todayNewButton;

  /// No description provided for @todayNewButtonDiscreet.
  ///
  /// In en, this message translates to:
  /// **'Add a date'**
  String get todayNewButtonDiscreet;

  /// No description provided for @todayPausedBody.
  ///
  /// In en, this message translates to:
  /// **'Log how you feel whenever you like.'**
  String get todayPausedBody;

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

  /// No description provided for @calendarAddPeriod.
  ///
  /// In en, this message translates to:
  /// **'Add period'**
  String get calendarAddPeriod;

  /// No description provided for @calendarChooseMonth.
  ///
  /// In en, this message translates to:
  /// **'choose a month'**
  String get calendarChooseMonth;

  /// No description provided for @calendarThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get calendarThisMonth;

  /// No description provided for @dayActionLog.
  ///
  /// In en, this message translates to:
  /// **'Log this day'**
  String get dayActionLog;

  /// No description provided for @dayActionEditPeriod.
  ///
  /// In en, this message translates to:
  /// **'Edit this period'**
  String get dayActionEditPeriod;

  /// No description provided for @dayActionStart.
  ///
  /// In en, this message translates to:
  /// **'Period started this day'**
  String get dayActionStart;

  /// No description provided for @dayActionEnd.
  ///
  /// In en, this message translates to:
  /// **'Period ended this day'**
  String get dayActionEnd;

  /// No description provided for @periodAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add period'**
  String get periodAddTitle;

  /// No description provided for @periodEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit period'**
  String get periodEditTitle;

  /// No description provided for @periodEditorIntro.
  ///
  /// In en, this message translates to:
  /// **'Add any past period, even from earlier years. Predictions update as soon as you save.'**
  String get periodEditorIntro;

  /// No description provided for @periodStartLabel.
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get periodStartLabel;

  /// No description provided for @periodEndLabel.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get periodEndLabel;

  /// No description provided for @periodOngoing.
  ///
  /// In en, this message translates to:
  /// **'Still going'**
  String get periodOngoing;

  /// No description provided for @periodOngoingHint.
  ///
  /// In en, this message translates to:
  /// **'No end date yet'**
  String get periodOngoingHint;

  /// No description provided for @periodLength.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String periodLength(int count);

  /// No description provided for @periodLengthSoFar.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Day 1 so far} other{{count} days so far}}'**
  String periodLengthSoFar(int count);

  /// No description provided for @periodProblemEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end can\'t be before the start.'**
  String get periodProblemEndBeforeStart;

  /// No description provided for @periodProblemStartInFuture.
  ///
  /// In en, this message translates to:
  /// **'The start can\'t be in the future.'**
  String get periodProblemStartInFuture;

  /// No description provided for @periodProblemEndInFuture.
  ///
  /// In en, this message translates to:
  /// **'The end can\'t be in the future. If it\'s still going, turn on Still going.'**
  String get periodProblemEndInFuture;

  /// No description provided for @periodProblemOngoingNotLatest.
  ///
  /// In en, this message translates to:
  /// **'Only your most recent period can still be going. Please add an end date.'**
  String get periodProblemOngoingNotLatest;

  /// No description provided for @periodWarningLong.
  ///
  /// In en, this message translates to:
  /// **'That\'s longer than 10 days. You can still save it. If bleeding often lasts this long, it\'s worth mentioning to a doctor.'**
  String get periodWarningLong;

  /// No description provided for @periodOverlapNote.
  ///
  /// In en, this message translates to:
  /// **'This overlaps a period you already logged. Saving will offer to merge them.'**
  String get periodOverlapNote;

  /// No description provided for @periodMergeTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge periods?'**
  String get periodMergeTitle;

  /// No description provided for @periodMergeBody.
  ///
  /// In en, this message translates to:
  /// **'This overlaps {count, plural, =1{a period you logged} other{{count} periods you logged}}. Merge them into one period: {range}?'**
  String periodMergeBody(int count, String range);

  /// No description provided for @periodMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get periodMerge;

  /// No description provided for @periodRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String periodRange(String start, String end);

  /// No description provided for @periodOngoingRange.
  ///
  /// In en, this message translates to:
  /// **'{start}, still going'**
  String periodOngoingRange(String start);

  /// No description provided for @periodOrphanTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear flow outside the new dates?'**
  String get periodOrphanTitle;

  /// No description provided for @periodOrphanBody.
  ///
  /// In en, this message translates to:
  /// **'You logged bleeding on {count, plural, =1{1 day that is} other{{count} days that are}} no longer in this period. Clear the flow there? Everything else you logged stays.'**
  String periodOrphanBody(int count);

  /// No description provided for @periodOrphanKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get periodOrphanKeep;

  /// No description provided for @periodOrphanClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get periodOrphanClear;

  /// No description provided for @periodDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete period'**
  String get periodDelete;

  /// No description provided for @periodDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this period?'**
  String get periodDeleteTitle;

  /// No description provided for @periodDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{range}. Predictions will update.'**
  String periodDeleteBody(String range);

  /// No description provided for @periodDeleteClearFlow.
  ///
  /// In en, this message translates to:
  /// **'Also clear the flow logged on {count, plural, =1{that day} other{those {count} days}}'**
  String periodDeleteClearFlow(int count);

  /// No description provided for @periodSaved.
  ///
  /// In en, this message translates to:
  /// **'Period saved. Predictions updated.'**
  String get periodSaved;

  /// No description provided for @periodDeleted.
  ///
  /// In en, this message translates to:
  /// **'Period deleted. Predictions updated.'**
  String get periodDeleted;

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

  /// No description provided for @settingsPalette.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get settingsPalette;

  /// No description provided for @settingsPaletteHint.
  ///
  /// In en, this message translates to:
  /// **'One soft colour in light and deep tones.'**
  String get settingsPaletteHint;

  /// No description provided for @paletteDustyRose.
  ///
  /// In en, this message translates to:
  /// **'Dusty Rose'**
  String get paletteDustyRose;

  /// No description provided for @palettePlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get palettePlum;

  /// No description provided for @paletteLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get paletteLavender;

  /// No description provided for @settingsName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get settingsName;

  /// No description provided for @settingsNameNone.
  ///
  /// In en, this message translates to:
  /// **'Not set. Tap to add one'**
  String get settingsNameNone;

  /// No description provided for @settingsNameRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove name'**
  String get settingsNameRemove;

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

  /// No description provided for @symptom_irritability.
  ///
  /// In en, this message translates to:
  /// **'Irritability'**
  String get symptom_irritability;

  /// No description provided for @symptom_anxiety.
  ///
  /// In en, this message translates to:
  /// **'Anxiety or tension'**
  String get symptom_anxiety;

  /// No description provided for @symptom_low_mood.
  ///
  /// In en, this message translates to:
  /// **'Low mood'**
  String get symptom_low_mood;

  /// No description provided for @symptom_mood_swings.
  ///
  /// In en, this message translates to:
  /// **'Mood swings'**
  String get symptom_mood_swings;

  /// No description provided for @symptom_overwhelmed.
  ///
  /// In en, this message translates to:
  /// **'Feeling overwhelmed'**
  String get symptom_overwhelmed;

  /// No description provided for @symptom_poor_concentration.
  ///
  /// In en, this message translates to:
  /// **'Hard to concentrate'**
  String get symptom_poor_concentration;

  /// No description provided for @symptom_pelvic_pain.
  ///
  /// In en, this message translates to:
  /// **'Pelvic pain'**
  String get symptom_pelvic_pain;

  /// No description provided for @symptom_painful_sex.
  ///
  /// In en, this message translates to:
  /// **'Pain during sex'**
  String get symptom_painful_sex;

  /// No description provided for @symptom_painful_bowel_movements.
  ///
  /// In en, this message translates to:
  /// **'Painful bowel movements'**
  String get symptom_painful_bowel_movements;

  /// No description provided for @symptom_clots.
  ///
  /// In en, this message translates to:
  /// **'Clots'**
  String get symptom_clots;

  /// No description provided for @symptom_vaginal_dryness.
  ///
  /// In en, this message translates to:
  /// **'Vaginal dryness'**
  String get symptom_vaginal_dryness;

  /// No description provided for @symptom_excess_hair_growth.
  ///
  /// In en, this message translates to:
  /// **'Extra hair growth'**
  String get symptom_excess_hair_growth;

  /// No description provided for @symptom_hair_thinning.
  ///
  /// In en, this message translates to:
  /// **'Hair thinning'**
  String get symptom_hair_thinning;

  /// No description provided for @categoryPain.
  ///
  /// In en, this message translates to:
  /// **'Pain'**
  String get categoryPain;

  /// No description provided for @categoryDigestion.
  ///
  /// In en, this message translates to:
  /// **'Digestion and appetite'**
  String get categoryDigestion;

  /// No description provided for @categorySkin.
  ///
  /// In en, this message translates to:
  /// **'Skin and hair'**
  String get categorySkin;

  /// No description provided for @categoryBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get categoryBody;

  /// No description provided for @categoryMood.
  ///
  /// In en, this message translates to:
  /// **'Mood and mind'**
  String get categoryMood;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Your own'**
  String get categoryOther;

  /// No description provided for @symptomHint.
  ///
  /// In en, this message translates to:
  /// **'Tap once for mild, again for moderate, again for severe, and once more to clear.'**
  String get symptomHint;

  /// No description provided for @symptomAdd.
  ///
  /// In en, this message translates to:
  /// **'Add your own'**
  String get symptomAdd;

  /// No description provided for @symptomAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a symptom'**
  String get symptomAddTitle;

  /// No description provided for @symptomAddName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get symptomAddName;

  /// No description provided for @symptomAddGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get symptomAddGroup;

  /// No description provided for @symptomAddNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get symptomAddNameRequired;

  /// No description provided for @symptomSeverityMild.
  ///
  /// In en, this message translates to:
  /// **'mild'**
  String get symptomSeverityMild;

  /// No description provided for @symptomSeverityModerate.
  ///
  /// In en, this message translates to:
  /// **'moderate'**
  String get symptomSeverityModerate;

  /// No description provided for @symptomSeveritySevere.
  ///
  /// In en, this message translates to:
  /// **'severe'**
  String get symptomSeveritySevere;

  /// No description provided for @symptomChipSemantics.
  ///
  /// In en, this message translates to:
  /// **'{symptom}, {state}'**
  String symptomChipSemantics(String symptom, String state);

  /// No description provided for @symptomNotLogged.
  ///
  /// In en, this message translates to:
  /// **'not logged'**
  String get symptomNotLogged;

  /// No description provided for @logMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'More details'**
  String get logMoreTitle;

  /// No description provided for @logSleepTitle.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get logSleepTitle;

  /// No description provided for @logSleepHours.
  ///
  /// In en, this message translates to:
  /// **'Hours slept'**
  String get logSleepHours;

  /// No description provided for @logSleepHoursValue.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String logSleepHoursValue(String hours);

  /// No description provided for @logSleepQuality.
  ///
  /// In en, this message translates to:
  /// **'Sleep quality'**
  String get logSleepQuality;

  /// No description provided for @sleepQuality1.
  ///
  /// In en, this message translates to:
  /// **'Very poor'**
  String get sleepQuality1;

  /// No description provided for @sleepQuality2.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get sleepQuality2;

  /// No description provided for @sleepQuality3.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get sleepQuality3;

  /// No description provided for @sleepQuality4.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get sleepQuality4;

  /// No description provided for @sleepQuality5.
  ///
  /// In en, this message translates to:
  /// **'Great'**
  String get sleepQuality5;

  /// No description provided for @logStressTitle.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get logStressTitle;

  /// No description provided for @logLibidoTitle.
  ///
  /// In en, this message translates to:
  /// **'Sex drive'**
  String get logLibidoTitle;

  /// No description provided for @level1.
  ///
  /// In en, this message translates to:
  /// **'Very low'**
  String get level1;

  /// No description provided for @level2.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get level2;

  /// No description provided for @level3.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get level3;

  /// No description provided for @level4.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get level4;

  /// No description provided for @level5.
  ///
  /// In en, this message translates to:
  /// **'Very high'**
  String get level5;

  /// No description provided for @logDischargeTitle.
  ///
  /// In en, this message translates to:
  /// **'Discharge'**
  String get logDischargeTitle;

  /// No description provided for @dischargeNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get dischargeNone;

  /// No description provided for @dischargeDry.
  ///
  /// In en, this message translates to:
  /// **'Dry'**
  String get dischargeDry;

  /// No description provided for @dischargeSticky.
  ///
  /// In en, this message translates to:
  /// **'Sticky'**
  String get dischargeSticky;

  /// No description provided for @dischargeCreamy.
  ///
  /// In en, this message translates to:
  /// **'Creamy'**
  String get dischargeCreamy;

  /// No description provided for @dischargeWatery.
  ///
  /// In en, this message translates to:
  /// **'Watery'**
  String get dischargeWatery;

  /// No description provided for @dischargeEggWhite.
  ///
  /// In en, this message translates to:
  /// **'Egg white'**
  String get dischargeEggWhite;

  /// No description provided for @dischargeUnusual.
  ///
  /// In en, this message translates to:
  /// **'Unusual colour or smell'**
  String get dischargeUnusual;

  /// No description provided for @logBbtTitle.
  ///
  /// In en, this message translates to:
  /// **'Basal body temperature'**
  String get logBbtTitle;

  /// No description provided for @logBbtHint.
  ///
  /// In en, this message translates to:
  /// **'Taken first thing in the morning, before getting up'**
  String get logBbtHint;

  /// No description provided for @logBbtInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a temperature from {min} to {max}'**
  String logBbtInvalid(String min, String max);

  /// No description provided for @logBbtClear.
  ///
  /// In en, this message translates to:
  /// **'Clear temperature'**
  String get logBbtClear;

  /// No description provided for @logOvulationTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Ovulation test'**
  String get logOvulationTestTitle;

  /// No description provided for @ovulationNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get ovulationNegative;

  /// No description provided for @ovulationPositive.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get ovulationPositive;

  /// No description provided for @ovulationPeak.
  ///
  /// In en, this message translates to:
  /// **'Peak'**
  String get ovulationPeak;

  /// No description provided for @logProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Period products'**
  String get logProductsTitle;

  /// No description provided for @productPad.
  ///
  /// In en, this message translates to:
  /// **'Pads'**
  String get productPad;

  /// No description provided for @productTampon.
  ///
  /// In en, this message translates to:
  /// **'Tampons'**
  String get productTampon;

  /// No description provided for @productCup.
  ///
  /// In en, this message translates to:
  /// **'Cup'**
  String get productCup;

  /// No description provided for @productDisc.
  ///
  /// In en, this message translates to:
  /// **'Disc'**
  String get productDisc;

  /// No description provided for @productPeriodUnderwear.
  ///
  /// In en, this message translates to:
  /// **'Period underwear'**
  String get productPeriodUnderwear;

  /// No description provided for @productLiner.
  ///
  /// In en, this message translates to:
  /// **'Liners'**
  String get productLiner;

  /// No description provided for @settingsTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature unit'**
  String get settingsTemperature;

  /// No description provided for @unitCelsius.
  ///
  /// In en, this message translates to:
  /// **'°C'**
  String get unitCelsius;

  /// No description provided for @unitFahrenheit.
  ///
  /// In en, this message translates to:
  /// **'°F'**
  String get unitFahrenheit;

  /// No description provided for @settingsWeight.
  ///
  /// In en, this message translates to:
  /// **'Track weight'**
  String get settingsWeight;

  /// No description provided for @settingsWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Optional and off unless you turn it on. Your weights stay on this phone.'**
  String get settingsWeightHint;

  /// No description provided for @settingsWeightUnit.
  ///
  /// In en, this message translates to:
  /// **'Weight unit'**
  String get settingsWeightUnit;

  /// No description provided for @settingsWeightOpen.
  ///
  /// In en, this message translates to:
  /// **'Weight log and trend'**
  String get settingsWeightOpen;

  /// No description provided for @unitKg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @unitLb.
  ///
  /// In en, this message translates to:
  /// **'lb'**
  String get unitLb;

  /// No description provided for @weightTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightTitle;

  /// No description provided for @weightIntro.
  ///
  /// In en, this message translates to:
  /// **'Just your own numbers over time. No BMI, no targets unless you set one.'**
  String get weightIntro;

  /// No description provided for @weightOff.
  ///
  /// In en, this message translates to:
  /// **'Weight tracking is off. Turn it on to log your weight and see how it changes across your cycle.'**
  String get weightOff;

  /// No description provided for @weightTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on weight tracking'**
  String get weightTurnOn;

  /// No description provided for @weightEmpty.
  ///
  /// In en, this message translates to:
  /// **'No weights logged yet. Add one whenever you like; there is no need to weigh every day.'**
  String get weightEmpty;

  /// No description provided for @weightAdd.
  ///
  /// In en, this message translates to:
  /// **'Add weight'**
  String get weightAdd;

  /// No description provided for @weightEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit weight'**
  String get weightEdit;

  /// No description provided for @weightField.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightField;

  /// No description provided for @weightInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a weight from {min} to {max}'**
  String weightInvalid(String min, String max);

  /// No description provided for @weightDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date: {date}'**
  String weightDateLabel(String date);

  /// No description provided for @weightReplaceNote.
  ///
  /// In en, this message translates to:
  /// **'There is already a weight for this day. Saving replaces it.'**
  String get weightReplaceNote;

  /// No description provided for @weightDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete weight'**
  String get weightDelete;

  /// No description provided for @weightDeleted.
  ///
  /// In en, this message translates to:
  /// **'Weight deleted'**
  String get weightDeleted;

  /// No description provided for @weightLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get weightLatest;

  /// No description provided for @weightLatestOn.
  ///
  /// In en, this message translates to:
  /// **'on {date}'**
  String weightLatestOn(String date);

  /// No description provided for @weightChanges.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get weightChanges;

  /// No description provided for @weightChangeOver.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Last day} other{Last {days} days}}'**
  String weightChangeOver(int days);

  /// No description provided for @weightSinceStart.
  ///
  /// In en, this message translates to:
  /// **'Since your first weight ({date})'**
  String weightSinceStart(String date);

  /// No description provided for @weightNoChange.
  ///
  /// In en, this message translates to:
  /// **'Not enough weights yet'**
  String get weightNoChange;

  /// No description provided for @weightTrend.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get weightTrend;

  /// No description provided for @weightChartLabel.
  ///
  /// In en, this message translates to:
  /// **'Weight chart: {count} weights from {from} to {to}. Lowest {low}, highest {high}.'**
  String weightChartLabel(
    int count,
    String from,
    String to,
    String low,
    String high,
  );

  /// No description provided for @weightWaterNote.
  ///
  /// In en, this message translates to:
  /// **'Weight often goes up a little in the days before a period, mostly from water the body holds. That is common and usually passes once the period starts.'**
  String get weightWaterNote;

  /// No description provided for @weightSharpNote.
  ///
  /// In en, this message translates to:
  /// **'Your weight has changed by more than 5% in about a month. If that was not expected, it may be worth mentioning to a doctor.'**
  String get weightSharpNote;

  /// No description provided for @weightPatternTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight and your cycle'**
  String get weightPatternTitle;

  /// No description provided for @weightPatternRises.
  ///
  /// In en, this message translates to:
  /// **'Your weight is usually a little higher in the week before your period: about {amount} more than in the days after it, in {count} of {total} cycles.'**
  String weightPatternRises(String amount, int count, int total);

  /// No description provided for @weightPatternNone.
  ///
  /// In en, this message translates to:
  /// **'No clear link between your weight and your cycle so far.'**
  String get weightPatternNone;

  /// No description provided for @weightPatternWhy.
  ///
  /// In en, this message translates to:
  /// **'How this works: for each finished cycle, the average of the 7 days before the period is compared with the days between the period and ovulation.'**
  String get weightPatternWhy;

  /// No description provided for @weightNeedsCycles.
  ///
  /// In en, this message translates to:
  /// **'Needs weights before and after the period in {need} finished cycles; you have {have} so far.'**
  String weightNeedsCycles(int have, int need);

  /// No description provided for @weightSamePhase.
  ///
  /// In en, this message translates to:
  /// **'Same phase, recent cycles'**
  String get weightSamePhase;

  /// No description provided for @weightSamePhaseHint.
  ///
  /// In en, this message translates to:
  /// **'Average weight in each phase, so you can compare like with like.'**
  String get weightSamePhaseHint;

  /// No description provided for @weightSamePhaseCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle from {date}'**
  String weightSamePhaseCycle(String date);

  /// No description provided for @weightGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get weightGoal;

  /// No description provided for @weightGoalNone.
  ///
  /// In en, this message translates to:
  /// **'No goal set. A goal is optional.'**
  String get weightGoalNone;

  /// No description provided for @weightGoalValue.
  ///
  /// In en, this message translates to:
  /// **'Goal: {goal}'**
  String weightGoalValue(String goal);

  /// No description provided for @weightGoalToGo.
  ///
  /// In en, this message translates to:
  /// **'{amount} to go'**
  String weightGoalToGo(String amount);

  /// No description provided for @weightGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Reached'**
  String get weightGoalReached;

  /// No description provided for @weightGoalSet.
  ///
  /// In en, this message translates to:
  /// **'Set goal'**
  String get weightGoalSet;

  /// No description provided for @weightGoalChange.
  ///
  /// In en, this message translates to:
  /// **'Change goal'**
  String get weightGoalChange;

  /// No description provided for @weightGoalRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove goal'**
  String get weightGoalRemove;

  /// No description provided for @weightEntries.
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get weightEntries;

  /// No description provided for @weightInsightCard.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get weightInsightCard;

  /// No description provided for @weightInsightLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest: {value}'**
  String weightInsightLatest(String value);

  /// No description provided for @weightInsightNone.
  ///
  /// In en, this message translates to:
  /// **'No weights logged yet'**
  String get weightInsightNone;

  /// No description provided for @logWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get logWeightTitle;

  /// No description provided for @logWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Clear the field to remove it.'**
  String get logWeightHint;

  /// No description provided for @reportIncludeWeight.
  ///
  /// In en, this message translates to:
  /// **'Include weight'**
  String get reportIncludeWeight;

  /// No description provided for @reportIncludeWeightHint.
  ///
  /// In en, this message translates to:
  /// **'Adds your weights in this time to the summary. Off unless you choose it.'**
  String get reportIncludeWeightHint;

  /// No description provided for @settingsConditions.
  ///
  /// In en, this message translates to:
  /// **'Health conditions'**
  String get settingsConditions;

  /// No description provided for @settingsConditionsHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Changes which notes and limits Tithi uses, for example how long a cycle can be before it is called late. Your logs are never changed.'**
  String get settingsConditionsHint;

  /// No description provided for @conditionPcos.
  ///
  /// In en, this message translates to:
  /// **'PCOS'**
  String get conditionPcos;

  /// No description provided for @conditionEndometriosis.
  ///
  /// In en, this message translates to:
  /// **'Endometriosis'**
  String get conditionEndometriosis;

  /// No description provided for @conditionFibroids.
  ///
  /// In en, this message translates to:
  /// **'Fibroids'**
  String get conditionFibroids;

  /// No description provided for @conditionPerimenopause.
  ///
  /// In en, this message translates to:
  /// **'Perimenopause'**
  String get conditionPerimenopause;

  /// No description provided for @conditionMenopause.
  ///
  /// In en, this message translates to:
  /// **'Menopause'**
  String get conditionMenopause;

  /// No description provided for @noticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Worth knowing'**
  String get noticeTitle;

  /// No description provided for @noticeUrgentTitle.
  ///
  /// In en, this message translates to:
  /// **'Please check this'**
  String get noticeUrgentTitle;

  /// No description provided for @noticeNotDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'This is not a diagnosis.'**
  String get noticeNotDiagnosis;

  /// No description provided for @noticeLongPeriod.
  ///
  /// In en, this message translates to:
  /// **'Your last period lasted {days} days. Bleeding for more than a week is worth mentioning to a doctor.'**
  String noticeLongPeriod(int days);

  /// No description provided for @noticeVeryHeavyDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You logged 1 very heavy day this period.} other{You logged {count} very heavy days this period.}} Very heavy bleeding is worth mentioning to a doctor.'**
  String noticeVeryHeavyDays(int count);

  /// No description provided for @noticeManyProducts.
  ///
  /// In en, this message translates to:
  /// **'You logged {count} period products in one day. If you are soaking through a product every hour or two, please talk to a doctor.'**
  String noticeManyProducts(int count);

  /// No description provided for @noticeSeverePain.
  ///
  /// In en, this message translates to:
  /// **'You logged severe pain on {count} days this cycle. Pain that gets in the way of daily life is worth talking to a doctor about.'**
  String noticeSeverePain(int count);

  /// No description provided for @noticeCyclesShort.
  ///
  /// In en, this message translates to:
  /// **'Two of your last three cycles were shorter than {days} days. Consider mentioning this to a doctor.'**
  String noticeCyclesShort(int days);

  /// No description provided for @noticeCyclesLong.
  ///
  /// In en, this message translates to:
  /// **'Two of your last three cycles were longer than {days} days. Consider mentioning this to a doctor.'**
  String noticeCyclesLong(int days);

  /// No description provided for @noticeNoPeriod.
  ///
  /// In en, this message translates to:
  /// **'It has been {days} days since your last period started. If you could be pregnant, a test can tell you; otherwise consider talking to a doctor.'**
  String noticeNoPeriod(int days);

  /// No description provided for @noticeMenopauseMilestone.
  ///
  /// In en, this message translates to:
  /// **'It has been {days} days since your last period. Twelve months without a period is how menopause is usually recognised. A doctor can talk it through with you.'**
  String noticeMenopauseMilestone(int days);

  /// No description provided for @noticeBleedingInPregnancy.
  ///
  /// In en, this message translates to:
  /// **'You logged bleeding. Bleeding during pregnancy should always be checked: please contact your midwife or doctor.'**
  String get noticeBleedingInPregnancy;

  /// No description provided for @noticeBleedingAfterMenopause.
  ///
  /// In en, this message translates to:
  /// **'You logged bleeding. Bleeding after menopause should always be checked by a doctor.'**
  String get noticeBleedingAfterMenopause;

  /// No description provided for @noticeTtcCheckIn.
  ///
  /// In en, this message translates to:
  /// **'You have been trying for about {months} months. Many people talk to a doctor after 12 months of trying, or after 6 months if they are 35 or older.'**
  String noticeTtcCheckIn(int months);

  /// No description provided for @pmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Before your period'**
  String get pmsTitle;

  /// No description provided for @pmsPattern.
  ///
  /// In en, this message translates to:
  /// **'In {count} of your last {total} cycles, your logs show symptoms in the week before your period that ease after it.'**
  String pmsPattern(int count, int total);

  /// No description provided for @pmsPmddPattern.
  ///
  /// In en, this message translates to:
  /// **'In {count} of your last {total} cycles, your logs show strong mood symptoms in the week before your period that ease after it. This pattern can be similar to PMDD. If it affects your daily life, a doctor can help; only a doctor can diagnose PMDD.'**
  String pmsPmddPattern(int count, int total);

  /// No description provided for @pmsTopSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Most common: {symptoms}'**
  String pmsTopSymptoms(String symptoms);

  /// No description provided for @pmsHowMeasured.
  ///
  /// In en, this message translates to:
  /// **'Compares the 7 days before each period with days 4 to 10 of the cycle.'**
  String get pmsHowMeasured;

  /// No description provided for @pregnancyWeek.
  ///
  /// In en, this message translates to:
  /// **'Week {week} of pregnancy'**
  String pregnancyWeek(int week);

  /// No description provided for @pregnancyDue.
  ///
  /// In en, this message translates to:
  /// **'Estimated due date: {date}'**
  String pregnancyDue(String date);

  /// No description provided for @pregnancyHint.
  ///
  /// In en, this message translates to:
  /// **'Counted from the start of your last period. The dates from your midwife or doctor come first.'**
  String get pregnancyHint;

  /// No description provided for @postpartumWeeks.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =0{Less than a week since birth} =1{1 week since birth} other{{weeks} weeks since birth}}'**
  String postpartumWeeks(int weeks);

  /// No description provided for @postpartumHint.
  ///
  /// In en, this message translates to:
  /// **'Bleeding for several weeks after birth is common. If you soak through a pad in an hour or less, contact a doctor straight away.'**
  String get postpartumHint;

  /// No description provided for @medsTitle.
  ///
  /// In en, this message translates to:
  /// **'Medications and birth control'**
  String get medsTitle;

  /// No description provided for @medsSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'Pills, patches, rings, injections and supplements'**
  String get medsSettingsHint;

  /// No description provided for @medsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing added yet. Add a pill, patch, ring, injection or supplement to keep track of doses.'**
  String get medsEmpty;

  /// No description provided for @medsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get medsAdd;

  /// No description provided for @medsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add medication'**
  String get medsAddTitle;

  /// No description provided for @medsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit medication'**
  String get medsEditTitle;

  /// No description provided for @medsName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get medsName;

  /// No description provided for @medsNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get medsNameRequired;

  /// No description provided for @medsKind.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get medsKind;

  /// No description provided for @medKindPill.
  ///
  /// In en, this message translates to:
  /// **'Pill'**
  String get medKindPill;

  /// No description provided for @medKindPatch.
  ///
  /// In en, this message translates to:
  /// **'Patch'**
  String get medKindPatch;

  /// No description provided for @medKindRing.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get medKindRing;

  /// No description provided for @medKindInjection.
  ///
  /// In en, this message translates to:
  /// **'Injection'**
  String get medKindInjection;

  /// No description provided for @medKindSupplement.
  ///
  /// In en, this message translates to:
  /// **'Supplement'**
  String get medKindSupplement;

  /// No description provided for @medKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get medKindOther;

  /// No description provided for @medsSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get medsSchedule;

  /// No description provided for @scheduleDaily.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get scheduleDaily;

  /// No description provided for @scheduleCyclic.
  ///
  /// In en, this message translates to:
  /// **'{active} days on, {pause} days off'**
  String scheduleCyclic(int active, int pause);

  /// No description provided for @scheduleEveryNDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Every day} other{Every {days} days}}'**
  String scheduleEveryNDays(int days);

  /// No description provided for @scheduleAsNeeded.
  ///
  /// In en, this message translates to:
  /// **'When needed'**
  String get scheduleAsNeeded;

  /// No description provided for @medsTime.
  ///
  /// In en, this message translates to:
  /// **'Time: {time}'**
  String medsTime(String time);

  /// No description provided for @medsInterval.
  ///
  /// In en, this message translates to:
  /// **'Every how many days'**
  String get medsInterval;

  /// No description provided for @medsActiveDays.
  ///
  /// In en, this message translates to:
  /// **'Days on'**
  String get medsActiveDays;

  /// No description provided for @medsBreakDays.
  ///
  /// In en, this message translates to:
  /// **'Days off'**
  String get medsBreakDays;

  /// No description provided for @medsStarts.
  ///
  /// In en, this message translates to:
  /// **'Starts: {date}'**
  String medsStarts(String date);

  /// No description provided for @medsToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get medsToday;

  /// No description provided for @medsNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due today.'**
  String get medsNothingDue;

  /// No description provided for @medsTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get medsTaken;

  /// No description provided for @medsSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get medsSkipped;

  /// No description provided for @medsUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get medsUndo;

  /// No description provided for @medsStop.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking'**
  String get medsStop;

  /// No description provided for @medsStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get medsStopped;

  /// No description provided for @medsAllTitle.
  ///
  /// In en, this message translates to:
  /// **'All medications'**
  String get medsAllTitle;

  /// No description provided for @medsDoseSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}: {state}'**
  String medsDoseSemantics(String name, String state);

  /// No description provided for @medsNotMarked.
  ///
  /// In en, this message translates to:
  /// **'not marked yet'**
  String get medsNotMarked;

  /// No description provided for @noticeCyclesVary.
  ///
  /// In en, this message translates to:
  /// **'Your recent cycles varied by {days} days. Cycles that vary this much are worth mentioning to a doctor.'**
  String noticeCyclesVary(int days);

  /// No description provided for @navPlanner.
  ///
  /// In en, this message translates to:
  /// **'Planner'**
  String get navPlanner;

  /// No description provided for @navInsights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get navInsights;

  /// No description provided for @notifChannelName.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifChannelName;

  /// No description provided for @notifChannelDescription.
  ///
  /// In en, this message translates to:
  /// **'Period, fertile window, medication and product reminders you set up in Tithi.'**
  String get notifChannelDescription;

  /// No description provided for @notifDiscreetTitle.
  ///
  /// In en, this message translates to:
  /// **'Tithi'**
  String get notifDiscreetTitle;

  /// No description provided for @notifDiscreetBody.
  ///
  /// In en, this message translates to:
  /// **'You have a reminder.'**
  String get notifDiscreetBody;

  /// No description provided for @notifPeriodTitle.
  ///
  /// In en, this message translates to:
  /// **'Period coming up'**
  String get notifPeriodTitle;

  /// No description provided for @notifPeriodBody.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Your period may start today.} =1{Your period may start tomorrow.} other{Your period may start in about {days} days.}}'**
  String notifPeriodBody(int days);

  /// No description provided for @notifFertileTitle.
  ///
  /// In en, this message translates to:
  /// **'Fertile window'**
  String get notifFertileTitle;

  /// No description provided for @notifFertileBody.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Your estimated fertile window starts today.} =1{Your estimated fertile window starts tomorrow.} other{Your estimated fertile window starts in {days} days.}} It is an estimate, not a method of contraception.'**
  String notifFertileBody(int days);

  /// No description provided for @notifMedicationTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for {name}'**
  String notifMedicationTitle(String name);

  /// No description provided for @notifMedicationBody.
  ///
  /// In en, this message translates to:
  /// **'Open Tithi to mark it taken.'**
  String get notifMedicationBody;

  /// No description provided for @notifProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to check your period product'**
  String get notifProductTitle;

  /// No description provided for @notifProductBody.
  ///
  /// In en, this message translates to:
  /// **'It has been about {hours} hours. Changing regularly helps prevent irritation and infection.'**
  String notifProductBody(int hours);

  /// No description provided for @notifLateTitle.
  ///
  /// In en, this message translates to:
  /// **'Is your period here?'**
  String get notifLateTitle;

  /// No description provided for @notifLateBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to log it, or let Tithi know it hasn\'t started yet.'**
  String get notifLateBody;

  /// No description provided for @notifTestTitle.
  ///
  /// In en, this message translates to:
  /// **'Test reminder'**
  String get notifTestTitle;

  /// No description provided for @notifTestBody.
  ///
  /// In en, this message translates to:
  /// **'Reminders from Tithi will look like this.'**
  String get notifTestBody;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @remindersIntro.
  ///
  /// In en, this message translates to:
  /// **'Reminders are off until you turn them on. They are worked out on your phone; nothing is sent anywhere.'**
  String get remindersIntro;

  /// No description provided for @reminderPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get reminderPeriod;

  /// No description provided for @reminderPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'Before your next predicted period'**
  String get reminderPeriodHint;

  /// No description provided for @reminderFertile.
  ///
  /// In en, this message translates to:
  /// **'Fertile window'**
  String get reminderFertile;

  /// No description provided for @reminderFertileHint.
  ///
  /// In en, this message translates to:
  /// **'Before your estimated fertile window. Not a method of contraception.'**
  String get reminderFertileHint;

  /// No description provided for @reminderMedication.
  ///
  /// In en, this message translates to:
  /// **'Medications'**
  String get reminderMedication;

  /// No description provided for @reminderMedicationHint.
  ///
  /// In en, this message translates to:
  /// **'At each medication\'s own time, set in Medications'**
  String get reminderMedicationHint;

  /// No description provided for @reminderProduct.
  ///
  /// In en, this message translates to:
  /// **'Product change'**
  String get reminderProduct;

  /// No description provided for @reminderProductHint.
  ///
  /// In en, this message translates to:
  /// **'A few hours after you log a pad, tampon, cup or other product today'**
  String get reminderProductHint;

  /// No description provided for @reminderLate.
  ///
  /// In en, this message translates to:
  /// **'Is your period here?'**
  String get reminderLate;

  /// No description provided for @reminderLateHint.
  ///
  /// In en, this message translates to:
  /// **'Once a day when your period seems late. Stops as soon as you log it.'**
  String get reminderLateHint;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get reminderTime;

  /// No description provided for @reminderDaysBefore.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{On the day} =1{1 day before} other{{days} days before}}'**
  String reminderDaysBefore(int days);

  /// No description provided for @reminderAfterHours.
  ///
  /// In en, this message translates to:
  /// **'After {hours} hours'**
  String reminderAfterHours(int hours);

  /// No description provided for @reminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Tithi. Turn them on in your phone\'s settings to get reminders.'**
  String get reminderPermissionDenied;

  /// No description provided for @reminderSyncError.
  ///
  /// In en, this message translates to:
  /// **'Reminders could not be scheduled. Tithi will try again the next time you open it.'**
  String get reminderSyncError;

  /// No description provided for @reminderNotPredicting.
  ///
  /// In en, this message translates to:
  /// **'Period and fertile window reminders are paused while Tithi is not predicting periods (for example in pregnancy or menopause mode).'**
  String get reminderNotPredicting;

  /// No description provided for @reminderExactTitle.
  ///
  /// In en, this message translates to:
  /// **'Exact medication times'**
  String get reminderExactTitle;

  /// No description provided for @reminderExactBody.
  ///
  /// In en, this message translates to:
  /// **'To save battery, Android may deliver reminders a few minutes late. Allow exact alarms so medication reminders arrive on time.'**
  String get reminderExactBody;

  /// No description provided for @reminderExactAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get reminderExactAllow;

  /// No description provided for @reminderTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get reminderTest;

  /// No description provided for @reminderTestSent.
  ///
  /// In en, this message translates to:
  /// **'Test reminder sent.'**
  String get reminderTestSent;

  /// No description provided for @reminderBatteryTitle.
  ///
  /// In en, this message translates to:
  /// **'If reminders don\'t arrive'**
  String get reminderBatteryTitle;

  /// No description provided for @reminderBatteryBody.
  ///
  /// In en, this message translates to:
  /// **'Some phones stop apps in the background to save battery. If reminders are late or missing, set Tithi\'s battery use to Unrestricted in your phone\'s settings.'**
  String get reminderBatteryBody;

  /// No description provided for @settingsRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'Period, fertile window, medications, products'**
  String get settingsRemindersHint;

  /// No description provided for @settingsDiscreet.
  ///
  /// In en, this message translates to:
  /// **'Discreet mode'**
  String get settingsDiscreet;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Gentle vibrations'**
  String get settingsHaptics;

  /// No description provided for @settingsHapticsHint.
  ///
  /// In en, this message translates to:
  /// **'A light tap when you save a log, add a period or flip a switch.'**
  String get settingsHapticsHint;

  /// No description provided for @settingsDiscreetHint.
  ///
  /// In en, this message translates to:
  /// **'Notifications and the home-screen widget never mention periods, cycles or medication names.'**
  String get settingsDiscreetHint;

  /// No description provided for @insightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insightsTitle;

  /// No description provided for @insightsIntro.
  ///
  /// In en, this message translates to:
  /// **'Patterns from your own logs. Each one shows how sure it is and how much data it uses.'**
  String get insightsIntro;

  /// No description provided for @insightsCycles.
  ///
  /// In en, this message translates to:
  /// **'Your cycles'**
  String get insightsCycles;

  /// No description provided for @insightsCycleAverage.
  ///
  /// In en, this message translates to:
  /// **'Average cycle: {days} days'**
  String insightsCycleAverage(int days);

  /// No description provided for @insightsCycleRange.
  ///
  /// In en, this message translates to:
  /// **'Shortest {shortest} days, longest {longest} days'**
  String insightsCycleRange(int shortest, int longest);

  /// No description provided for @insightsPeriodAverage.
  ///
  /// In en, this message translates to:
  /// **'Average period: {days} days'**
  String insightsPeriodAverage(int days);

  /// No description provided for @insightsCyclesSteady.
  ///
  /// In en, this message translates to:
  /// **'Your cycle lengths have been fairly steady.'**
  String get insightsCyclesSteady;

  /// No description provided for @insightsCyclesVary.
  ///
  /// In en, this message translates to:
  /// **'Your cycle lengths vary by {days} days. Some variation is common; cycles that often vary by more than 7 to 9 days are worth mentioning to a doctor.'**
  String insightsCyclesVary(int days);

  /// No description provided for @insightsBasedOnCycles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Based on 1 cycle} other{Based on {count} cycles}}'**
  String insightsBasedOnCycles(int count);

  /// No description provided for @insightsBasedOnDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Based on 1 logged day} other{Based on {count} logged days}}'**
  String insightsBasedOnDays(int count);

  /// No description provided for @insightsNeedsCycles.
  ///
  /// In en, this message translates to:
  /// **'Needs {need} finished cycles; you have {have} so far. Keep logging your periods.'**
  String insightsNeedsCycles(int have, int need);

  /// No description provided for @insightsNeedsDays.
  ///
  /// In en, this message translates to:
  /// **'Needs {need} logged days across at least 2 finished cycles; you have {have} so far.'**
  String insightsNeedsDays(int have, int need);

  /// No description provided for @insightsSymptomTiming.
  ///
  /// In en, this message translates to:
  /// **'Symptom timing'**
  String get insightsSymptomTiming;

  /// No description provided for @insightsSymptomInPhase.
  ///
  /// In en, this message translates to:
  /// **'{symptom}: mostly in the {phase} ({count} of {total} cycles)'**
  String insightsSymptomInPhase(
    String symptom,
    String phase,
    int count,
    int total,
  );

  /// No description provided for @insightsNoSymptomTiming.
  ///
  /// In en, this message translates to:
  /// **'No symptom clearly follows your cycle yet.'**
  String get insightsNoSymptomTiming;

  /// No description provided for @insightsMood.
  ///
  /// In en, this message translates to:
  /// **'Mood across your cycle'**
  String get insightsMood;

  /// No description provided for @insightsEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy across your cycle'**
  String get insightsEnergy;

  /// No description provided for @insightsLowHigh.
  ///
  /// In en, this message translates to:
  /// **'Usually lowest in the {lowest} and highest in the {highest}.'**
  String insightsLowHigh(String lowest, String highest);

  /// No description provided for @insightsSteady.
  ///
  /// In en, this message translates to:
  /// **'Fairly steady across your cycle.'**
  String get insightsSteady;

  /// No description provided for @insightsPhaseAverage.
  ///
  /// In en, this message translates to:
  /// **'{phase}: {value} out of 5'**
  String insightsPhaseAverage(String phase, String value);

  /// No description provided for @insightsNoPms.
  ///
  /// In en, this message translates to:
  /// **'Your logs show no clear pattern of symptoms in the week before your period.'**
  String get insightsNoPms;

  /// No description provided for @insightsHowMeasured.
  ///
  /// In en, this message translates to:
  /// **'How this works: the phases of past cycles are estimated from your logged period starts, with ovulation about 14 days before the next period. Only finished cycles are used.'**
  String get insightsHowMeasured;

  /// No description provided for @plannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Planner'**
  String get plannerTitle;

  /// No description provided for @plannerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add plan'**
  String get plannerAdd;

  /// No description provided for @plannerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit plan'**
  String get plannerEdit;

  /// No description provided for @plannerWhat.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get plannerWhat;

  /// No description provided for @plannerTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Give your plan a name.'**
  String get plannerTitleRequired;

  /// No description provided for @plannerDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get plannerDay;

  /// No description provided for @planNotePeriod.
  ///
  /// In en, this message translates to:
  /// **'Your period may start around then.'**
  String get planNotePeriod;

  /// No description provided for @planNoteFertile.
  ///
  /// In en, this message translates to:
  /// **'This may be in your estimated fertile window. It is not a method of contraception.'**
  String get planNoteFertile;

  /// No description provided for @planNoteRough.
  ///
  /// In en, this message translates to:
  /// **'This is a rough estimate.'**
  String get planNoteRough;

  /// No description provided for @plannerNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get plannerNotes;

  /// No description provided for @plannerSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get plannerSave;

  /// No description provided for @plannerDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete plan'**
  String get plannerDelete;

  /// No description provided for @plannerEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No plans yet'**
  String get plannerEmptyTitle;

  /// No description provided for @plannerEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap Add plan. When you choose a day, Tithi can suggest days that often suit your plan.'**
  String get plannerEmptyBody;

  /// No description provided for @plannerGoodDays.
  ///
  /// In en, this message translates to:
  /// **'Days that often suit this'**
  String get plannerGoodDays;

  /// No description provided for @planCategoryWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get planCategoryWorkout;

  /// No description provided for @planCategoryWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get planCategoryWork;

  /// No description provided for @planCategorySocial.
  ///
  /// In en, this message translates to:
  /// **'Social'**
  String get planCategorySocial;

  /// No description provided for @planCategorySelfCare.
  ///
  /// In en, this message translates to:
  /// **'Self-care'**
  String get planCategorySelfCare;

  /// No description provided for @planCategoryTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get planCategoryTravel;

  /// No description provided for @planCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get planCategoryOther;

  /// No description provided for @planWhyWorkout.
  ///
  /// In en, this message translates to:
  /// **'Energy is often higher in the follicular and ovulatory phases.'**
  String get planWhyWorkout;

  /// No description provided for @planWhyWork.
  ///
  /// In en, this message translates to:
  /// **'Focus and energy are often higher in the follicular and ovulatory phases.'**
  String get planWhyWork;

  /// No description provided for @planWhySocial.
  ///
  /// In en, this message translates to:
  /// **'Many people feel most social around ovulation.'**
  String get planWhySocial;

  /// No description provided for @planWhySelfCare.
  ///
  /// In en, this message translates to:
  /// **'Rest often helps most around your period and late in the luteal phase.'**
  String get planWhySelfCare;

  /// No description provided for @planWhyTravel.
  ///
  /// In en, this message translates to:
  /// **'Days outside your predicted period.'**
  String get planWhyTravel;

  /// No description provided for @planWhyPersonal.
  ///
  /// In en, this message translates to:
  /// **'Based on your own energy logs.'**
  String get planWhyPersonal;

  /// No description provided for @widgetFallback.
  ///
  /// In en, this message translates to:
  /// **'Open Tithi to log today'**
  String get widgetFallback;

  /// No description provided for @widgetCycleDay.
  ///
  /// In en, this message translates to:
  /// **'Cycle day {day}'**
  String widgetCycleDay(int day);

  /// No description provided for @widgetDiscreetDay.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String widgetDiscreetDay(int day);

  /// No description provided for @widgetPhaseLine.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{{phase} · period may start today} =1{{phase} · period may start tomorrow} other{{phase} · period in about {days} days}}'**
  String widgetPhaseLine(String phase, int days);

  /// No description provided for @widgetPeriodLine.
  ///
  /// In en, this message translates to:
  /// **'Period · day {day}'**
  String widgetPeriodLine(int day);

  /// No description provided for @widgetPeriodExpected.
  ///
  /// In en, this message translates to:
  /// **'Period expected'**
  String get widgetPeriodExpected;

  /// No description provided for @whyPersonal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Personal estimate from your last cycle.} other{Personal estimate from your last {count} cycles.}}'**
  String whyPersonal(int count);

  /// No description provided for @whyPersonalSignal.
  ///
  /// In en, this message translates to:
  /// **'It also uses the ovulation sign you logged this cycle.'**
  String get whyPersonalSignal;

  /// No description provided for @mlModelTitle.
  ///
  /// In en, this message translates to:
  /// **'How your next period is predicted'**
  String get mlModelTitle;

  /// No description provided for @mlModelPersonal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Personal estimate, worked out on your phone from your last cycle.} other{Personal estimate, worked out on your phone from your last {count} cycles.}}'**
  String mlModelPersonal(int count);

  /// No description provided for @mlModelSignal.
  ///
  /// In en, this message translates to:
  /// **'It also uses the ovulation test or temperature rise you logged this cycle.'**
  String get mlModelSignal;

  /// No description provided for @mlModelLuteal.
  ///
  /// In en, this message translates to:
  /// **'From your past logs, your period usually starts about {days} days after ovulation.'**
  String mlModelLuteal(int days);

  /// No description provided for @mlModelColdStart.
  ///
  /// In en, this message translates to:
  /// **'Standard estimate: the personal model starts once you have 3 cycles logged.'**
  String get mlModelColdStart;

  /// No description provided for @mlModelUnsure.
  ///
  /// In en, this message translates to:
  /// **'Standard estimate: your recent cycles vary too much for the personal model to be sure, so Tithi uses the average of your recent cycles.'**
  String get mlModelUnsure;

  /// No description provided for @mlModelStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard estimate: a weighted average of your recent cycles.'**
  String get mlModelStandard;

  /// No description provided for @mlModelPaused.
  ///
  /// In en, this message translates to:
  /// **'Predictions are paused in your current mode.'**
  String get mlModelPaused;

  /// No description provided for @mlModelNoData.
  ///
  /// In en, this message translates to:
  /// **'Log a period start to get a prediction.'**
  String get mlModelNoData;

  /// No description provided for @mlModelHow.
  ///
  /// In en, this message translates to:
  /// **'Both estimates run only on your phone. The personal model is used only when it is sure enough; otherwise the standard estimate is shown.'**
  String get mlModelHow;

  /// No description provided for @mlUnusualTitle.
  ///
  /// In en, this message translates to:
  /// **'Unusual for you'**
  String get mlUnusualTitle;

  /// No description provided for @mlUnusualNone.
  ///
  /// In en, this message translates to:
  /// **'Your latest cycle and period were within your usual range.'**
  String get mlUnusualNone;

  /// No description provided for @mlUnusualCycle.
  ///
  /// In en, this message translates to:
  /// **'Your last cycle was {days} days. Yours are usually {usual} days.'**
  String mlUnusualCycle(int days, String usual);

  /// No description provided for @mlUnusualPeriod.
  ///
  /// In en, this message translates to:
  /// **'Your last period lasted {days} days. Yours usually last {usual} days.'**
  String mlUnusualPeriod(int days, String usual);

  /// No description provided for @mlUnusualHeavy.
  ///
  /// In en, this message translates to:
  /// **'You logged {days} heavy days in your last period. You usually log {usual}.'**
  String mlUnusualHeavy(int days, String usual);

  /// No description provided for @mlRange.
  ///
  /// In en, this message translates to:
  /// **'{low} to {high}'**
  String mlRange(int low, int high);

  /// No description provided for @mlUnusualAdvice.
  ///
  /// In en, this message translates to:
  /// **'One unusual cycle is often nothing to worry about. If it keeps happening, or you feel unwell, consider talking to a doctor.'**
  String get mlUnusualAdvice;

  /// No description provided for @mlLeadsTitle.
  ///
  /// In en, this message translates to:
  /// **'When symptoms start'**
  String get mlLeadsTitle;

  /// No description provided for @mlLeadDays.
  ///
  /// In en, this message translates to:
  /// **'{symptom} tends to start about {days, plural, =1{1 day} other{{days} days}} before your period ({count} of {total} cycles).'**
  String mlLeadDays(String symptom, int days, int count, int total);

  /// No description provided for @mlLeadsNone.
  ///
  /// In en, this message translates to:
  /// **'No symptom clearly starts at the same time before your period yet.'**
  String get mlLeadsNone;

  /// No description provided for @mlLinksTitle.
  ///
  /// In en, this message translates to:
  /// **'Links in your logs'**
  String get mlLinksTitle;

  /// No description provided for @mlLinkSleepMoodUp.
  ///
  /// In en, this message translates to:
  /// **'On days after more sleep, your mood tends to be better.'**
  String get mlLinkSleepMoodUp;

  /// No description provided for @mlLinkSleepMoodDown.
  ///
  /// In en, this message translates to:
  /// **'On days after more sleep, your mood tends to be lower.'**
  String get mlLinkSleepMoodDown;

  /// No description provided for @mlLinkSleepEnergyUp.
  ///
  /// In en, this message translates to:
  /// **'On days after more sleep, your energy tends to be higher.'**
  String get mlLinkSleepEnergyUp;

  /// No description provided for @mlLinkSleepEnergyDown.
  ///
  /// In en, this message translates to:
  /// **'On days after more sleep, your energy tends to be lower.'**
  String get mlLinkSleepEnergyDown;

  /// No description provided for @mlLinkStressMoodDown.
  ///
  /// In en, this message translates to:
  /// **'On more stressful days, your mood tends to be lower.'**
  String get mlLinkStressMoodDown;

  /// No description provided for @mlLinkStressMoodUp.
  ///
  /// In en, this message translates to:
  /// **'On more stressful days, your mood tends to be higher.'**
  String get mlLinkStressMoodUp;

  /// No description provided for @mlLinkStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong link'**
  String get mlLinkStrong;

  /// No description provided for @mlLinkModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate link'**
  String get mlLinkModerate;

  /// No description provided for @mlLinkDays.
  ///
  /// In en, this message translates to:
  /// **'{label} · {days} days'**
  String mlLinkDays(String label, int days);

  /// No description provided for @mlLinksNone.
  ///
  /// In en, this message translates to:
  /// **'No clear links between sleep, stress, mood and energy yet.'**
  String get mlLinksNone;

  /// No description provided for @mlLinksNeeds.
  ///
  /// In en, this message translates to:
  /// **'Needs {need} days with sleep or stress logged together with mood or energy; you have {have} so far.'**
  String mlLinksNeeds(int have, int need);

  /// No description provided for @mlLinksCaution.
  ///
  /// In en, this message translates to:
  /// **'A link is not proof that one causes the other.'**
  String get mlLinksCaution;

  /// No description provided for @mlForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Mood and energy forecast'**
  String get mlForecastTitle;

  /// No description provided for @mlMetricMood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get mlMetricMood;

  /// No description provided for @mlMetricEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get mlMetricEnergy;

  /// No description provided for @mlForecastGood.
  ///
  /// In en, this message translates to:
  /// **'{metric}: likely better than usual on {dates}'**
  String mlForecastGood(String metric, String dates);

  /// No description provided for @mlForecastLow.
  ///
  /// In en, this message translates to:
  /// **'{metric}: may be lower than usual on {dates}'**
  String mlForecastLow(String metric, String dates);

  /// No description provided for @mlForecastSteady.
  ///
  /// In en, this message translates to:
  /// **'{metric}: no clear ups or downs expected in the next 2 weeks.'**
  String mlForecastSteady(String metric);

  /// No description provided for @mlForecastAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Checked on your past cycles: {percent}% closer than just using your average.'**
  String mlForecastAccuracy(int percent);

  /// No description provided for @mlForecastNeeds.
  ///
  /// In en, this message translates to:
  /// **'{metric}: not enough to forecast yet. It needs at least 20 logs over 3 finished cycles, and must predict your past days better than your average does. You have {have} logs so far.'**
  String mlForecastNeeds(String metric, int have);

  /// No description provided for @mlForecastHow.
  ///
  /// In en, this message translates to:
  /// **'A forecast, not a promise: worked out from how your logs change across your cycle.'**
  String get mlForecastHow;

  /// No description provided for @askTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask Tithi'**
  String get askTitle;

  /// No description provided for @askIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask about your cycle. Answers are worked out on your phone from your own logs, using simple rules. Nothing is sent anywhere.'**
  String get askIntro;

  /// No description provided for @askOpen.
  ///
  /// In en, this message translates to:
  /// **'Ask a question'**
  String get askOpen;

  /// No description provided for @askOptInTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on Ask Tithi?'**
  String get askOptInTitle;

  /// No description provided for @askOptInBody.
  ///
  /// In en, this message translates to:
  /// **'Ask Tithi answers questions using your own data, on your phone. It does not use the internet and does not keep your questions. It cannot diagnose anything.'**
  String get askOptInBody;

  /// No description provided for @askTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get askTurnOn;

  /// No description provided for @askTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off Ask Tithi'**
  String get askTurnOff;

  /// No description provided for @askHint.
  ///
  /// In en, this message translates to:
  /// **'Type a question'**
  String get askHint;

  /// No description provided for @askSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get askSend;

  /// No description provided for @askSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Try asking'**
  String get askSuggestions;

  /// No description provided for @askQ_nextPeriod.
  ///
  /// In en, this message translates to:
  /// **'When is my next period?'**
  String get askQ_nextPeriod;

  /// No description provided for @askQ_late.
  ///
  /// In en, this message translates to:
  /// **'Why is my period late?'**
  String get askQ_late;

  /// No description provided for @askQ_fertile.
  ///
  /// In en, this message translates to:
  /// **'When is my fertile window?'**
  String get askQ_fertile;

  /// No description provided for @askQ_regularity.
  ///
  /// In en, this message translates to:
  /// **'How regular are my cycles?'**
  String get askQ_regularity;

  /// No description provided for @askQ_patterns.
  ///
  /// In en, this message translates to:
  /// **'What patterns do you see?'**
  String get askQ_patterns;

  /// No description provided for @askQ_mood.
  ///
  /// In en, this message translates to:
  /// **'How might I feel in the next 2 weeks?'**
  String get askQ_mood;

  /// No description provided for @askQ_doctor.
  ///
  /// In en, this message translates to:
  /// **'What should I tell my doctor?'**
  String get askQ_doctor;

  /// No description provided for @askQ_howItWorks.
  ///
  /// In en, this message translates to:
  /// **'How do you make predictions?'**
  String get askQ_howItWorks;

  /// No description provided for @askCrisis.
  ///
  /// In en, this message translates to:
  /// **'I\'m really sorry you\'re feeling this way. Please reach out now: call your local emergency number, or contact a crisis line or someone you trust. You don\'t have to go through this alone.'**
  String get askCrisis;

  /// No description provided for @askUrgent.
  ///
  /// In en, this message translates to:
  /// **'That may need urgent care. Please contact a doctor now, or your local emergency number if you feel very unwell. Signs that need help quickly include soaking through a pad or tampon every hour, fainting, severe pain, a high fever, or bleeding during pregnancy.'**
  String get askUrgent;

  /// No description provided for @askNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Your next period is likely between {start} and {end}. Confidence: {confidence}.'**
  String askNextPeriod(String start, String end, String confidence);

  /// No description provided for @askNoPrediction.
  ///
  /// In en, this message translates to:
  /// **'I can\'t predict your next period yet. Log a period start and I\'ll estimate the next one.'**
  String get askNoPrediction;

  /// No description provided for @askPaused.
  ///
  /// In en, this message translates to:
  /// **'Predictions are paused in your current mode, so I can\'t estimate your next period.'**
  String get askPaused;

  /// No description provided for @askLate.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Your period is about 1 day later than the predicted range.} other{Your period is about {days} days later than the predicted range.}}'**
  String askLate(int days);

  /// No description provided for @askNotLate.
  ///
  /// In en, this message translates to:
  /// **'Your period isn\'t late: it\'s expected between {start} and {end}.'**
  String askNotLate(String start, String end);

  /// No description provided for @askLateReasons.
  ///
  /// In en, this message translates to:
  /// **'Periods can come late because of stress, illness, travel, changes in weight or exercise, breastfeeding or changes in contraception. If you could be pregnant, a test can tell you. If your periods are often late or stop, consider talking to a doctor.'**
  String get askLateReasons;

  /// No description provided for @askFertile.
  ///
  /// In en, this message translates to:
  /// **'Your estimated fertile window is {start} to {end}, with ovulation likely around {ovulation}.'**
  String askFertile(String start, String end, String ovulation);

  /// No description provided for @askNoFertile.
  ///
  /// In en, this message translates to:
  /// **'I can\'t estimate your fertile window right now.'**
  String get askNoFertile;

  /// No description provided for @askPatternsNone.
  ///
  /// In en, this message translates to:
  /// **'I don\'t see clear patterns yet. The more you log, the more I can tell you.'**
  String get askPatternsNone;

  /// No description provided for @askDoctorIntro.
  ///
  /// In en, this message translates to:
  /// **'Things you could mention to your doctor:'**
  String get askDoctorIntro;

  /// No description provided for @askDoctorNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing in your logs stands out. Mention anything that worries you, even if it isn\'t here.'**
  String get askDoctorNothing;

  /// No description provided for @askHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'Tithi predicts from your own period history: a weighted average of your recent cycles, and a small personal model once you have 3 or more cycles. If you log ovulation tests or temperature, it uses those too. Everything runs on your phone; nothing is sent anywhere.'**
  String get askHowItWorks;

  /// No description provided for @askUnknown.
  ///
  /// In en, this message translates to:
  /// **'I\'m not sure I understood. Try one of these questions:'**
  String get askUnknown;

  /// No description provided for @askDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Tithi is not a doctor, and this is not a diagnosis.'**
  String get askDisclaimer;

  /// No description provided for @askYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get askYou;

  /// No description provided for @settingsAskTithi.
  ///
  /// In en, this message translates to:
  /// **'Ask Tithi'**
  String get settingsAskTithi;

  /// No description provided for @settingsAskTithiHint.
  ///
  /// In en, this message translates to:
  /// **'Answers questions from your own data, on your phone'**
  String get settingsAskTithiHint;

  /// No description provided for @settingsAskTipsAgain.
  ///
  /// In en, this message translates to:
  /// **'Show Ask Tithi tips again'**
  String get settingsAskTipsAgain;

  /// No description provided for @settingsAskTipsAgainHint.
  ///
  /// In en, this message translates to:
  /// **'The suggested questions appear the next time you open Ask Tithi'**
  String get settingsAskTipsAgainHint;

  /// No description provided for @settingsAskTipsAgainDone.
  ///
  /// In en, this message translates to:
  /// **'Tips will show the next time you open Ask Tithi.'**
  String get settingsAskTipsAgainDone;

  /// No description provided for @settingsYourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsYourData;

  /// No description provided for @settingsReport.
  ///
  /// In en, this message translates to:
  /// **'Doctor report (PDF)'**
  String get settingsReport;

  /// No description provided for @settingsReportHint.
  ///
  /// In en, this message translates to:
  /// **'A summary of your cycles, symptoms and medications for a doctor'**
  String get settingsReportHint;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export to a spreadsheet (CSV)'**
  String get settingsExport;

  /// No description provided for @settingsExportHint.
  ///
  /// In en, this message translates to:
  /// **'Every logged day in one file'**
  String get settingsExportHint;

  /// No description provided for @settingsImport.
  ///
  /// In en, this message translates to:
  /// **'Import period history (CSV)'**
  String get settingsImport;

  /// No description provided for @settingsImportHint.
  ///
  /// In en, this message translates to:
  /// **'From another app or a Tithi export'**
  String get settingsImportHint;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import period history'**
  String get importTitle;

  /// No description provided for @importIntro.
  ///
  /// In en, this message translates to:
  /// **'Bring in past periods from a CSV file, for example one exported from another app or from Tithi. The file is read on this phone and never uploaded. Nothing already in Tithi is changed.'**
  String get importIntro;

  /// No description provided for @importPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a CSV file'**
  String get importPick;

  /// No description provided for @importLast.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last import: {date}, 1 period} other{Last import: {date}, {count} periods}}'**
  String importLast(int count, String date);

  /// No description provided for @importUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo last import'**
  String get importUndo;

  /// No description provided for @importUndoTitle.
  ///
  /// In en, this message translates to:
  /// **'Undo the last import?'**
  String get importUndoTitle;

  /// No description provided for @importUndoBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the periods and the flow it added. Anything you have changed or logged yourself since stays.'**
  String get importUndoBody;

  /// No description provided for @importUndoConfirm.
  ///
  /// In en, this message translates to:
  /// **'Undo import'**
  String get importUndoConfirm;

  /// No description provided for @importUndoDone.
  ///
  /// In en, this message translates to:
  /// **'The last import was undone.'**
  String get importUndoDone;

  /// No description provided for @importErrorEmpty.
  ///
  /// In en, this message translates to:
  /// **'This file is empty.'**
  String get importErrorEmpty;

  /// No description provided for @importErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large. Tithi reads CSV files up to 5 MB and 50,000 rows.'**
  String get importErrorTooLarge;

  /// No description provided for @importErrorMalformed.
  ///
  /// In en, this message translates to:
  /// **'This file couldn\'t be read as a CSV file.'**
  String get importErrorMalformed;

  /// No description provided for @importErrorOpen.
  ///
  /// In en, this message translates to:
  /// **'The file couldn\'t be opened.'**
  String get importErrorOpen;

  /// No description provided for @importErrorSave.
  ///
  /// In en, this message translates to:
  /// **'The import couldn\'t be saved. Nothing was changed.'**
  String get importErrorSave;

  /// No description provided for @importFile.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{name}: 1 row} other{{name}: {count} rows}}'**
  String importFile(int count, String name);

  /// No description provided for @importTithiPreset.
  ///
  /// In en, this message translates to:
  /// **'This is Tithi\'s own export: the columns are set for you.'**
  String get importTithiPreset;

  /// No description provided for @importLayout.
  ///
  /// In en, this message translates to:
  /// **'Each row in this file is'**
  String get importLayout;

  /// No description provided for @importLayoutPeriods.
  ///
  /// In en, this message translates to:
  /// **'A period'**
  String get importLayoutPeriods;

  /// No description provided for @importLayoutDays.
  ///
  /// In en, this message translates to:
  /// **'A day'**
  String get importLayoutDays;

  /// No description provided for @importColStart.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get importColStart;

  /// No description provided for @importColEnd.
  ///
  /// In en, this message translates to:
  /// **'End date (optional)'**
  String get importColEnd;

  /// No description provided for @importColDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get importColDate;

  /// No description provided for @importColFlow.
  ///
  /// In en, this message translates to:
  /// **'Flow (optional)'**
  String get importColFlow;

  /// No description provided for @importColPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period yes/no (optional)'**
  String get importColPeriod;

  /// No description provided for @importColNone.
  ///
  /// In en, this message translates to:
  /// **'Not in this file'**
  String get importColNone;

  /// No description provided for @importNeedFlow.
  ///
  /// In en, this message translates to:
  /// **'Pick a flow or a period column, so Tithi can tell which days were period days.'**
  String get importNeedFlow;

  /// No description provided for @importDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get importDateFormat;

  /// No description provided for @importDateAsk.
  ///
  /// In en, this message translates to:
  /// **'These dates can be read two ways. Which is right?'**
  String get importDateAsk;

  /// No description provided for @importDayFirst.
  ///
  /// In en, this message translates to:
  /// **'Day first (31/12/2025)'**
  String get importDayFirst;

  /// No description provided for @importMonthFirst.
  ///
  /// In en, this message translates to:
  /// **'Month first (12/31/2025)'**
  String get importMonthFirst;

  /// No description provided for @importDateNone.
  ///
  /// In en, this message translates to:
  /// **'No dates were recognised in this column. Check the column, or use dates like 2025-12-31.'**
  String get importDateNone;

  /// No description provided for @importDateRead.
  ///
  /// In en, this message translates to:
  /// **'{raw} → {date}'**
  String importDateRead(String raw, String date);

  /// No description provided for @importNotADate.
  ///
  /// In en, this message translates to:
  /// **'not a date'**
  String get importNotADate;

  /// No description provided for @importPreviewButton.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get importPreviewButton;

  /// No description provided for @importWillAdd.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No new periods} =1{1 new period} other{{count} new periods}}'**
  String importWillAdd(int count);

  /// No description provided for @importWillFlow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Flow for 1 day} other{Flow for {count} days}}'**
  String importWillFlow(int count);

  /// No description provided for @importRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String importRange(String start, String end);

  /// No description provided for @importNoEnd.
  ///
  /// In en, this message translates to:
  /// **'{start} (no end date)'**
  String importNoEnd(String start);

  /// No description provided for @importMorePeriods.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{and 1 more} other{and {count} more}}'**
  String importMorePeriods(int count);

  /// No description provided for @importFlowKept.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day already had something logged: your entry is kept.} other{{count} days already had something logged: your entries are kept.}}'**
  String importFlowKept(int count);

  /// No description provided for @importUnknownFlow.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 flow value wasn\'t recognised and was left out.} other{{count} flow values weren\'t recognised and were left out.}}'**
  String importUnknownFlow(int count);

  /// No description provided for @importEstimated.
  ///
  /// In en, this message translates to:
  /// **'The newest period has no end date, so it is saved with your typical length ({days} days). You can change it in the calendar.'**
  String importEstimated(int days);

  /// No description provided for @importSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row skipped} other{{count} rows skipped}}'**
  String importSkipped(int count);

  /// No description provided for @importSkipLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line}: {reason}'**
  String importSkipLine(int line, String reason);

  /// No description provided for @importReasonNoDate.
  ///
  /// In en, this message translates to:
  /// **'no date'**
  String get importReasonNoDate;

  /// No description provided for @importReasonBadDate.
  ///
  /// In en, this message translates to:
  /// **'date not recognised'**
  String get importReasonBadDate;

  /// No description provided for @importReasonEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'ends before it starts'**
  String get importReasonEndBeforeStart;

  /// No description provided for @importReasonFuture.
  ///
  /// In en, this message translates to:
  /// **'in the future'**
  String get importReasonFuture;

  /// No description provided for @importReasonDuplicateInFile.
  ///
  /// In en, this message translates to:
  /// **'repeats an earlier row'**
  String get importReasonDuplicateInFile;

  /// No description provided for @importReasonOverlapsInFile.
  ///
  /// In en, this message translates to:
  /// **'overlaps an earlier row'**
  String get importReasonOverlapsInFile;

  /// No description provided for @importReasonAlreadyInTithi.
  ///
  /// In en, this message translates to:
  /// **'already in Tithi'**
  String get importReasonAlreadyInTithi;

  /// No description provided for @importReasonOverlapsTithi.
  ///
  /// In en, this message translates to:
  /// **'overlaps a period already in Tithi, which is kept as it is'**
  String get importReasonOverlapsTithi;

  /// No description provided for @importNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing new to import.'**
  String get importNothing;

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importConfirm;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing was imported.} =1{Imported 1 period. Your predictions are updated.} other{Imported {count} periods. Your predictions are updated.}}'**
  String importDone(int count);

  /// No description provided for @importDoneButton.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get importDoneButton;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup'**
  String get settingsBackup;

  /// No description provided for @settingsBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Save all your data to a file only your password opens, or restore one'**
  String get settingsBackupHint;

  /// No description provided for @settingsPartner.
  ///
  /// In en, this message translates to:
  /// **'Share with a partner'**
  String get settingsPartner;

  /// No description provided for @settingsPartnerHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a few details to show as a QR code or a message'**
  String get settingsPartnerHint;

  /// No description provided for @exportRange.
  ///
  /// In en, this message translates to:
  /// **'Time covered'**
  String get exportRange;

  /// No description provided for @rangeMonths3.
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get rangeMonths3;

  /// No description provided for @rangeMonths6.
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get rangeMonths6;

  /// No description provided for @rangeYear.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get rangeYear;

  /// No description provided for @rangeAll.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get rangeAll;

  /// No description provided for @exportSave.
  ///
  /// In en, this message translates to:
  /// **'Save to phone'**
  String get exportSave;

  /// No description provided for @exportShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get exportShare;

  /// No description provided for @exportSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get exportSaved;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save or share the file. Nothing was changed.'**
  String get exportFailed;

  /// No description provided for @exportNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing is logged in this time yet.'**
  String get exportNothing;

  /// No description provided for @exportWorking.
  ///
  /// In en, this message translates to:
  /// **'Making your file…'**
  String get exportWorking;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor report'**
  String get reportTitle;

  /// No description provided for @reportIntro.
  ///
  /// In en, this message translates to:
  /// **'A clear PDF summary of your cycles, bleeding, symptoms, pain and medications. It is made on your phone; nothing is uploaded.'**
  String get reportIntro;

  /// No description provided for @reportName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get reportName;

  /// No description provided for @reportNameHint.
  ///
  /// In en, this message translates to:
  /// **'Not saved anywhere'**
  String get reportNameHint;

  /// No description provided for @reportIncludeNotes.
  ///
  /// In en, this message translates to:
  /// **'Include your notes'**
  String get reportIncludeNotes;

  /// No description provided for @reportIncludeNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Notes can be personal. Leave this off unless you want your doctor to read them.'**
  String get reportIncludeNotesHint;

  /// No description provided for @reportLanguage.
  ///
  /// In en, this message translates to:
  /// **'The report is in English, the language most clinics use.'**
  String get reportLanguage;

  /// No description provided for @csvTitle.
  ///
  /// In en, this message translates to:
  /// **'Export to a spreadsheet'**
  String get csvTitle;

  /// No description provided for @csvIntro.
  ///
  /// In en, this message translates to:
  /// **'One row for each day with anything logged: flow, mood, symptoms, pain, products, medications and notes. It opens in any spreadsheet app.'**
  String get csvIntro;

  /// No description provided for @csvWarning.
  ///
  /// In en, this message translates to:
  /// **'The file is not encrypted: anyone who gets it can read it.'**
  String get csvWarning;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup'**
  String get backupTitle;

  /// No description provided for @backupIntro.
  ///
  /// In en, this message translates to:
  /// **'Save everything you\'ve logged to one file, locked with a password. Keep it somewhere safe, like your computer. You can restore it on this phone or a new one.'**
  String get backupIntro;

  /// No description provided for @backupCreate.
  ///
  /// In en, this message translates to:
  /// **'Make a backup'**
  String get backupCreate;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPassword;

  /// No description provided for @backupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get backupConfirm;

  /// No description provided for @backupPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {min} characters'**
  String backupPasswordShort(int min);

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match'**
  String get backupPasswordMismatch;

  /// No description provided for @backupWarning.
  ///
  /// In en, this message translates to:
  /// **'If you forget this password, nobody can open the backup, not even us. Write it down somewhere safe.'**
  String get backupWarning;

  /// No description provided for @backupSave.
  ///
  /// In en, this message translates to:
  /// **'Save backup'**
  String get backupSave;

  /// No description provided for @backupShare.
  ///
  /// In en, this message translates to:
  /// **'Share backup'**
  String get backupShare;

  /// No description provided for @backupWorking.
  ///
  /// In en, this message translates to:
  /// **'Locking your data…'**
  String get backupWorking;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get backupSaved;

  /// No description provided for @restoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get restoreTitle;

  /// No description provided for @restoreBody.
  ///
  /// In en, this message translates to:
  /// **'Replaces everything on this phone with the data in a backup file.'**
  String get restoreBody;

  /// No description provided for @restoreChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file'**
  String get restoreChoose;

  /// No description provided for @restoreChosen.
  ///
  /// In en, this message translates to:
  /// **'File: {name}'**
  String restoreChosen(String name);

  /// No description provided for @restorePassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get restorePassword;

  /// No description provided for @restoreOpen.
  ///
  /// In en, this message translates to:
  /// **'Open backup'**
  String get restoreOpen;

  /// No description provided for @restoreWorking.
  ///
  /// In en, this message translates to:
  /// **'Unlocking the backup…'**
  String get restoreWorking;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace your data?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This backup was made on {date}. It holds {periods} periods and {days} logged days. Everything on this phone now will be replaced, and this can\'t be undone.'**
  String restoreConfirmBody(String date, int periods, int days);

  /// No description provided for @restoreReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get restoreReplace;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Your data was restored.'**
  String get restoreDone;

  /// No description provided for @backupErrNotABackup.
  ///
  /// In en, this message translates to:
  /// **'This file isn\'t a Tithi backup. Nothing was changed.'**
  String get backupErrNotABackup;

  /// No description provided for @backupErrNewer.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of Tithi. Update the app, then try again. Nothing was changed.'**
  String get backupErrNewer;

  /// No description provided for @backupErrDamaged.
  ///
  /// In en, this message translates to:
  /// **'This backup file is damaged or incomplete. Nothing was changed.'**
  String get backupErrDamaged;

  /// No description provided for @backupErrPassword.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the backup: the password is wrong, or the file was changed or damaged. Nothing was changed.'**
  String get backupErrPassword;

  /// No description provided for @backupErrRestore.
  ///
  /// In en, this message translates to:
  /// **'The backup opened, but its data couldn\'t be restored. Your data was kept exactly as it was.'**
  String get backupErrRestore;

  /// No description provided for @backupErrRead.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read that file. Nothing was changed.'**
  String get backupErrRead;

  /// No description provided for @partnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Share with a partner'**
  String get partnerTitle;

  /// No description provided for @partnerIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick what to share. Send it as a message or an image, or let your partner scan the QR code with their phone camera. Nothing is picked until you pick it. Nothing is uploaded, and they only see what you pick, as it is today.'**
  String get partnerIntro;

  /// No description provided for @partnerFields.
  ///
  /// In en, this message translates to:
  /// **'What to share'**
  String get partnerFields;

  /// No description provided for @partnerFieldNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'When your next period is expected'**
  String get partnerFieldNextPeriod;

  /// No description provided for @partnerFieldPeriodNow.
  ///
  /// In en, this message translates to:
  /// **'Whether your period is on now'**
  String get partnerFieldPeriodNow;

  /// No description provided for @partnerFieldPhase.
  ///
  /// In en, this message translates to:
  /// **'Your cycle phase today'**
  String get partnerFieldPhase;

  /// No description provided for @partnerFieldFertile.
  ///
  /// In en, this message translates to:
  /// **'Your estimated fertile window'**
  String get partnerFieldFertile;

  /// No description provided for @partnerFieldMood.
  ///
  /// In en, this message translates to:
  /// **'Your mood and energy today'**
  String get partnerFieldMood;

  /// No description provided for @partnerFieldSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms you logged today'**
  String get partnerFieldSymptoms;

  /// No description provided for @partnerPreview.
  ///
  /// In en, this message translates to:
  /// **'What they\'ll see'**
  String get partnerPreview;

  /// No description provided for @partnerNothing.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one thing to share.'**
  String get partnerNothing;

  /// No description provided for @partnerSend.
  ///
  /// In en, this message translates to:
  /// **'Send as a message'**
  String get partnerSend;

  /// No description provided for @partnerQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan with a phone camera'**
  String get partnerQrHint;

  /// No description provided for @partnerHeader.
  ///
  /// In en, this message translates to:
  /// **'From Tithi, {date}:'**
  String partnerHeader(String date);

  /// No description provided for @partnerNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next period expected {start} to {end}.'**
  String partnerNextPeriod(String start, String end);

  /// No description provided for @partnerNextPeriodUnknown.
  ///
  /// In en, this message translates to:
  /// **'Next period: not predicted yet.'**
  String get partnerNextPeriodUnknown;

  /// No description provided for @partnerPeriodOn.
  ///
  /// In en, this message translates to:
  /// **'Period: on now (day {day}).'**
  String partnerPeriodOn(int day);

  /// No description provided for @partnerPeriodOff.
  ///
  /// In en, this message translates to:
  /// **'Period: not on now.'**
  String get partnerPeriodOff;

  /// No description provided for @partnerPhase.
  ///
  /// In en, this message translates to:
  /// **'Cycle phase: {phase}.'**
  String partnerPhase(String phase);

  /// No description provided for @partnerPhaseUnknown.
  ///
  /// In en, this message translates to:
  /// **'Cycle phase: not known yet.'**
  String get partnerPhaseUnknown;

  /// No description provided for @partnerFertile.
  ///
  /// In en, this message translates to:
  /// **'Fertile window (estimate): {start} to {end}. This is not a method of contraception.'**
  String partnerFertile(String start, String end);

  /// No description provided for @partnerFertileUnknown.
  ///
  /// In en, this message translates to:
  /// **'Fertile window: not estimated right now.'**
  String get partnerFertileUnknown;

  /// No description provided for @partnerMood.
  ///
  /// In en, this message translates to:
  /// **'Today: mood {mood}, energy {energy}.'**
  String partnerMood(String mood, String energy);

  /// No description provided for @partnerNotLogged.
  ///
  /// In en, this message translates to:
  /// **'not logged'**
  String get partnerNotLogged;

  /// No description provided for @partnerSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms today: {list}.'**
  String partnerSymptoms(String list);

  /// No description provided for @partnerNoSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms today: none logged.'**
  String get partnerNoSymptoms;

  /// No description provided for @partnerOptions.
  ///
  /// In en, this message translates to:
  /// **'How it reads'**
  String get partnerOptions;

  /// No description provided for @partnerNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral wording'**
  String get partnerNeutral;

  /// No description provided for @partnerNeutralHint.
  ///
  /// In en, this message translates to:
  /// **'Leaves out words like \"period\", for a message other people might see.'**
  String get partnerNeutralHint;

  /// No description provided for @partnerFertileNeutral.
  ///
  /// In en, this message translates to:
  /// **'Not available with neutral wording'**
  String get partnerFertileNeutral;

  /// No description provided for @partnerIncludeName.
  ///
  /// In en, this message translates to:
  /// **'Include my name'**
  String get partnerIncludeName;

  /// No description provided for @partnerIncludeNameHint.
  ///
  /// In en, this message translates to:
  /// **'Adds \"{name}\" to the message.'**
  String partnerIncludeNameHint(String name);

  /// No description provided for @partnerNoName.
  ///
  /// In en, this message translates to:
  /// **'Add your name in Settings to use this.'**
  String get partnerNoName;

  /// No description provided for @partnerSupportSwitch.
  ///
  /// In en, this message translates to:
  /// **'Add a \"how to support\" line'**
  String get partnerSupportSwitch;

  /// No description provided for @partnerSupportSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'A short, general tip for your partner.'**
  String get partnerSupportSwitchHint;

  /// No description provided for @partnerShareImage.
  ///
  /// In en, this message translates to:
  /// **'Share as an image'**
  String get partnerShareImage;

  /// No description provided for @partnerCardLabel.
  ///
  /// In en, this message translates to:
  /// **'Summary card'**
  String get partnerCardLabel;

  /// No description provided for @partnerHeaderNamed.
  ///
  /// In en, this message translates to:
  /// **'From {name}, via Tithi, {date}:'**
  String partnerHeaderNamed(String name, String date);

  /// No description provided for @partnerHeaderNeutral.
  ///
  /// In en, this message translates to:
  /// **'A quick update, {date}:'**
  String partnerHeaderNeutral(String date);

  /// No description provided for @partnerHeaderNeutralNamed.
  ///
  /// In en, this message translates to:
  /// **'A quick update from {name}, {date}:'**
  String partnerHeaderNeutralNamed(String name, String date);

  /// No description provided for @partnerNeutralNext.
  ///
  /// In en, this message translates to:
  /// **'Next rest days likely {start} to {end}.'**
  String partnerNeutralNext(String start, String end);

  /// No description provided for @partnerNeutralNextUnknown.
  ///
  /// In en, this message translates to:
  /// **'Next rest days: not known yet.'**
  String get partnerNeutralNextUnknown;

  /// No description provided for @partnerNeutralOn.
  ///
  /// In en, this message translates to:
  /// **'Today: a rest day (day {day}).'**
  String partnerNeutralOn(int day);

  /// No description provided for @partnerNeutralOff.
  ///
  /// In en, this message translates to:
  /// **'Today: not a rest day.'**
  String get partnerNeutralOff;

  /// No description provided for @partnerNeutralPhase.
  ///
  /// In en, this message translates to:
  /// **'This week: {label}.'**
  String partnerNeutralPhase(String label);

  /// No description provided for @partnerNeutralPhaseUnknown.
  ///
  /// In en, this message translates to:
  /// **'This week: not known yet.'**
  String get partnerNeutralPhaseUnknown;

  /// No description provided for @partnerNeutralRest.
  ///
  /// In en, this message translates to:
  /// **'rest days'**
  String get partnerNeutralRest;

  /// No description provided for @partnerNeutralBuilding.
  ///
  /// In en, this message translates to:
  /// **'energy building'**
  String get partnerNeutralBuilding;

  /// No description provided for @partnerNeutralHigh.
  ///
  /// In en, this message translates to:
  /// **'high-energy days'**
  String get partnerNeutralHigh;

  /// No description provided for @partnerNeutralWinding.
  ///
  /// In en, this message translates to:
  /// **'winding down'**
  String get partnerNeutralWinding;

  /// No description provided for @partnerNeutralUnwell.
  ///
  /// In en, this message translates to:
  /// **'Today: not feeling 100%.'**
  String get partnerNeutralUnwell;

  /// No description provided for @partnerNeutralFine.
  ///
  /// In en, this message translates to:
  /// **'Today: nothing to flag.'**
  String get partnerNeutralFine;

  /// No description provided for @partnerSupport.
  ///
  /// In en, this message translates to:
  /// **'How to support: ask what would help today, and listen. Small things count, like a warm drink, a quiet evening or taking a chore off the list.'**
  String get partnerSupport;

  /// No description provided for @pdfTitle.
  ///
  /// In en, this message translates to:
  /// **'Cycle health summary'**
  String get pdfTitle;

  /// No description provided for @pdfName.
  ///
  /// In en, this message translates to:
  /// **'Name: {name}'**
  String pdfName(String name);

  /// No description provided for @pdfCovers.
  ///
  /// In en, this message translates to:
  /// **'Covers {from} to {to}'**
  String pdfCovers(String from, String to);

  /// No description provided for @pdfPrepared.
  ///
  /// In en, this message translates to:
  /// **'Prepared on {date}'**
  String pdfPrepared(String date);

  /// No description provided for @pdfSource.
  ///
  /// In en, this message translates to:
  /// **'Made by the patient from their own logs in the Tithi app. Tithi does not diagnose any condition.'**
  String get pdfSource;

  /// No description provided for @pdfGlance.
  ///
  /// In en, this message translates to:
  /// **'At a glance'**
  String get pdfGlance;

  /// No description provided for @pdfPeriodsStarted.
  ///
  /// In en, this message translates to:
  /// **'Periods started in this time'**
  String get pdfPeriodsStarted;

  /// No description provided for @pdfLoggedDays.
  ///
  /// In en, this message translates to:
  /// **'Days with logs'**
  String get pdfLoggedDays;

  /// No description provided for @pdfTypicalCycle.
  ///
  /// In en, this message translates to:
  /// **'Typical cycle length (median)'**
  String get pdfTypicalCycle;

  /// No description provided for @pdfCycleValue.
  ///
  /// In en, this message translates to:
  /// **'{median} days, range {low} to {high}, from {count} cycles'**
  String pdfCycleValue(String median, int low, int high, int count);

  /// No description provided for @pdfCycleOne.
  ///
  /// In en, this message translates to:
  /// **'{days} days, from 1 cycle'**
  String pdfCycleOne(int days);

  /// No description provided for @pdfVariation.
  ///
  /// In en, this message translates to:
  /// **'Cycle-to-cycle variation'**
  String get pdfVariation;

  /// No description provided for @pdfRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular: recent cycles differ by {days} days'**
  String pdfRegular(int days);

  /// No description provided for @pdfIrregular.
  ///
  /// In en, this message translates to:
  /// **'Irregular: recent cycles differ by {days} days'**
  String pdfIrregular(int days);

  /// No description provided for @pdfStdDev.
  ///
  /// In en, this message translates to:
  /// **'standard deviation {sd} days'**
  String pdfStdDev(String sd);

  /// No description provided for @pdfTypicalPeriod.
  ///
  /// In en, this message translates to:
  /// **'Typical period length (median)'**
  String get pdfTypicalPeriod;

  /// No description provided for @pdfDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days'**
  String pdfDays(String days);

  /// No description provided for @pdfNextPeriod.
  ///
  /// In en, this message translates to:
  /// **'Next period expected'**
  String get pdfNextPeriod;

  /// No description provided for @pdfDateRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String pdfDateRange(String start, String end);

  /// No description provided for @pdfMode.
  ///
  /// In en, this message translates to:
  /// **'Tracking mode'**
  String get pdfMode;

  /// No description provided for @pdfConditions.
  ///
  /// In en, this message translates to:
  /// **'Conditions noted by the patient'**
  String get pdfConditions;

  /// No description provided for @pdfNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get pdfNone;

  /// No description provided for @pdfNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough data'**
  String get pdfNotEnough;

  /// No description provided for @pdfCycles.
  ///
  /// In en, this message translates to:
  /// **'Cycle history'**
  String get pdfCycles;

  /// No description provided for @pdfColStart.
  ///
  /// In en, this message translates to:
  /// **'Period started'**
  String get pdfColStart;

  /// No description provided for @pdfColPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period days'**
  String get pdfColPeriod;

  /// No description provided for @pdfColCycle.
  ///
  /// In en, this message translates to:
  /// **'Cycle length'**
  String get pdfColCycle;

  /// No description provided for @pdfColNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get pdfColNotes;

  /// No description provided for @pdfCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current cycle'**
  String get pdfCurrent;

  /// No description provided for @pdfShort.
  ///
  /// In en, this message translates to:
  /// **'Short cycle (under 21 days)'**
  String get pdfShort;

  /// No description provided for @pdfLong.
  ///
  /// In en, this message translates to:
  /// **'Long cycle (over 35 days)'**
  String get pdfLong;

  /// No description provided for @pdfExUser.
  ///
  /// In en, this message translates to:
  /// **'Left out of averages by the patient'**
  String get pdfExUser;

  /// No description provided for @pdfExPause.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy or postpartum'**
  String get pdfExPause;

  /// No description provided for @pdfExMissed.
  ///
  /// In en, this message translates to:
  /// **'Probably a missed log'**
  String get pdfExMissed;

  /// No description provided for @pdfExShort.
  ///
  /// In en, this message translates to:
  /// **'Under 10 days: probably not a period'**
  String get pdfExShort;

  /// No description provided for @pdfNoCycles.
  ///
  /// In en, this message translates to:
  /// **'No periods started in this time.'**
  String get pdfNoCycles;

  /// No description provided for @pdfBleeding.
  ///
  /// In en, this message translates to:
  /// **'Bleeding'**
  String get pdfBleeding;

  /// No description provided for @pdfHeavyDays.
  ///
  /// In en, this message translates to:
  /// **'Heavy or very heavy days per period (average)'**
  String get pdfHeavyDays;

  /// No description provided for @pdfMostProducts.
  ///
  /// In en, this message translates to:
  /// **'Most period products used in one day'**
  String get pdfMostProducts;

  /// No description provided for @pdfSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get pdfSymptoms;

  /// No description provided for @pdfColSymptom.
  ///
  /// In en, this message translates to:
  /// **'Symptom'**
  String get pdfColSymptom;

  /// No description provided for @pdfColDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get pdfColDays;

  /// No description provided for @pdfColSeverity.
  ///
  /// In en, this message translates to:
  /// **'Usual severity (1 mild to 3 severe)'**
  String get pdfColSeverity;

  /// No description provided for @pdfColBefore.
  ///
  /// In en, this message translates to:
  /// **'In the 7 days before a period'**
  String get pdfColBefore;

  /// No description provided for @pdfNoSymptoms.
  ///
  /// In en, this message translates to:
  /// **'No symptoms logged in this time.'**
  String get pdfNoSymptoms;

  /// No description provided for @pdfPain.
  ///
  /// In en, this message translates to:
  /// **'Pain'**
  String get pdfPain;

  /// No description provided for @pdfColArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get pdfColArea;

  /// No description provided for @pdfColHighest.
  ///
  /// In en, this message translates to:
  /// **'Highest (1 to 10)'**
  String get pdfColHighest;

  /// No description provided for @pdfColAverage.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get pdfColAverage;

  /// No description provided for @pdfNoPain.
  ///
  /// In en, this message translates to:
  /// **'No pain logged in this time.'**
  String get pdfNoPain;

  /// No description provided for @pdfPms.
  ///
  /// In en, this message translates to:
  /// **'Premenstrual symptoms (PMS and PMDD screen)'**
  String get pdfPms;

  /// No description provided for @pdfPmsNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough logged cycles to check.'**
  String get pdfPmsNotEnough;

  /// No description provided for @pdfPmsNone.
  ///
  /// In en, this message translates to:
  /// **'Symptoms were not clearly worse before periods (worse in {symptomatic} of {analyzed} cycles).'**
  String pdfPmsNone(int symptomatic, int analyzed);

  /// No description provided for @pdfPmsFound.
  ///
  /// In en, this message translates to:
  /// **'Symptoms were clearly worse in the week before periods and eased after, in {symptomatic} of {analyzed} cycles.'**
  String pdfPmsFound(int symptomatic, int analyzed);

  /// No description provided for @pdfPmdd.
  ///
  /// In en, this message translates to:
  /// **'A pattern similar to PMDD: several symptoms, including strong mood symptoms, in the week before periods in {symptomatic} of {analyzed} cycles. Only a clinician can diagnose PMDD.'**
  String pdfPmdd(int symptomatic, int analyzed);

  /// No description provided for @pdfPmsTop.
  ///
  /// In en, this message translates to:
  /// **'Most common before periods: {list}'**
  String pdfPmsTop(String list);

  /// No description provided for @pdfUnusual.
  ///
  /// In en, this message translates to:
  /// **'Unusual changes compared with the patient\'s own history'**
  String get pdfUnusual;

  /// No description provided for @pdfUnusualNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing unusual in the latest cycle and period.'**
  String get pdfUnusualNone;

  /// No description provided for @pdfUnusualNeedsMore.
  ///
  /// In en, this message translates to:
  /// **'Needs {need} finished cycles to compare; has {have}.'**
  String pdfUnusualNeedsMore(int need, int have);

  /// No description provided for @pdfMedications.
  ///
  /// In en, this message translates to:
  /// **'Medications and supplements'**
  String get pdfMedications;

  /// No description provided for @pdfColName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get pdfColName;

  /// No description provided for @pdfColType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get pdfColType;

  /// No description provided for @pdfColTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get pdfColTaken;

  /// No description provided for @pdfColSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get pdfColSkipped;

  /// No description provided for @pdfColLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get pdfColLate;

  /// No description provided for @pdfNoMedications.
  ///
  /// In en, this message translates to:
  /// **'None recorded.'**
  String get pdfNoMedications;

  /// No description provided for @pdfWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get pdfWeight;

  /// No description provided for @pdfWeightNone.
  ///
  /// In en, this message translates to:
  /// **'No weights logged in this time.'**
  String get pdfWeightNone;

  /// No description provided for @pdfWeightSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 weight logged: {low}} other{{count} weights logged, from {low} to {high}}}'**
  String pdfWeightSummary(int count, String low, String high);

  /// No description provided for @pdfWeightChange.
  ///
  /// In en, this message translates to:
  /// **'Change from the first to the last weight in this time: {amount}'**
  String pdfWeightChange(String amount);

  /// No description provided for @pdfColWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get pdfColWeight;

  /// No description provided for @pdfNotes.
  ///
  /// In en, this message translates to:
  /// **'Patient\'s notes'**
  String get pdfNotes;

  /// No description provided for @pdfColDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get pdfColDate;

  /// No description provided for @pdfColNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get pdfColNote;

  /// No description provided for @pdfFooter.
  ///
  /// In en, this message translates to:
  /// **'Tithi cycle health summary · page {page} of {pages}'**
  String pdfFooter(int page, int pages);

  /// No description provided for @pdfDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This summary comes from self-logged data and simple calculations made on the patient\'s phone. It is not a diagnosis.'**
  String get pdfDisclaimer;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy and security'**
  String get settingsSecurity;

  /// No description provided for @settingsSecurityHint.
  ///
  /// In en, this message translates to:
  /// **'App lock, recent apps, discreet icon, delete all data'**
  String get settingsSecurityHint;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone\'s language'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageNepali.
  ///
  /// In en, this message translates to:
  /// **'नेपाली'**
  String get languageNepali;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get lockTitle;

  /// No description provided for @lockHint.
  ///
  /// In en, this message translates to:
  /// **'The lock keeps other people who use your phone out of Tithi. Your data is encrypted either way.'**
  String get lockHint;

  /// No description provided for @lockOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get lockOff;

  /// No description provided for @lockPin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get lockPin;

  /// No description provided for @lockBiometric.
  ///
  /// In en, this message translates to:
  /// **'PIN and fingerprint'**
  String get lockBiometric;

  /// No description provided for @lockBiometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face unlock isn\'t set up on this phone.'**
  String get lockBiometricUnavailable;

  /// No description provided for @lockChangePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get lockChangePin;

  /// No description provided for @lockAutoLock.
  ///
  /// In en, this message translates to:
  /// **'Lock again after'**
  String get lockAutoLock;

  /// No description provided for @lockAutoNow.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockAutoNow;

  /// No description provided for @lockAutoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 minute} other{{minutes} minutes}}'**
  String lockAutoMinutes(int minutes);

  /// No description provided for @lockOnDone.
  ///
  /// In en, this message translates to:
  /// **'App lock is on.'**
  String get lockOnDone;

  /// No description provided for @lockOffDone.
  ///
  /// In en, this message translates to:
  /// **'App lock is off.'**
  String get lockOffDone;

  /// No description provided for @lockPinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed.'**
  String get lockPinChanged;

  /// No description provided for @recentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide in recent apps'**
  String get recentsTitle;

  /// No description provided for @recentsHint.
  ///
  /// In en, this message translates to:
  /// **'Shows a blank preview in the app switcher.'**
  String get recentsHint;

  /// No description provided for @recentsForced.
  ///
  /// In en, this message translates to:
  /// **'Always on while the app lock is on.'**
  String get recentsForced;

  /// No description provided for @discreetIconTitle.
  ///
  /// In en, this message translates to:
  /// **'Discreet icon'**
  String get discreetIconTitle;

  /// No description provided for @discreetIconHint.
  ///
  /// In en, this message translates to:
  /// **'Shows a plain calendar icon named \"Planner\" on your home screen. Your launcher may take a moment to update.'**
  String get discreetIconHint;

  /// No description provided for @pinEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your PIN'**
  String get pinEnterTitle;

  /// No description provided for @pinNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a PIN'**
  String get pinNewTitle;

  /// No description provided for @pinNewHint.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max} digits'**
  String pinNewHint(int min, int max);

  /// No description provided for @pinConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again'**
  String get pinConfirmTitle;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs didn\'t match. Try again.'**
  String get pinMismatch;

  /// No description provided for @pinTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least {min} digits'**
  String pinTooShort(int min);

  /// No description provided for @pinWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN'**
  String get pinWrong;

  /// No description provided for @pinWrongLeft.
  ///
  /// In en, this message translates to:
  /// **'{left, plural, =1{Wrong PIN. 1 more try before a short wait.} other{Wrong PIN. {left} more tries before a short wait.}}'**
  String pinWrongLeft(int left);

  /// No description provided for @pinBlocked.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Try again at {time}.'**
  String pinBlocked(String time);

  /// No description provided for @pinUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get pinUnlock;

  /// No description provided for @pinNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get pinNext;

  /// No description provided for @pinBackspace.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get pinBackspace;

  /// No description provided for @pinEntered.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No digits entered} =1{1 digit entered} other{{count} digits entered}}'**
  String pinEntered(int count);

  /// No description provided for @lockScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get lockScreenTitle;

  /// No description provided for @lockUseBiometric.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get lockUseBiometric;

  /// No description provided for @lockBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to continue'**
  String get lockBiometricReason;

  /// No description provided for @lockForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get lockForgot;

  /// No description provided for @lockForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your PIN?'**
  String get lockForgotTitle;

  /// No description provided for @lockForgotBody.
  ///
  /// In en, this message translates to:
  /// **'Your PIN can\'t be recovered, and there is no way around it: that is what keeps your data private. You can delete all data on this phone and start again. If you have a backup file, you can restore it afterwards.'**
  String get lockForgotBody;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyStoredTitle.
  ///
  /// In en, this message translates to:
  /// **'What Tithi keeps, and where'**
  String get privacyStoredTitle;

  /// No description provided for @privacyStored.
  ///
  /// In en, this message translates to:
  /// **'Everything you log stays on this phone, in a database encrypted with AES-256. Its key is protected by the Android Keystore. Your PIN itself is never stored, only a scrambled check of it.'**
  String get privacyStored;

  /// No description provided for @privacyNeverTitle.
  ///
  /// In en, this message translates to:
  /// **'What Tithi never does'**
  String get privacyNeverTitle;

  /// No description provided for @privacyNever.
  ///
  /// In en, this message translates to:
  /// **'No account, no ads, no analytics, no trackers. Tithi doesn\'t have permission to use the internet, so nothing you log can leave the phone unless you save or share a file yourself.'**
  String get privacyNever;

  /// No description provided for @privacyPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get privacyPermissionsTitle;

  /// No description provided for @privacyPermissions.
  ///
  /// In en, this message translates to:
  /// **'Notifications, for reminders you turn on. Alarms, for medication reminders at exact times, if you allow it. Fingerprint, only if you turn on fingerprint unlock. Nothing else: no location, contacts, camera or storage.'**
  String get privacyPermissions;

  /// No description provided for @privacyFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Files you make'**
  String get privacyFilesTitle;

  /// No description provided for @privacyFiles.
  ///
  /// In en, this message translates to:
  /// **'Reports, spreadsheets and backups are saved only where you choose, and Tithi keeps no copy. Backups are locked with your password; reports and spreadsheets are not encrypted. A CSV file you import is read on this phone and not kept: only the periods and flow you import are saved.'**
  String get privacyFiles;

  /// No description provided for @deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteTitle;

  /// No description provided for @deleteHint.
  ///
  /// In en, this message translates to:
  /// **'Removes everything Tithi has stored on this phone'**
  String get deleteHint;

  /// No description provided for @deleteBody.
  ///
  /// In en, this message translates to:
  /// **'This deletes all your logs, settings, reminders, your PIN and the encryption keys from this phone, and clears Tithi\'s temporary files. It can\'t be undone. Backup files you saved elsewhere are not touched, and you can restore one later.'**
  String get deleteBody;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'I understand this can\'t be undone'**
  String get deleteConfirm;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get deleteButton;

  /// No description provided for @deleteBackupFirst.
  ///
  /// In en, this message translates to:
  /// **'Make a backup first'**
  String get deleteBackupFirst;

  /// No description provided for @deleteWorking.
  ///
  /// In en, this message translates to:
  /// **'Deleting…'**
  String get deleteWorking;

  /// No description provided for @deleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Some data couldn\'t be deleted ({steps}). Try again, or uninstall Tithi to remove everything.'**
  String deleteFailed(String steps);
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
      <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
