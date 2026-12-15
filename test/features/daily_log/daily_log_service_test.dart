import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/daily_log_service.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftCycleRepository cycles;
  late DriftDayLogRepository logs;
  late DailyLogService service;
  final d = LocalDate(2026, 12, 1);
  LocalDate day(int n) => d.addDays(n);

  setUp(() {
    db = newTestDatabase();
    cycles = DriftCycleRepository(db);
    logs = DriftDayLogRepository(db, FixedClock(DateTime(2026, 12, 15)));
    service = DailyLogService(
      dayLogs: logs,
      cycles: cycles,
      transaction: <T>(action) => db.transaction(action),
    );
  });
  tearDown(() => closeTestDatabase(db));

  Future<void> flow(int n, FlowLevel? f) =>
      service.saveDay(DayLog(date: day(n), flow: f));

  Future<List<(LocalDate, LocalDate?)>> periods() async => [
    for (final c in await cycles.getAll()) (c.startDate, c.periodEndDate),
  ];

  test('logging bleeding day by day builds one period', () async {
    for (var i = 0; i < 5; i++) {
      await flow(i, FlowLevel.medium);
    }
    expect(await periods(), [(day(0), day(4))]);
  });

  test('a skipped day inside the period still makes one period', () async {
    await flow(0, FlowLevel.heavy);
    await flow(1, FlowLevel.medium);
    await flow(3, FlowLevel.light);
    expect(await periods(), [(day(0), day(3))]);
  });

  test('two bleeds a month apart make two periods', () async {
    await flow(0, FlowLevel.medium);
    await flow(1, FlowLevel.medium);
    await flow(29, FlowLevel.medium);
    expect(await periods(), [(day(0), day(1)), (day(29), day(29))]);
  });

  test('clearing the only day removes the period', () async {
    await flow(0, FlowLevel.medium);
    await flow(0, null);
    expect(await periods(), isEmpty);
    expect(await logs.getDay(day(0)), isNull, reason: 'empty log is deleted');
  });

  test(
    'clearing the first day moves the start to the next bleeding day',
    () async {
      for (var i = 0; i < 4; i++) {
        await flow(i, FlowLevel.medium);
      }
      await flow(0, FlowLevel.none);
      expect(await periods(), [(day(1), day(3))]);
      expect((await logs.getDay(day(0)))!.flow, FlowLevel.none);
    },
  );

  test('clearing the last day shortens the period', () async {
    for (var i = 0; i < 4; i++) {
      await flow(i, FlowLevel.medium);
    }
    await flow(3, FlowLevel.spotting);
    expect(await periods(), [(day(0), day(2))]);
  });

  test('changing between bleeding levels does not touch periods', () async {
    await flow(0, FlowLevel.light);
    final before = await cycles.getAll();
    await flow(0, FlowLevel.veryHeavy);
    expect(await cycles.getAll(), before);
  });

  test('saving other fields leaves periods alone', () async {
    await flow(0, FlowLevel.medium);
    await service.saveDay(
      DayLog(date: day(0), flow: FlowLevel.medium, mood: 4, notes: 'ok'),
    );
    expect(await periods(), [(day(0), day(0))]);
    expect((await logs.getDay(day(0)))!.mood, 4);
  });

  test('works with a period entered elsewhere (onboarding)', () async {
    await cycles.add(Cycle(startDate: day(0), periodEndDate: day(4)));
    await flow(5, FlowLevel.light);
    expect(await periods(), [(day(0), day(5))]);
  });

  test('a failed save rolls back the log and the period together', () async {
    final failing = DailyLogService(
      dayLogs: logs,
      cycles: _ThrowingCycles(db),
      transaction: <T>(action) => db.transaction(action),
    );
    await expectLater(
      failing.saveDay(DayLog(date: day(0), flow: FlowLevel.heavy)),
      throwsStateError,
    );
    expect(await logs.getDay(day(0)), isNull);
    expect(await periods(), isEmpty);
  });
}

/// Fails when asked to add, to prove the transaction rolls back.
class _ThrowingCycles extends DriftCycleRepository {
  _ThrowingCycles(super.db);

  @override
  Future<Cycle> add(Cycle cycle) => throw StateError('disk full');
}
