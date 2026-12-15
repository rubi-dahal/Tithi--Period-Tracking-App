import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/conditions/domain/stage_progress.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';

void main() {
  final today = LocalDate(2026, 12, 15);

  group('pregnancy', () {
    test('counts weeks and the due date from the latest period start', () {
      final p = StageProgress.pregnancy(
        cycles: [
          Cycle(startDate: today.addDays(-100)),
          Cycle(startDate: today.addDays(-70)),
        ],
        today: today,
      )!;
      expect(p.lastPeriodStart, today.addDays(-70));
      expect(p.week, 11);
      expect(p.dueDate, today.addDays(-70 + 280));
    });

    test('the first 6 days are week 1; day 7 starts week 2', () {
      PregnancyProgress at(int days) => StageProgress.pregnancy(
        cycles: [Cycle(startDate: today.addDays(-days))],
        today: today,
      )!;
      expect(at(0).week, 1);
      expect(at(6).week, 1);
      expect(at(7).week, 2);
      expect(at(280).week, 41);
    });

    test('falls back to the day pregnancy mode was turned on', () {
      final p = StageProgress.pregnancy(
        cycles: const [],
        today: today,
        stageStartedOn: today.addDays(-14),
      )!;
      expect(p.week, 3);
    });

    test('ignores periods older than 300 days and future ones', () {
      expect(
        StageProgress.pregnancy(
          cycles: [
            Cycle(startDate: today.addDays(-301)),
            Cycle(startDate: today.addDays(5)),
          ],
          today: today,
        ),
        isNull,
      );
    });

    test('no dates at all: nothing to show', () {
      expect(StageProgress.pregnancy(cycles: const [], today: today), isNull);
    });
  });

  group('postpartum', () {
    test('whole weeks since the stage began', () {
      int? weeks(int days) => StageProgress.postpartumWeeks(
        today: today,
        stageStartedOn: today.addDays(-days),
      );
      expect(weeks(0), 0);
      expect(weeks(6), 0);
      expect(weeks(7), 1);
      expect(weeks(22), 3);
    });

    test('no or future start date: null', () {
      expect(StageProgress.postpartumWeeks(today: today), isNull);
      expect(
        StageProgress.postpartumWeeks(
          today: today,
          stageStartedOn: today.addDays(1),
        ),
        isNull,
      );
    });
  });
}
