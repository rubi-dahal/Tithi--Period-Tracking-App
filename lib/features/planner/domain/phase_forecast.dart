import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';

/// What a day is likely to look like, worked out from today's snapshot.
@immutable
class ForecastDay {
  const ForecastDay({
    required this.date,
    required this.cycleDay,
    required this.phase,
    required this.periodLikely,
    required this.fertile,
    required this.projected,
  });

  final LocalDate date;
  final int cycleDay;
  final CyclePhase phase;

  /// A period day: in the current period, or in a predicted one.
  final bool periodLikely;

  /// In the estimated fertile window.
  final bool fertile;

  /// After the next predicted period, where cycles are only projected with
  /// the predicted length. Shown as less certain.
  final bool projected;

  @override
  bool operator ==(Object other) =>
      other is ForecastDay &&
      other.date == date &&
      other.cycleDay == cycleDay &&
      other.phase == phase &&
      other.periodLikely == periodLikely &&
      other.fertile == fertile &&
      other.projected == projected;

  @override
  int get hashCode =>
      Object.hash(date, cycleDay, phase, periodLikely, fertile, projected);

  @override
  String toString() =>
      'ForecastDay($date, day $cycleDay, ${phase.name}'
      '${periodLikely ? ', period' : ''}${fertile ? ', fertile' : ''}'
      '${projected ? ', projected' : ''})';
}

/// Expected cycle phase for today and the days ahead, for the planner and
/// the home-screen widget.
///
/// Only while predictions are active: a late period, pregnancy, postpartum,
/// menopause or no data give null, because any phase shown then would be a
/// guess.
abstract final class PhaseForecast {
  /// Cycles projected past the next predicted period. Further than this,
  /// nothing is shown.
  static const int maxProjectedCycles = 2;

  static ForecastDay? on(CycleSnapshot s, LocalDate date) {
    final current = s.currentCycle;
    final next = s.nextPeriod;
    final fertile = s.fertileWindow;
    if (s.status != EngineStatus.active ||
        current == null ||
        next == null ||
        fertile == null ||
        date.isBefore(s.today) ||
        date.isBefore(current.startDate)) {
      return null;
    }

    if (date.isBefore(next.expected)) {
      final phase = CycleEngine.phaseOn(
        date,
        cycle: current,
        periodLength: s.estimatedPeriodLength,
        estimatedOvulation: fertile.estimatedOvulation,
      );
      return ForecastDay(
        date: date,
        cycleDay: current.startDate.daysUntil(date) + 1,
        phase: phase,
        periodLikely: phase == CyclePhase.menstrual,
        fertile: fertile.window.contains(date),
        projected: false,
      );
    }

    // A projected cycle starting on the expected date, then every
    // predicted cycle length after it.
    final length = next.predictedCycleLength;
    final k = next.expected.daysUntil(date) ~/ length;
    if (k > maxProjectedCycles) return null;
    final start = next.expected.addDays(k * length);
    final periodLength = math.min(s.estimatedPeriodLength, length - 1);
    final ovulation = start.addDays(
      math.max(length - CycleEngine.lutealDays, periodLength),
    );
    final phase = CycleEngine.phaseOn(
      date,
      cycle: Cycle(startDate: start),
      periodLength: periodLength,
      estimatedOvulation: ovulation,
    );
    return ForecastDay(
      date: date,
      cycleDay: start.daysUntil(date) + 1,
      phase: phase,
      periodLikely: phase == CyclePhase.menstrual,
      fertile: date.isWithin(
        ovulation.addDays(-CycleEngine.fertileDaysBefore),
        ovulation.addDays(CycleEngine.fertileDaysAfter),
      ),
      projected: true,
    );
  }

  /// [on] for each of [days] days from [from].
  static List<ForecastDay?> range(CycleSnapshot s, LocalDate from, int days) =>
      [for (var i = 0; i < days; i++) on(s, from.addDays(i))];
}
