import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/calendar/domain/calendar_month.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

void main() {
  final today = LocalDate(2026, 12, 15); // a Tuesday

  CalendarDay at(List<CalendarDay> grid, LocalDate d) =>
      grid.firstWhere((c) => c.date == d);

  group('grid', () {
    test('has 42 days starting on the Monday on or before the 1st', () {
      final grid = CalendarMonth.build(
        month: today,
        today: today,
        cycles: const [],
        logs: const [],
        periodLength: 5,
      );
      expect(grid, hasLength(42));
      // 1 Dec 2026 is a Tuesday, so the grid starts on Monday 30 Nov.
      expect(grid.first.date, LocalDate(2026, 11, 30));
      expect(grid.first.date.weekday, DateTime.monday);
      expect(grid.first.inMonth, isFalse);
      expect(at(grid, LocalDate(2026, 12, 1)).inMonth, isTrue);
      expect(at(grid, LocalDate(2026, 12, 31)).inMonth, isTrue);
      expect(grid.last.inMonth, isFalse);
      expect(grid.where((d) => d.isToday).single.date, today);
    });

    test('a month starting on Monday starts the grid on the 1st', () {
      // 1 June 2026 is a Monday.
      final first = LocalDate(2026, 6, 1);
      expect(CalendarMonth.gridStart(LocalDate(2026, 6, 20)), first);
    });

    test('consecutive days, no gaps, across a year boundary', () {
      final grid = CalendarMonth.build(
        month: LocalDate(2027, 1, 1),
        today: today,
        cycles: const [],
        logs: const [],
        periodLength: 5,
      );
      for (var i = 1; i < grid.length; i++) {
        expect(grid[i - 1].date.daysUntil(grid[i].date), 1);
      }
    });
  });

  test('period days come from cycles and bleeding logs', () {
    final grid = CalendarMonth.build(
      month: today,
      today: today,
      cycles: [
        Cycle(
          startDate: LocalDate(2026, 12, 1),
          periodEndDate: LocalDate(2026, 12, 3),
        ),
      ],
      logs: [
        DayLog(date: LocalDate(2026, 12, 10), flow: FlowLevel.light),
        DayLog(date: LocalDate(2026, 12, 11), flow: FlowLevel.spotting),
        DayLog(date: LocalDate(2026, 12, 12), mood: 3),
      ],
      periodLength: 5,
    );
    for (var d = 1; d <= 3; d++) {
      expect(at(grid, LocalDate(2026, 12, d)).isPeriod, isTrue);
    }
    expect(at(grid, LocalDate(2026, 12, 4)).isPeriod, isFalse);
    expect(at(grid, LocalDate(2026, 12, 10)).isPeriod, isTrue);
    expect(at(grid, LocalDate(2026, 12, 11)).isPeriod, isFalse);
    expect(at(grid, LocalDate(2026, 12, 11)).hasLog, isTrue);
    expect(at(grid, LocalDate(2026, 12, 12)).hasLog, isTrue);
    expect(at(grid, LocalDate(2026, 12, 13)).hasLog, isFalse);
  });

  test('an open-ended period is drawn up to its typical length, '
      'never past today', () {
    final grid = CalendarMonth.build(
      month: today,
      today: today,
      cycles: [Cycle(startDate: LocalDate(2026, 12, 14))],
      logs: const [],
      periodLength: 5,
    );
    expect(at(grid, LocalDate(2026, 12, 14)).isPeriod, isTrue);
    expect(at(grid, today).isPeriod, isTrue);
    expect(at(grid, LocalDate(2026, 12, 16)).isPeriod, isFalse);
  });

  test('predicted and fertile days come from the engine snapshot', () {
    final cycles = [
      for (final start in [
        LocalDate(2026, 9, 1),
        LocalDate(2026, 9, 29),
        LocalDate(2026, 10, 27),
        LocalDate(2026, 11, 24),
      ])
        Cycle(startDate: start, periodEndDate: start.addDays(4)),
    ];
    final snapshot = const CycleEngine().analyze(
      EngineInput(
        cycles: cycles,
        today: today,
        typicalCycleLength: 28,
        typicalPeriodLength: 5,
        lifeStage: LifeStage.track,
      ),
    );
    final next = snapshot.nextPeriod!;
    final grid = CalendarMonth.build(
      month: today,
      today: today,
      cycles: cycles,
      logs: const [],
      periodLength: 5,
      snapshot: snapshot,
    );
    // The expected day and the 4 days after it are predicted.
    for (var i = 0; i < 5; i++) {
      final day = next.expected.addDays(i);
      if (grid.any((c) => c.date == day)) {
        expect(at(grid, day).isPredictedPeriod, isTrue, reason: '$day');
      }
    }
    // Nothing on or before today is predicted.
    expect(
      grid.where((c) => c.isPredictedPeriod && !c.date.isAfter(today)),
      isEmpty,
    );
    // Logged period days are never also fertile.
    expect(grid.where((c) => c.isPeriod && c.isFertile), isEmpty);
    expect(grid.where((c) => c.isPeriod && c.isPredictedPeriod), isEmpty);
  });
}
