import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftDayLogRepository repo;
  final now = DateTime(2026, 12, 15, 9, 30);

  setUp(() {
    db = newTestDatabase();
    repo = DriftDayLogRepository(db, FixedClock(now));
  });
  tearDown(() => closeTestDatabase(db));

  final day = LocalDate(2026, 12, 15);

  final fullLog = DayLog(
    date: day,
    flow: FlowLevel.heavy,
    mood: 2,
    energy: 3,
    stress: 4,
    libido: 1,
    sleepHours: 6.5,
    sleepQuality: 3,
    discharge: DischargeType.creamy,
    bbtCelsius: 36.55,
    ovulationTest: OvulationTestResult.negative,
    notes: 'Tired after work',
  );

  test('save then getDay returns every field', () async {
    await repo.save(fullLog);
    final loaded = await repo.getDay(day);
    expect(loaded, fullLog);
    expect(loaded!.updatedAt, now);
  });

  test('getDay is null when nothing is logged', () async {
    expect(await repo.getDay(day), isNull);
  });

  test('save replaces the existing log for the same date', () async {
    await repo.save(fullLog);
    await repo.save(fullLog.copyWith(flow: FlowLevel.light, mood: null));
    final loaded = await repo.getDay(day);
    expect(loaded!.flow, FlowLevel.light);
    expect(loaded.mood, isNull);
    expect(loaded.energy, 3);
  });

  test('saving an empty log deletes the day', () async {
    await repo.save(fullLog);
    await repo.save(DayLog(date: day));
    expect(await repo.getDay(day), isNull);
  });

  test('rejects out-of-range values', () async {
    for (final bad in [
      DayLog(date: day, mood: 0),
      DayLog(date: day, energy: 6),
      DayLog(date: day, sleepHours: 25),
      DayLog(date: day, bbtCelsius: 30),
      DayLog(date: day, notes: 'x' * 5001),
    ]) {
      expect(() => repo.save(bad), throwsArgumentError, reason: '$bad');
    }
  });

  test('range queries are inclusive and ordered', () async {
    for (var i = 0; i < 5; i++) {
      await repo.save(DayLog(date: day.addDays(i), mood: i + 1));
    }
    final range = await repo.getRange(day.addDays(1), day.addDays(3));
    expect(range.map((l) => l.mood), [2, 3, 4]);
  });

  test('deleteDay removes only that day', () async {
    await repo.save(DayLog(date: day, mood: 3));
    await repo.save(DayLog(date: day.addDays(1), mood: 4));
    await repo.deleteDay(day);
    expect(await repo.getDay(day), isNull);
    expect(await repo.getDay(day.addDays(1)), isNotNull);
  });

  test('watchDay emits updates', () async {
    final values = <FlowLevel?>[];
    final sub = repo.watchDay(day).listen((l) => values.add(l?.flow));
    await pumpEventQueue();
    await repo.save(DayLog(date: day, flow: FlowLevel.medium));
    await pumpEventQueue();
    await repo.deleteDay(day);
    await pumpEventQueue();
    await sub.cancel();
    expect(values, [null, FlowLevel.medium, null]);
  });

  test('watchRange emits the logs in the range', () async {
    await repo.save(DayLog(date: day, mood: 3));
    final first = await repo.watchRange(day, day.addDays(7)).first;
    expect(first, hasLength(1));
  });

  test('isBleeding and isEmpty helpers', () {
    expect(DayLog(date: day).isEmpty, isTrue);
    expect(DayLog(date: day, notes: '  ').isEmpty, isTrue);
    expect(DayLog(date: day, flow: FlowLevel.spotting).isBleeding, isFalse);
    expect(DayLog(date: day, flow: FlowLevel.light).isBleeding, isTrue);
    expect(DayLog(date: day, flow: FlowLevel.none).isBleeding, isFalse);
  });
}
