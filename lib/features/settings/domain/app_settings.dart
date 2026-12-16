import 'package:characters/characters.dart';
import 'package:meta/meta.dart';
import 'package:tithi/core/model_utils.dart';
import 'package:tithi/core/time/local_date.dart';

/// What the user is using Tithi for right now.
enum LifeStage {
  track,
  tryingToConceive,
  pregnancy,
  postpartum,
  perimenopause,
  menopause,
}

/// Health conditions that change symptoms, tips and irregularity limits.
enum ConditionMode { pcos, endometriosis, fibroids, perimenopause, menopause }

/// The colour palette: one hue in tints and shades, with warm neutrals.
/// Dusty Rose is the default. (Before schema v8 the values were dusk,
/// sageNight and highContrast; they all become dustyRose.)
enum ThemeChoice { dustyRose, plum, lavender }

enum AppThemeMode { system, light, dark }

enum LockType { none, pin, biometric }

enum TemperatureUnit { celsius, fahrenheit }

enum WeightUnit { kg, lb }

/// App-wide settings. There is exactly one settings record.
@immutable
class AppSettings {
  const AppSettings({
    this.onboardingDone = false,
    this.averageCycleLength = defaultCycleLength,
    this.averagePeriodLength = defaultPeriodLength,
    this.lifeStage = LifeStage.track,
    this.conditionModes = const {},
    this.theme = ThemeChoice.dustyRose,
    this.themeMode = AppThemeMode.system,
    this.discreetMode = false,
    this.lockType = LockType.none,
    this.autoLockSeconds = 60,
    this.temperatureUnit = TemperatureUnit.celsius,
    this.localeCode,
    this.aiAssistantEnabled = false,
    this.stageStartedOn,
    this.hideInRecents = true,
    this.discreetIcon = false,
    this.userName,
    this.askTithiSuggestionsSeen = false,
    this.weightEnabled = false,
    this.weightUnit = WeightUnit.kg,
    this.goalWeightKg,
    this.hapticsEnabled = true,
    this.lateSnoozedUntil,
  });

  static const int defaultCycleLength = 28;
  static const int defaultPeriodLength = 5;
  static const int minCycleLength = 15;
  static const int maxCycleLength = 90;
  static const int minPeriodLength = 1;
  static const int maxPeriodLength = 15;

  /// Longest name kept, in characters (user-perceived, so an emoji or a
  /// Devanagari syllable counts once).
  static const int maxNameLength = 40;

  /// Accepted weights, in kg (about 44 to 880 lb).
  static const double minWeightKg = 20;
  static const double maxWeightKg = 400;

  /// The name as stored: trimmed, inner runs of spaces folded, cut to
  /// [maxNameLength] characters; null when nothing is left.
  static String? cleanName(String raw) {
    final folded = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (folded.isEmpty) return null;
    final chars = folded.characters;
    return chars.length <= maxNameLength
        ? folded
        : chars.take(maxNameLength).toString().trimRight();
  }

  final bool onboardingDone;

  /// The user's typical cycle length from onboarding, used until there is
  /// enough history to compute it.
  final int averageCycleLength;
  final int averagePeriodLength;
  final LifeStage lifeStage;
  final Set<ConditionMode> conditionModes;
  final ThemeChoice theme;
  final AppThemeMode themeMode;

  /// Neutral icon, notification and widget text.
  final bool discreetMode;
  final LockType lockType;

  /// Seconds in the background before the app locks again.
  final int autoLockSeconds;
  final TemperatureUnit temperatureUnit;

  /// Language code such as `en` or `ne`; null follows the device.
  final String? localeCode;

  /// Opt-in only. Off by default.
  final bool aiAssistantEnabled;

  /// When the current [lifeStage] was chosen. Pregnancy and postpartum
  /// weeks are counted from it; null for stages that do not need it.
  final LocalDate? stageStartedOn;

  /// Hides the app's content in the recent-apps screen (schema v5). On by
  /// default; the lock also forces it on.
  final bool hideInRecents;

  /// Shows a neutral "Planner" icon and name in the launcher (schema v5).
  final bool discreetIcon;

  /// What the user likes to be called (schema v6); null when skipped.
  /// Saved through [cleanName].
  /// Kept on the device only: never put in notifications, the widget or
  /// anything Ask Tithi reads.
  final String? userName;

  /// The Ask Tithi suggestions were shown once (schema v6). Kept through a
  /// restore, so they never come back by surprise.
  final bool askTithiSuggestionsSeen;

  /// Weight tracking (schema v7). Off until the user turns it on; when off,
  /// every weight screen, field and card is hidden.
  final bool weightEnabled;
  final WeightUnit weightUnit;

  /// Optional goal, in kg; null for none.
  final double? goalWeightKg;

  /// Light haptic feedback on key moments (schema v9). On by default.
  final bool hapticsEnabled;

  /// "Is your period here?" stays quiet before this day, after "Not yet"
  /// or "Remind me tomorrow" (schema v9).
  final LocalDate? lateSnoozedUntil;

