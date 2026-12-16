import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/data_import/domain/csv_reader.dart';
import 'package:tithi/features/data_import/domain/date_formats.dart';
import 'package:tithi/features/data_import/domain/import_plan.dart';

final today = LocalDate(2026, 12, 15);

CsvTable table(String csv) =>
    CsvReader.read(Uint8List.fromList(utf8.encode(csv)));

const periods = ColumnMapping(layout: ImportLayout.periods, date: 0, end: 1);

ImportPlan planOf(
  String csv, {
  ColumnMapping mapping = periods,
  DateLayout layout = DateLayout.yearFirst,
  List<Cycle> existing = const [],
  Set<LocalDate> logged = const {},
}) => ImportPlanner.plan(
  table(csv),
  mapping,
  layout,
  existing: existing,
  loggedDays: logged,
  today: today,
  typicalPeriodLength: 5,
);

Cycle period(String start, [String? end]) => Cycle(
  startDate: LocalDate.parse(start),
  periodEndDate: end == null ? null : LocalDate.parse(end),
);

void main() {
  group('one row per period', () {
    test('every valid row becomes a period, oldest first', () {
      final p = planOf(
        'start,end\n2026-10-20,2026-10-24\n2026-09-22,2026-09-26\n',
      );
      expect(p.periods, [
        period('2026-09-22', '2026-09-26'),
        period('2026-10-20', '2026-10-24'),
      ]);
      expect(p.skipped, isEmpty);
      expect(p.estimatedEnd, isNull);
    });

    test('the chosen day/month order is used for every row', () {
      final p = planOf(
        'start,end\n03/04/2026,07/04/2026\n',
        layout: DateLayout.dayFirst,
      );
      expect(p.periods.single, period('2026-04-03', '2026-04-07'));
      final q = planOf(
        'start,end\n03/04/2026,03/08/2026\n',
        layout: DateLayout.monthFirst,
      );
      expect(q.periods.single, period('2026-03-04', '2026-03-08'));
    });

    test('malformed rows are skipped with a reason and their line', () {
      final p = planOf(
        'start,end\n'
        ',2026-01-05\n' // 2: no date
        'soon,2026-01-05\n' // 3: bad start
        '2026-02-01,later\n' // 4: bad end
        '2026-03-09,2026-03-02\n' // 5: ends before it starts
        '2027-01-01,\n' // 6: future
        '2026-12-10,2026-12-20\n' // 7: ends in the future
        '2026-04-01,2026-04-05\n', // 8: fine
      );
      expect(p.periods, [period('2026-04-01', '2026-04-05')]);
      expect(p.skipped, const [
        SkippedRow(2, SkipReason.noDate),
        SkippedRow(3, SkipReason.badDate),
        SkippedRow(4, SkipReason.badDate),
        SkippedRow(5, SkipReason.endBeforeStart),
        SkippedRow(6, SkipReason.future),
        SkippedRow(7, SkipReason.future),
      ]);
    });

    test('duplicates and overlaps inside the file: the first is kept', () {
      final p = planOf(
        'start,end\n'
        '2026-05-01,2026-05-05\n'
        '2026-05-01,2026-05-05\n'
        '2026-05-03,2026-05-08\n'
        '2026-06-01,2026-06-04\n',
      );
      expect(p.periods, [
        period('2026-05-01', '2026-05-05'),
        period('2026-06-01', '2026-06-04'),
      ]);
      expect(p.skipped, const [
        SkippedRow(3, SkipReason.duplicateInFile),
        SkippedRow(4, SkipReason.overlapsInFile),
      ]);
    });

    test('already in Tithi, or overlapping it: skipped, never overwritten', () {
      final existing = [
        Cycle(
          id: 1,
          startDate: LocalDate(2026, 7, 1),
          periodEndDate: LocalDate(2026, 7, 5),
        ),
        Cycle(
          id: 2,
          startDate: LocalDate(2026, 8, 1),
          periodEndDate: LocalDate(2026, 8, 5),
        ),
      ];
      final p = planOf(
        'start,end\n'
        '2026-07-01,2026-07-05\n' // same
        '2026-08-03,2026-08-09\n' // overlaps
        '2026-08-01,\n' // same start, no end: the same period
        '2026-09-01,2026-09-04\n', // new
        existing: existing,
      );
      expect(p.periods, [period('2026-09-01', '2026-09-04')]);
      expect(p.skipped, const [
        SkippedRow(2, SkipReason.alreadyInTithi),
        SkippedRow(3, SkipReason.overlapsTithi),
        SkippedRow(4, SkipReason.alreadyInTithi),
      ]);
    });

    test('importing the same file twice adds nothing the second time', () {
      const csv = 'start,end\n2026-05-01,2026-05-05\n2026-06-01,2026-06-04\n';
      final first = planOf(csv);
      final again = planOf(csv, existing: first.periods);
      expect(again.isEmpty, isTrue);
      expect(
        again.skipped.map((s) => s.reason),
        everyElement(SkipReason.alreadyInTithi),
      );
    });

    test('older periods may lack an end date (length unknown)', () {
      final p = planOf('start\n2026-05-01\n2026-06-01\n2026-12-12\n');
      expect(p.periods.first.periodEndDate, isNull);
      expect(p.periods[1].periodEndDate, isNull);
      // The newest started 3 days ago: it may still be going.
      expect(p.periods.last, period('2026-12-12'));
      expect(p.estimatedEnd, isNull);
    });

    test('a newest period long over with no end gets the typical length, '
        'and the preview says so', () {
      final p = planOf('start\n2026-10-01\n2026-11-01\n');
      expect(p.periods.last, period('2026-11-01', '2026-11-05'));
      expect(p.estimatedEnd, LocalDate(2026, 11, 1));
    });

    test('no estimate when Tithi already has a newer period', () {
      final p = planOf(
        'start\n2026-10-01\n',
        existing: [Cycle(id: 1, startDate: LocalDate(2026, 11, 20))],
      );
      expect(p.periods.single.periodEndDate, isNull);
      expect(p.estimatedEnd, isNull);
    });
  });

  group('one row per day', () {
    const days = ColumnMapping(
      layout: ImportLayout.days,
      date: 0,
      flow: 1,
      periodMarker: 2,
    );

    test('consecutive period days become one period, with their flow', () {
      final p = planOf(
        'date,flow,period\n'
        '2026-11-01,heavy,yes\n'
        '2026-11-02,Medium,yes\n'
        '2026-11-03,,yes\n'
        '2026-11-04,spotting,\n'
        '2026-11-10,,\n'
        '2026-11-29,light,\n'
        '2026-11-30,very heavy,\n',
        mapping: days,
      );
      expect(p.periods, [
        period('2026-11-01', '2026-11-03'),
        period('2026-11-29', '2026-11-30'),
      ]);
      expect(p.flows, {
        LocalDate(2026, 11, 1): FlowLevel.heavy,
        LocalDate(2026, 11, 2): FlowLevel.medium,
        LocalDate(2026, 11, 4): FlowLevel.spotting,
        LocalDate(2026, 11, 29): FlowLevel.light,
        LocalDate(2026, 11, 30): FlowLevel.veryHeavy,
      });
    });

    test('flow is never written over a day the user logged', () {
      final p = planOf(
        'date,flow,period\n2026-11-01,heavy,yes\n2026-11-02,light,yes\n',
        mapping: days,
        logged: {LocalDate(2026, 11, 1)},
      );
      expect(p.flows.keys, [LocalDate(2026, 11, 2)]);
      expect(p.flowDaysKept, 1);
      expect(p.periods.single, period('2026-11-01', '2026-11-02'));
    });

    test('an unknown flow word is counted, the day still counts', () {
      final p = planOf(
        'date,flow,period\n2026-11-01,gushing,yes\n',
        mapping: days,
      );
      expect(p.unknownFlow, 1);
      expect(p.flows, isEmpty);
      expect(p.periods, hasLength(1));
    });

    test("Tithi's own export: recognised and mapped", () {
      const header = 'date,cycle_day,period,period_start,flow,mood_1to5,notes';
      final t = table('$header\n2026-11-01,1,yes,yes,heavy,3,"a, b"\n');
      expect(ColumnGuess.isTithiExport(t.header), isTrue);
      final m = ColumnGuess.guess(t.header)!;
      expect(m.layout, ImportLayout.days);
      expect(t.header[m.date], 'date');
      expect(t.header[m.flow!], 'flow');
      expect(t.header[m.periodMarker!], 'period');
    });
  });

  group('column guesses (pre-filled, the user checks them)', () {
    test('start/end headers', () {
      final m = ColumnGuess.guess(['Period start', 'Period end', 'Notes'])!;
      expect(
        m,
        const ColumnMapping(layout: ImportLayout.periods, date: 0, end: 1),
      );
    });

    test('a date column with flow means one row per day', () {
      final m = ColumnGuess.guess(['Date', 'Flow'])!;
      expect(m.layout, ImportLayout.days);
      expect(m.flow, 1);
    });

    test('nothing recognisable: no guess', () {
      expect(ColumnGuess.guess(['a', 'b']), isNull);
    });

    test('a days mapping needs a flow or period column', () {
      expect(
        const ColumnMapping(layout: ImportLayout.days, date: 0).complete,
        isFalse,
      );
    });
  });

  test('flow words', () {
    expect(ImportPlanner.flowOf('Very_Heavy'), FlowLevel.veryHeavy);
    expect(ImportPlanner.flowOf(' LIGHT '), FlowLevel.light);
    expect(ImportPlanner.flowOf('none'), FlowLevel.none);
    expect(ImportPlanner.flowOf('?'), isNull);
  });
}
