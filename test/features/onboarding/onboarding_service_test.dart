import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/onboarding/domain/onboarding_service.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftSettingsRepository settings;
  late DriftCycleRepository cycles;
  late OnboardingService service;
  final today = LocalDate(2026, 12, 15);

  setUp(() {
    db = newTestDatabase();
    settings = DriftSettingsRepository(db);
    cycles = DriftCycleRepository(db);
    service = OnboardingService(settings: settings, cycles: cycles);
  });
  tearDown(() => closeTestDatabase(db));

  test('starts not done', () async {
    expect((await settings.get()).onboardingDone, isFalse);
  });

  test('complete saves the answers and the last period', () async {
    await service.complete(
      OnboardingAnswers(
        lastPeriodStart: LocalDate(2026, 12, 1),
        cycleLength: 31,
        periodLength: 6,
        lifeStage: LifeStage.tryingToConceive,
      ),
      today: today,
    );
    final s = await settings.get();
    expect(s.onboardingDone, isTrue);
    expect(s.averageCycleLength, 31);
    expect(s.averagePeriodLength, 6);
    expect(s.lifeStage, LifeStage.tryingToConceive);
    expect(s.stageStartedOn, today);
    final all = await cycles.getAll();
    expect(all, hasLength(1));
    expect(all.single.startDate, LocalDate(2026, 12, 1));
    expect(all.single.periodEndDate, LocalDate(2026, 12, 6));
  });

  test('a period still going on today is left open-ended', () async {
    await service.complete(
      OnboardingAnswers(lastPeriodStart: today.addDays(-1)),
      today: today,
    );
    final c = (await cycles.getAll()).single;
    expect(c.startDate, today.addDays(-1));
    expect(c.periodEndDate, isNull);
  });

  test('"I don\'t remember" saves settings but no period', () async {
    await service.complete(const OnboardingAnswers(), today: today);
    expect((await settings.get()).onboardingDone, isTrue);
    expect(await cycles.getAll(), isEmpty);
  });

  test('a future date is ignored', () async {
    await service.complete(
      OnboardingAnswers(lastPeriodStart: today.addDays(3)),
      today: today,
    );
    expect(await cycles.getAll(), isEmpty);
  });

  test('a period already logged on that date is not duplicated', () async {
    await cycles.add(Cycle(startDate: LocalDate(2026, 12, 1)));
    await service.complete(
      OnboardingAnswers(lastPeriodStart: LocalDate(2026, 12, 1)),
      today: today,
    );
    expect(await cycles.getAll(), hasLength(1));
  });

  test('out-of-range lengths are clamped', () async {
    await service.complete(
      const OnboardingAnswers(cycleLength: 400, periodLength: 0),
      today: today,
    );
    final s = await settings.get();
    expect(s.averageCycleLength, AppSettings.maxCycleLength);
    expect(s.averagePeriodLength, AppSettings.minPeriodLength);
  });

  test('skip only marks onboarding done', () async {
    await service.skip();
    final s = await settings.get();
    expect(s.onboardingDone, isTrue);
    expect(s.averageCycleLength, AppSettings.defaultCycleLength);
    expect(await cycles.getAll(), isEmpty);
  });
}
