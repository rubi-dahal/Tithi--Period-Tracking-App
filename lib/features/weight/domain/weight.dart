import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// One weight on one day. Stored in kg whatever the unit shown.
@immutable
class WeightEntry {
  const WeightEntry({required this.date, required this.kg});

  final LocalDate date;
  final double kg;

  /// Throws [ArgumentError] outside [AppSettings.minWeightKg] to
  /// [AppSettings.maxWeightKg].
  void validate() {
    if (kg.isNaN ||
        kg < AppSettings.minWeightKg ||
        kg > AppSettings.maxWeightKg) {
      throw ArgumentError.value(kg, 'kg', 'out of range');
    }
  }

  @override
  bool operator ==(Object other) =>
      other is WeightEntry && other.date == date && other.kg == kg;

  @override
  int get hashCode => Object.hash(date, kg);

  @override
  String toString() => 'WeightEntry($date, $kg kg)';
}

/// kg ⇄ lb. Values are shown to one decimal place.
abstract final class WeightUnits {
  /// The international pound.
  static const double kgPerLb = 0.45359237;

  static double toKg(double value, WeightUnit unit) =>
      unit == WeightUnit.kg ? value : value * kgPerLb;

  static double fromKg(double kg, WeightUnit unit) =>
      unit == WeightUnit.kg ? kg : kg / kgPerLb;

  /// Rounded to one decimal, for display and for the edit field.
  static double rounded(double kg, WeightUnit unit) =>
      (fromKg(kg, unit) * 10).round() / 10;
}

/// The change between two weights.
@immutable
class WeightChange {
  const WeightChange({required this.from, required this.to});

  final WeightEntry from;
  final WeightEntry to;

  double get kg => to.kg - from.kg;

  /// Change relative to the earlier weight (0.05 = 5%).
  double get share => kg / from.kg;
}

/// Progress towards an optional goal, in either direction.
@immutable
class GoalProgress {
  const GoalProgress({
    required this.startKg,
    required this.currentKg,
    required this.goalKg,
  });

  final double startKg;
  final double currentKg;
  final double goalKg;

  /// Still to go (always positive), 0 once reached.
  double get remainingKg => reached ? 0 : (goalKg - currentKg).abs();

  /// Reached, or gone past it, in the goal's direction.
  bool get reached {
    if ((currentKg - goalKg).abs() < WeightAnalysis.goalToleranceKg) {
      return true;
    }
    return goalKg < startKg ? currentKg <= goalKg : currentKg >= goalKg;
  }

  /// 0 at the start, 1 at the goal.
  double get fraction {
    if (reached) return 1;
    final total = goalKg - startKg;
    if (total.abs() < WeightAnalysis.goalToleranceKg) return 1;
    return ((currentKg - startKg) / total).clamp(0, 1).toDouble();
  }
}

/// Average weight per phase in one finished cycle.
@immutable
class CyclePhaseWeights {
  const CyclePhaseWeights({required this.cycleStart, required this.averages});

  final LocalDate cycleStart;
  final Map<CyclePhase, double> averages;
}

/// Plain, neutral arithmetic over the user's own weights. No BMI, no
/// targets, no judgement: changes are reported as numbers only.
abstract final class WeightAnalysis {
  /// "Change over N days" windows shown on the Weight screen.
  static const List<int> windows = [7, 30, 90];

  /// The window and share for the gentle "mention it to a doctor" note.
  static const int sharpChangeDays = 30;
  static const double sharpChangeShare = 0.05;

  /// Within this of the goal counts as reached.
  static const double goalToleranceKg = 0.1;

  /// Finished cycles shown in the same-phase comparison.
  static const int samePhaseCycles = 3;

  /// The change over [days]: from the latest weight back to the most recent
  /// weight on or before [days] days earlier. That earlier weight must not
  /// be much older (no more than half the window again, at least 3 days),
  /// so a stale entry never stands in for "a week ago". Null when there is
  /// no such weight.
  static WeightChange? changeOver(List<WeightEntry> entries, int days) {
    final sorted = _sorted(entries);
    if (sorted.length < 2) return null;
    final latest = sorted.last;
    final target = latest.date.addDays(-days);
    final oldest = target.addDays(-math.max(3, days ~/ 2));
    WeightEntry? from;
    for (final e in sorted) {
      if (e.date.isAfter(target)) break;
      if (!e.date.isBefore(oldest)) from = e;
    }
    return from == null ? null : WeightChange(from: from, to: latest);
  }

  /// From the first weight ever logged to the latest.
  static WeightChange? sinceStart(List<WeightEntry> entries) {
    final sorted = _sorted(entries);
    return sorted.length < 2
        ? null
        : WeightChange(from: sorted.first, to: sorted.last);
  }

  /// More than [sharpChangeShare] up or down over [sharpChangeDays] days.
  static bool sharpChange(List<WeightEntry> entries) {
    final change = changeOver(entries, sharpChangeDays);
    return change != null && change.share.abs() > sharpChangeShare;
  }

  static GoalProgress? goal(List<WeightEntry> entries, double? goalKg) {
    final sorted = _sorted(entries);
    if (goalKg == null || sorted.isEmpty) return null;
    return GoalProgress(
      startKg: sorted.first.kg,
      currentKg: sorted.last.kg,
      goalKg: goalKg,
    );
  }

  /// Average weight per phase for the last [samePhaseCycles] finished
  /// cycles that have any weight logged, oldest first. Phases use the same
  /// rules as the other patterns ([HistoricalPhases]).
  static List<CyclePhaseWeights> samePhase({
    required List<Cycle> cycles,
    required List<WeightEntry> entries,
    required int typicalPeriodLength,
  }) {
    final sorted = [...cycles]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final phases = HistoricalPhases(sorted, typicalPeriodLength);
    final starts = [for (final w in phases.windows) w.start];
    final sums = <int, Map<CyclePhase, List<double>>>{};
    for (final e in entries) {
      final at = phases.at(e.date);
      if (at == null) continue;
      sums
          .putIfAbsent(at.cycle, () => {})
          .putIfAbsent(at.phase, () => [])
          .add(e.kg);
    }
    final indexes = sums.keys.toList()..sort();
    final recent = indexes.length <= samePhaseCycles
        ? indexes
        : indexes.sublist(indexes.length - samePhaseCycles);
    return [
      for (final i in recent)
        CyclePhaseWeights(
          cycleStart: starts[i],
          averages: {
            for (final MapEntry(:key, value: list) in sums[i]!.entries)
              key: list.reduce((a, b) => a + b) / list.length,
          },
        ),
    ];
  }

  static List<WeightEntry> _sorted(List<WeightEntry> entries) =>
      [...entries]..sort((a, b) => a.date.compareTo(b.date));
}

/// Where weights are kept: at most one per day.
abstract interface class WeightRepository {
  /// Every weight, oldest first.
  Stream<List<WeightEntry>> watchAll();

  Future<List<WeightEntry>> getAll();

  /// Adds or replaces the weight for [entry]'s day.
  Future<void> save(WeightEntry entry);

  Future<void> deleteDay(LocalDate date);
}
