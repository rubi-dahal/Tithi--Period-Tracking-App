import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/planner/domain/plan_note.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

void main() {
  final today = LocalDate(2026, 12, 15);

  /// Regular 28-day cycles with 5-day periods; the last began 10 days ago.
  CycleSnapshot snapshot({int cycles = 4, LifeStage stage = LifeStage.track}) {
    final last = today.addDays(-10);
    return const CycleEngine().analyze(
      EngineInput(
        today: today,
        lifeStage: stage,
        cycles: [
          for (var i = cycles - 1; i >= 0; i--)
            Cycle(
              startDate: last.addDays(-28 * i),
              periodEndDate: last.addDays(-28 * i + 4),
            ),
        ],
      ),
    );
  }

  test('a day in the estimated fertile window gets the fertile note', () {
    final s = snapshot();
    final ovulation = s.fertileWindow!.estimatedOvulation;
    expect(
      PlanNote.forDate(s, ovulation),
      const PlanNote(PlanNoteKind.fertile, rough: false),
    );
  });

  test('a day in the predicted start range gets the period note', () {
    final s = snapshot();
    final next = s.nextPeriod!;
    for (final d in [next.range.start, next.expected, next.range.end]) {
      expect(PlanNote.forDate(s, d)?.kind, PlanNoteKind.period, reason: '$d');
    }
  });

  test('days beyond the next prediction are projected: a rough estimate', () {
    final s = snapshot();
    final next = s.nextPeriod!;
    expect(PlanNote.forDate(s, next.expected)!.rough, isTrue);
    expect(
      PlanNote.forDate(s, next.expected.addDays(28))?.kind,
      PlanNoteKind.period,
    );
  });

  test('a quiet luteal day has no note', () {
    final s = snapshot();
    final ovulation = s.fertileWindow!.estimatedOvulation;
    expect(PlanNote.forDate(s, ovulation.addDays(5)), isNull);
  });

  test('low confidence is always rough', () {
    final s = snapshot(cycles: 1);
    expect(s.nextPeriod!.confidence, Confidence.low);
    final note = PlanNote.forDate(s, s.nextPeriod!.expected);
    expect(note?.rough, isTrue);
  });

  test('no note without predictions: no history, or pregnancy', () {
    expect(PlanNote.forDate(snapshot(cycles: 0), today), isNull);
    final pregnant = snapshot(stage: LifeStage.pregnancy);
    expect(PlanNote.forDate(pregnant, today.addDays(18)), isNull);
  });
}