  /// Auto-lock choices offered in Settings, in seconds.
  static const List<int> autoLockChoices = [0, 60, 300, 900];

  void validate() {
    checkRange(
      averageCycleLength,
      minCycleLength,
      maxCycleLength,
      'averageCycleLength',
    );
    checkRange(
      averagePeriodLength,
      minPeriodLength,
      maxPeriodLength,
      'averagePeriodLength',
    );
    checkRange(autoLockSeconds, 0, 3600, 'autoLockSeconds');
    final goal = goalWeightKg;
    if (goal != null && (goal < minWeightKg || goal > maxWeightKg)) {
      throw ArgumentError.value(goal, 'goalWeightKg', 'out of range');
    }
  }

  AppSettings copyWith({
    bool? onboardingDone,
    int? averageCycleLength,
    int? averagePeriodLength,
    LifeStage? lifeStage,
    Set<ConditionMode>? conditionModes,
    ThemeChoice? theme,
    AppThemeMode? themeMode,
    bool? discreetMode,
    LockType? lockType,
    int? autoLockSeconds,
    TemperatureUnit? temperatureUnit,
    Object? localeCode = unset,
    bool? aiAssistantEnabled,
    Object? stageStartedOn = unset,
    bool? hideInRecents,
    bool? discreetIcon,
    Object? userName = unset,
    bool? askTithiSuggestionsSeen,
    bool? weightEnabled,
    WeightUnit? weightUnit,
    Object? goalWeightKg = unset,
    bool? hapticsEnabled,
    Object? lateSnoozedUntil = unset,
  }) {
    return AppSettings(
      onboardingDone: onboardingDone ?? this.onboardingDone,
      averageCycleLength: averageCycleLength ?? this.averageCycleLength,
      averagePeriodLength: averagePeriodLength ?? this.averagePeriodLength,
      lifeStage: lifeStage ?? this.lifeStage,
      conditionModes: conditionModes ?? this.conditionModes,
      theme: theme ?? this.theme,
      themeMode: themeMode ?? this.themeMode,
      discreetMode: discreetMode ?? this.discreetMode,
      lockType: lockType ?? this.lockType,
      autoLockSeconds: autoLockSeconds ?? this.autoLockSeconds,
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      localeCode: pick<String?>(localeCode, this.localeCode),
      aiAssistantEnabled: aiAssistantEnabled ?? this.aiAssistantEnabled,
      stageStartedOn: pick<LocalDate?>(stageStartedOn, this.stageStartedOn),
      hideInRecents: hideInRecents ?? this.hideInRecents,
      discreetIcon: discreetIcon ?? this.discreetIcon,
      userName: pick<String?>(userName, this.userName),
      askTithiSuggestionsSeen:
          askTithiSuggestionsSeen ?? this.askTithiSuggestionsSeen,
      weightEnabled: weightEnabled ?? this.weightEnabled,
      weightUnit: weightUnit ?? this.weightUnit,
      // Accept a whole number too (`goalWeightKg: 58`).
      goalWeightKg: pick<double?>(
        goalWeightKg is int ? goalWeightKg.toDouble() : goalWeightKg,
        this.goalWeightKg,
      ),
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      lateSnoozedUntil: pick<LocalDate?>(
        lateSnoozedUntil,
        this.lateSnoozedUntil,
      ),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppSettings &&
      other.onboardingDone == onboardingDone &&
      other.averageCycleLength == averageCycleLength &&
      other.averagePeriodLength == averagePeriodLength &&
      other.lifeStage == lifeStage &&
      other.conditionModes.length == conditionModes.length &&
      other.conditionModes.containsAll(conditionModes) &&
      other.theme == theme &&
      other.themeMode == themeMode &&
      other.discreetMode == discreetMode &&
      other.lockType == lockType &&
      other.autoLockSeconds == autoLockSeconds &&
      other.temperatureUnit == temperatureUnit &&
      other.localeCode == localeCode &&
      other.aiAssistantEnabled == aiAssistantEnabled &&
      other.stageStartedOn == stageStartedOn &&
      other.hideInRecents == hideInRecents &&
      other.discreetIcon == discreetIcon &&
      other.userName == userName &&
      other.askTithiSuggestionsSeen == askTithiSuggestionsSeen &&
      other.weightEnabled == weightEnabled &&
      other.weightUnit == weightUnit &&
      other.goalWeightKg == goalWeightKg &&
      other.hapticsEnabled == hapticsEnabled &&
      other.lateSnoozedUntil == lateSnoozedUntil;

  @override
  int get hashCode => Object.hashAll([
    onboardingDone,
    averageCycleLength,
    averagePeriodLength,
    lifeStage,
    Object.hashAllUnordered(conditionModes),
    theme,
    themeMode,
    discreetMode,
    lockType,
    autoLockSeconds,
    temperatureUnit,
    localeCode,
    aiAssistantEnabled,
    stageStartedOn,
    hideInRecents,
    discreetIcon,
    userName,
    askTithiSuggestionsSeen,
    weightEnabled,
    weightUnit,
    goalWeightKg,
    hapticsEnabled,
    lateSnoozedUntil,
  ]);
}
