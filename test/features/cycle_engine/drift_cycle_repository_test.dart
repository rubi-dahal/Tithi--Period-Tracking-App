import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_repository.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftCycleRepository repo;

  setUp(() {
    db = newTestDatabase();
    repo = DriftCycleRepository(db);
  });
  tearDown(() => closeTestDatabase(db));

  final jan1 = LocalDate(2026, 1, 1);
  final jan29 = LocalDate(2026, 1, 29);

  test('add assigns an id and getById returns it', () async {
    final saved = await repo.add(
      Cycle(startDate: jan1, periodEndDate: jan1.addDays(4), note: 'hello'),
    );
    expect(saved.id, isNotNull);
    final loaded = await repo.getById(saved.id!);
    expect(loaded, saved);
    expect(loaded!.periodLength, 5);
  });

  test('getAll returns cycles oldest first', () async {
    await repo.add(Cycle(startDate: jan29));
    await repo.add(Cycle(startDate: jan1));
    final all = await repo.getAll();
    expect(all.map((c) => c.startDate), [jan1, jan29]);
    expect((await repo.getLatest())!.startDate, jan29);
  });

  test('getLatest and getById return null when empty / missing', () async {
    expect(await repo.getLatest(), isNull);
    expect(await repo.getById(999), isNull);
  });

  test('rejects two cycles starting on the same day', () async {
    await repo.add(Cycle(startDate: jan1));
    expect(
      () => repo.add(Cycle(startDate: jan1)),
      throwsA(isA<DuplicateCycleException>()),
    );
  });

  test('rejects an end date before the start date', () async {
    expect(
      () => repo.add(Cycle(startDate: jan29, periodEndDate: jan1)),
      throwsArgumentError,
    );
  });

  test('update changes fields, including clearing nullable ones', () async {
    final saved = await repo.add(
      Cycle(startDate: jan1, periodEndDate: jan1.addDays(3), note: 'x'),
    );
    await repo.update(
      saved.copyWith(periodEndDate: null, note: null, excludeFromStats: true),
    );
    final loaded = await repo.getById(saved.id!);
    expect(loaded!.periodEndDate, isNull);
    expect(loaded.note, isNull);
    expect(loaded.excludeFromStats, isTrue);
  });

  test('update rejects moving onto another cycle start', () async {
    await repo.add(Cycle(startDate: jan1));
    final second = await repo.add(Cycle(startDate: jan29));
    expect(
      () => repo.update(second.copyWith(startDate: jan1)),
      throwsA(isA<DuplicateCycleException>()),
    );
  });

  test('update fails for unsaved or missing cycles', () async {
    expect(() => repo.update(Cycle(startDate: jan1)), throwsStateError);
    expect(() => repo.update(Cycle(id: 42, startDate: jan1)), throwsStateError);
  });

  test('delete removes the cycle', () async {
    final saved = await repo.add(Cycle(startDate: jan1));
    await repo.delete(saved.id!);
    expect(await repo.getAll(), isEmpty);
  });

  test('watchAll emits on every change', () async {
    final emissions = <int>[];
    final sub = repo.watchAll().listen((c) => emissions.add(c.length));
    await pumpEventQueue();
    final saved = await repo.add(Cycle(startDate: jan1));
    await pumpEventQueue();
    await repo.add(Cycle(startDate: jan29));
    await pumpEventQueue();
    await repo.delete(saved.id!);
    await pumpEventQueue();
    await sub.cancel();
    expect(emissions, [0, 1, 2, 1]);
  });

  test('the database itself rejects an end before the start', () async {
    await expectLater(
      db.customStatement(
        'INSERT INTO cycles (start_date, period_end_date, exclude_from_stats) '
        'VALUES (100, 90, 0)',
      ),
      throwsA(anything),
    );
  });
}
