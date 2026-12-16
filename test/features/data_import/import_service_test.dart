import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/data_import/data/import_service.dart';
import 'package:tithi/features/data_import/domain/csv_reader.dart';
import 'package:tithi/features/data_import/domain/date_formats.dart';
import 'package:tithi/features/data_import/domain/import_plan.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late ImportService service;
  late DriftCycleRepository cycles;
  late DriftDayLogRepository logs;
  final today = LocalDate(2026, 12, 15);
  final clock = FixedClock(DateTime(2026, 12, 15, 9));

  setUp(() {
    db = newTestDatabase();
    service = ImportService(db, clock: clock);
    cycles = DriftCycleRepository(db);
    logs = DriftDayLogRepository(db, clock);
  });
  tearDown(() => closeTestDatabase(db));

  Future<ImportPlan> planFor(String csv, ColumnMapping mapping) async =>
      ImportPlanner.plan(
        CsvReader.read(Uint8List.fromList(utf8.encode(csv))),
        mapping,
        DateLayout.yearFirst,
        existing: await cycles.getAll(),
        loggedDays: await service.loggedDays(),
        today: today,
        typicalPeriodLength: 5,
      );

  /// Six 28-day cycles, the newest starting 2026-11-30.
  String history() {
    final out = StringBuffer('start,end\n');
    for (var i = 5; i >= 0; i--) {
      final s = LocalDate(2026, 11, 30).addDays(-28 * i);
      out.writeln('$s,${s.addDays(4)}');
    }
    return out.toString();
  }

  const periods = ColumnMapping(layout: ImportLayout.periods, date: 0, end: 1);
  const days = ColumnMapping(layout: ImportLayout.days, date: 0, flow: 1);

  test(
    'import saves the periods in one batch; predictions recompute',
    () async {
      final before = const CycleEngine().analyze(
        EngineInput(cycles: await cycles.getAll(), today: today),
      );
      expect(before.status, EngineStatus.noData);

      final batch = await service.apply(
        await planFor(history(), periods),
        fileName: 'old-app.csv',
      );
      expect(batch.periodCount, 6);
      final saved = await cycles.getAll();
      expect(saved, hasLength(6));

      final after = const CycleEngine().analyze(
        EngineInput(cycles: saved, today: today),
      );
      expect(after.status, EngineStatus.active);
      expect(after.cycleDay, 16);
      expect(after.nextPeriod!.expected, LocalDate(2026, 12, 28));
      expect(after.nextPeriod!.basis.cyclesUsed, greaterThanOrEqualTo(5));

      final last = await service.last();
      expect(last!.id, batch.id);
      expect(last.fileName, 'old-app.csv');
    },
  );

  test('undo removes exactly what the import added', () async {
    final mine = await cycles.add(
      Cycle(
        startDate: LocalDate(2026, 1, 3),
        periodEndDate: LocalDate(2026, 1, 7),
      ),
    );
    await logs.save(DayLog(date: LocalDate(2026, 11, 1), mood: 4));
    final batch = await service.apply(
      await planFor(
        'date,flow\n2026-11-01,heavy\n2026-11-02,heavy\n2026-11-03,light\n',
        days,
      ),
      fileName: 'days.csv',
    );
    expect(batch.periodCount, 1);
    // The user's logged day keeps its own entry; the others get flow.
    expect(batch.flowDayCount, 2);
    expect((await logs.getDay(LocalDate(2026, 11, 1)))!.flow, isNull);
    expect((await logs.getDay(LocalDate(2026, 11, 2)))!.flow, FlowLevel.heavy);

    await service.undo(batch.id);
    expect(await cycles.getAll(), [mine]);
    expect(await logs.getDay(LocalDate(2026, 11, 2)), isNull);
    expect(await logs.getDay(LocalDate(2026, 11, 3)), isNull);
    expect((await logs.getDay(LocalDate(2026, 11, 1)))!.mood, 4);
    expect(await service.last(), isNull);
  });

  test(
    'what the user changes after an import is theirs: undo keeps it',
    () async {
      final batch = await service.apply(
        await planFor(history(), periods),
        fileName: 'a.csv',
      );
      final all = await cycles.getAll();
      final edited = all.first;
      await cycles.update(
        Cycle(
          id: edited.id,
          startDate: edited.startDate,
          periodEndDate: edited.startDate.addDays(5),
        ),
      );
      final day = LocalDate(2026, 11, 30);
      await service.apply(
        await planFor('date,flow\n$day,heavy\n', days),
        fileName: 'b.csv',
      );
      final second = (await service.last())!;
      await logs.save(DayLog(date: day, flow: FlowLevel.heavy, mood: 2));

      await service.undo(second.id);
      expect((await logs.getDay(day))!.mood, 2);
      await service.undo(batch.id);
      final left = await cycles.getAll();
      expect(left, hasLength(1));
      expect(left.single.id, edited.id);
    },
  );

  test('a clash found while saving rolls the whole import back', () async {
    final plan = await planFor(history(), periods);
    // A period added between the preview and the import, on a planned day.
    await cycles.add(Cycle(startDate: plan.periods[2].startDate));
    await expectLater(
      service.apply(plan, fileName: 'x.csv'),
      throwsA(anything),
    );
    expect(await cycles.getAll(), hasLength(1));
    expect(await service.last(), isNull);
  });

  test('a long file name is shortened, not refused', () async {
    final batch = await service.apply(
      await planFor('start,end\n2026-05-01,2026-05-04\n', periods),
      fileName: '${'n' * 400}.csv',
    );
    expect(batch.fileName.length, 255);
  });
}
