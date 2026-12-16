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

enum ThemeChoice { dusk, sageNight, highContrast }

enum AppThemeMode { system, light, dark }

enum LockType { none, pin, biometric }

enum TemperatureUnit { celsius, fahrenheit }

/// App-wide settings. There is exactly one settings record.
@immutable
class AppSettings {
  const AppSettings({
    this.onboardingDone = false,
    this.averageCycleLength = defaultCycleLength,
    this.averagePeriodLength = defaultPeriodLength,
    this.lifeStage = LifeStage.track,
    this.conditionModes = const {},
    this.theme = ThemeChoice.dusk,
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
  });

  static const int defaultCycleLength = 28;
  static const int defaultPeriodLength = 5;
  static const int minCycleLength = 15;
  static const int maxCycleLength = 90;
  static const int minPeriodLength = 1;
  static const int maxPeriodLength = 15;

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
      other.discreetIcon == discreetIcon;

  @override
  int get hashCode => Object.hash(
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
  );
}
