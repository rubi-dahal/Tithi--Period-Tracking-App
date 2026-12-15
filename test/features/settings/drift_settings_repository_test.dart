import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftSettingsRepository repo;

  setUp(() {
    db = newTestDatabase();
    repo = DriftSettingsRepository(db);
  });
  tearDown(() => closeTestDatabase(db));

  test('a new database has default settings', () async {
    expect(await repo.get(), const AppSettings());
  });

  test('defaults keep privacy-sensitive features off', () async {
    final s = await repo.get();
    expect(s.aiAssistantEnabled, isFalse);
    expect(s.onboardingDone, isFalse);
    expect(s.lockType, LockType.none);
  });

  test('save then get round-trips every field', () async {
    const custom = AppSettings(
      onboardingDone: true,
      averageCycleLength: 34,
      averagePeriodLength: 6,
      lifeStage: LifeStage.tryingToConceive,
      conditionModes: {ConditionMode.pcos, ConditionMode.endometriosis},
      theme: ThemeChoice.highContrast,
      themeMode: AppThemeMode.dark,
      discreetMode: true,
      lockType: LockType.biometric,
      autoLockSeconds: 30,
      temperatureUnit: TemperatureUnit.fahrenheit,
      localeCode: 'ne',
      aiAssistantEnabled: true,
    );
    await repo.save(custom);
    expect(await repo.get(), custom);
  });

  test('clearing the locale goes back to the device language', () async {
    await repo.save(const AppSettings(localeCode: 'ne'));
    final current = await repo.get();
    await repo.save(current.copyWith(localeCode: null));
    expect((await repo.get()).localeCode, isNull);
  });

  test('rejects out-of-range values', () async {
    expect(
      () => repo.save(const AppSettings(averageCycleLength: 10)),
      throwsArgumentError,
    );
    expect(
      () => repo.save(const AppSettings(averagePeriodLength: 20)),
      throwsArgumentError,
    );
    expect(
      () => repo.save(const AppSettings(autoLockSeconds: -1)),
      throwsArgumentError,
    );
  });

  test('watch emits the new settings after save', () async {
    final seen = <int>[];
    final sub = repo.watch().listen((s) => seen.add(s.averageCycleLength));
    await pumpEventQueue();
    await repo.save(const AppSettings(averageCycleLength: 31));
    await pumpEventQueue();
    await sub.cancel();
    expect(seen, [28, 31]);
  });

  test('a missing settings row is recreated with defaults', () async {
    await db.delete(db.settingsEntries).go();
    expect(await repo.get(), const AppSettings());
  });

  test('there can only ever be one settings row', () async {
    await expectLater(
      db.customStatement('INSERT INTO settings (id) VALUES (2)'),
      throwsA(anything),
    );
  });
}
