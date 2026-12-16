import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/settings/domain/settings_repository.dart';

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$SettingsEntriesTable, SettingsRow> get _row =>
      _db.select(_db.settingsEntries)..where((s) => s.id.equals(1));

  @override
  Stream<AppSettings> watch() => _row.watchSingleOrNull().asyncMap(
    (row) async => row == null ? _seedAndRead() : _toDomain(row),
  );

  @override
  Future<AppSettings> get() async {
    final row = await _row.getSingleOrNull();
    return row == null ? _seedAndRead() : _toDomain(row);
  }

  /// The settings row is created with the database. If it is ever missing
  /// (e.g. a manual edit), it is recreated with defaults.
  Future<AppSettings> _seedAndRead() async {
    await _db.seedDefaults();
    return _toDomain(await _row.getSingle());
  }

  @override
  Future<void> save(AppSettings settings) async {
    settings.validate();
    await _db
        .into(_db.settingsEntries)
        .insertOnConflictUpdate(
          SettingsEntriesCompanion(
            id: const Value(1),
            onboardingDone: Value(settings.onboardingDone),
            averageCycleLength: Value(settings.averageCycleLength),
            averagePeriodLength: Value(settings.averagePeriodLength),
            lifeStage: Value(settings.lifeStage),
            conditionModes: Value(settings.conditionModes),
            theme: Value(settings.theme),
            themeMode: Value(settings.themeMode),
            discreetMode: Value(settings.discreetMode),
            lockType: Value(settings.lockType),
            autoLockSeconds: Value(settings.autoLockSeconds),
            temperatureUnit: Value(settings.temperatureUnit),
            localeCode: Value(settings.localeCode),
            stageStartedOn: Value(settings.stageStartedOn),
            aiAssistantEnabled: Value(settings.aiAssistantEnabled),
            hideInRecents: Value(settings.hideInRecents),
            discreetIcon: Value(settings.discreetIcon),
            userName: Value(
              settings.userName == null
                  ? null
                  : AppSettings.cleanName(settings.userName!),
            ),
            askTithiSuggestionsSeen: Value(settings.askTithiSuggestionsSeen),
            weightEnabled: Value(settings.weightEnabled),
            weightUnit: Value(settings.weightUnit),
            goalWeightKg: Value(settings.goalWeightKg),
            hapticsEnabled: Value(settings.hapticsEnabled),
            lateSnoozedUntil: Value(settings.lateSnoozedUntil),
          ),
        );
  }

  AppSettings _toDomain(SettingsRow row) => AppSettings(
    onboardingDone: row.onboardingDone,
    averageCycleLength: row.averageCycleLength,
    averagePeriodLength: row.averagePeriodLength,
    lifeStage: row.lifeStage,
    conditionModes: row.conditionModes,
    theme: row.theme,
    themeMode: row.themeMode,
    discreetMode: row.discreetMode,
    lockType: row.lockType,
    autoLockSeconds: row.autoLockSeconds,
    temperatureUnit: row.temperatureUnit,
    localeCode: row.localeCode,
    stageStartedOn: row.stageStartedOn,
    aiAssistantEnabled: row.aiAssistantEnabled,
    hideInRecents: row.hideInRecents,
    discreetIcon: row.discreetIcon,
    userName: row.userName,
    askTithiSuggestionsSeen: row.askTithiSuggestionsSeen,
    weightEnabled: row.weightEnabled,
    weightUnit: row.weightUnit,
    goalWeightKg: row.goalWeightKg,
    hapticsEnabled: row.hapticsEnabled,
    lateSnoozedUntil: row.lateSnoozedUntil,
  );
}
