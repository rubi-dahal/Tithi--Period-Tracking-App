import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/planner/domain/phase_forecast.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/planner/domain/plan_suggestions.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

void main() {
  final today = LocalDate(2026, 12, 15);

  /// Four regular 28-day cycles with 5-day periods, the last starting
  /// [lastStartAgo] days ago.
  CycleSnapshot snapshot({
    int lastStartAgo = 10,
    LifeStage stage = LifeStage.track,
  }) {
    final last = today.addDays(-lastStartAgo);
    return const CycleEngine().analyze(
      EngineInput(
        today: today,
        lifeStage: stage,
        cycles: [
          for (var i = 3; i >= 0; i--)
            Cycle(
              startDate: last.addDays(-28 * i),
              periodEndDate: last.addDays(-28 * i + 4),
            ),
        ],
      ),
    );
  }

  group('PhaseForecast', () {
    test('today matches the engine\'s own cycle day and phase', () {
      final s = snapshot();
      final f = PhaseForecast.on(s, today)!;
      expect(f.cycleDay, s.cycleDay);
      expect(f.phase, s.phase);
      expect(f.projected, isFalse);
    });

    test('the rest of this cycle follows the estimated ovulation', () {
      final s = snapshot();
      final ovulation = s.fertileWindow!.estimatedOvulation;
      expect(PhaseForecast.on(s, ovulation)!.phase, CyclePhase.ovulatory);
      expect(
        PhaseForecast.on(s, ovulation.addDays(2))!.phase,
        CyclePhase.luteal,
      );
      expect(PhaseForecast.on(s, ovulation)!.fertile, isTrue);
    });

    test('from the expected start, cycles are projected and marked so', () {
      final s = snapshot();
      final next = s.nextPeriod!;
      final f = PhaseForecast.on(s, next.expected)!;
      expect(f.cycleDay, 1);
      expect(f.phase, CyclePhase.menstrual);
      expect(f.periodLikely, isTrue);
      expect(f.projected, isTrue);

      final second = PhaseForecast.on(
        s,
        next.expected.addDays(next.predictedCycleLength + 6),
      )!;
      expect(second.cycleDay, 7);
      expect(second.phase, CyclePhase.follicular);
    });

    test('projected fertile days sit about 14 days before the next start', () {
      final s = snapshot();
      final next = s.nextPeriod!;
      final ovulation = next.expected.addDays(
        next.predictedCycleLength - CycleEngine.lutealDays,
      );
      expect(PhaseForecast.on(s, ovulation)!.fertile, isTrue);
      expect(PhaseForecast.on(s, ovulation)!.phase, CyclePhase.ovulatory);
      expect(PhaseForecast.on(s, ovulation.addDays(-6))!.fertile, isFalse);
    });

    test(
      'nothing past ${PhaseForecast.maxProjectedCycles} projected cycles',
      () {
        final s = snapshot();
        final next = s.nextPeriod!;
        final limit = next.expected.addDays(
          next.predictedCycleLength * (PhaseForecast.maxProjectedCycles + 1),
        );
        expect(PhaseForecast.on(s, limit.addDays(-1)), isNotNull);
        expect(PhaseForecast.on(s, limit), isNull);
      },
    );

    test('nothing for past days', () {
      expect(PhaseForecast.on(snapshot(), today.addDays(-1)), isNull);
    });

    test('nothing while not predicting: pregnancy, menopause, late, empty', () {
      expect(
        PhaseForecast.on(snapshot(stage: LifeStage.pregnancy), today),
        isNull,
      );
      expect(
        PhaseForecast.on(snapshot(stage: LifeStage.menopause), today),
        isNull,
      );
      expect(PhaseForecast.on(snapshot(lastStartAgo: 45), today), isNull);
      final empty = const CycleEngine().analyze(
        EngineInput(cycles: const [], today: today),
      );
      expect(PhaseForecast.on(empty, today), isNull);
    });

    test('range gives one entry per day', () {
      final r = PhaseForecast.range(snapshot(), today, 28);
      expect(r, hasLength(28));
      expect(r.first!.date, today);
      expect(r.last!.date, today.addDays(27));
      for (var i = 1; i < 28; i++) {
        expect(r[i]!.date, r[i - 1]!.date.addDays(1));
      }
    });
  });

  group('PlanSuggestions', () {
    test('general guidance per kind of plan', () {
      expect(PlanSuggestions.preferredPhases(PlanCategory.workout), [
        CyclePhase.follicular,
        CyclePhase.ovulatory,
      ]);
      expect(PlanSuggestions.preferredPhases(PlanCategory.social), [
        CyclePhase.ovulatory,
        CyclePhase.follicular,
      ]);
      expect(PlanSuggestions.preferredPhases(PlanCategory.selfCare), [
        CyclePhase.menstrual,
        CyclePhase.luteal,
      ]);
      expect(PlanSuggestions.preferredPhases(PlanCategory.other), isEmpty);
    });

    test('the user\'s own energy pattern wins over general guidance', () {
      final mine = [
        CyclePhase.luteal,
        CyclePhase.menstrual,
        CyclePhase.follicular,
      ];
      expect(
        PlanSuggestions.preferredPhases(
          PlanCategory.workout,
          energyOrder: mine,
        ),
        [CyclePhase.luteal, CyclePhase.menstrual],
      );
      expect(
        PlanSuggestions.preferredPhases(
          PlanCategory.selfCare,
          energyOrder: mine,
        ),
        [CyclePhase.menstrual, CyclePhase.luteal],
        reason: 'rest suggestions stay general',
      );
    });

    test('up to 3 days in the best phase, soonest first', () {
      final s = snapshot(lastStartAgo: 2);
      final forecast = PhaseForecast.range(s, today, 28);
      final days = PlanSuggestions.goodDays(PlanCategory.workout, forecast);
      expect(days, hasLength(3));
      for (final d in days) {
        expect(PhaseForecast.on(s, d)!.phase, CyclePhase.follicular);
      }
      expect(days, [...days]..sort());
      expect(
        days.first,
        forecast.firstWhere((f) => f!.phase == CyclePhase.follicular)!.date,
      );
    });

    test('busy days are skipped', () {
      final s = snapshot(lastStartAgo: 2);
      final forecast = PhaseForecast.range(s, today, 28);
      final free = PlanSuggestions.goodDays(PlanCategory.workout, forecast);
      final busy = PlanSuggestions.goodDays(
        PlanCategory.workout,
        forecast,
        busy: {free.first},
      );
      expect(busy, isNot(contains(free.first)));
      expect(busy, hasLength(3));
    });

    test('travel avoids likely period days', () {
      final forecast = PhaseForecast.range(snapshot(), today, 28);
      final days = PlanSuggestions.goodDays(PlanCategory.travel, forecast);
      for (final d in days) {
        expect(PhaseForecast.on(snapshot(), d)!.periodLikely, isFalse);
      }
    });

    test('no forecast or "other": no suggestions', () {
      final none = List<ForecastDay?>.filled(28, null);
      expect(PlanSuggestions.goodDays(PlanCategory.workout, none), isEmpty);
      final forecast = PhaseForecast.range(snapshot(), today, 28);
      expect(PlanSuggestions.goodDays(PlanCategory.other, forecast), isEmpty);
    });
  });
}
