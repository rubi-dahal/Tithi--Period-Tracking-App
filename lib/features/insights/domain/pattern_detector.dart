import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/baseline_predictor.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

/// The result of one pattern check: either a finding with how sure it is
/// and how much data it rests on, or how much more data it needs. A
/// pattern is never shown without enough data.
@immutable
sealed class InsightResult<T> {
  const InsightResult();
}

final class Ready<T> extends InsightResult<T> {
  const Ready(this.value, {required this.confidence, required this.basedOn});

  final T value;
  final Confidence confidence;

  /// Cycles (or logged days, for mood and energy) the finding rests on.
  final int basedOn;
}

final class NeedsMoreData<T> extends InsightResult<T> {
  const NeedsMoreData({required this.have, required this.need});

  final int have;
  final int need;
}

/// Cycle and period lengths over the recent measured cycles.
@immutable
class CycleStatsInsight {
  const CycleStatsInsight({
    required this.averageLength,
    required this.shortest,
    required this.longest,
    required this.averagePeriodLength,
  });

  final int averageLength;
  final int shortest;
  final int longest;

  /// Null with fewer than [PatternDetector.minCycles] finished periods.
  final int? averagePeriodLength;

  int get variation => longest - shortest;

  /// Cycles that vary by [BaselinePredictor.irregularVariationDays] or more.
  bool get irregular => variation >= BaselinePredictor.irregularVariationDays;
}

/// A symptom that mostly shows up in one phase.
@immutable
class SymptomTiming {
  const SymptomTiming({
    required this.type,
    required this.phase,
    required this.cyclesInPhase,
    required this.cyclesWithSymptom,
    required this.confidence,
  });

  final SymptomType type;
  final CyclePhase phase;

  /// Cycles in which the symptom was logged in [phase].
  final int cyclesInPhase;

  /// Cycles in which the symptom was logged at all.
  final int cyclesWithSymptom;
  final Confidence confidence;
}

/// Average mood or energy (1–5) per phase.
@immutable
class PhaseAverages {
  const PhaseAverages(this.averages);

  /// Only phases with at least [PatternDetector.minLogsPerPhase] logs.
  final Map<CyclePhase, double> averages;

  /// The lowest and highest phases, or null when the difference is under
  /// [PatternDetector.meaningfulDifference] (fairly steady).
  CyclePhase? get lowest => _spread ? _byValue.first.key : null;
  CyclePhase? get highest => _spread ? _byValue.last.key : null;

  List<MapEntry<CyclePhase, double>> get _byValue =>
      averages.entries.toList()..sort((a, b) => a.value.compareTo(b.value));

  bool get _spread =>
      averages.length >= 2 &&
      _byValue.last.value - _byValue.first.value >=
          PatternDetector.meaningfulDifference;
}

/// How weight in the week before a period compares with the days after it,
/// cycle by cycle.
@immutable
class WeightPattern {
  const WeightPattern({
    required this.compared,
    required this.higherBefore,
    required this.averageDifferenceKg,
  });

  /// Cycles with weights both before and after the period.
  final int compared;

  /// Of those, cycles where the week before was at least
  /// [PatternDetector.weightRiseKg] higher.
  final int higherBefore;

  /// Before minus after, averaged over [compared] cycles.
  final double averageDifferenceKg;

  /// "Your weight usually rises a little before your period."
  bool get risesBeforePeriod =>
      higherBefore / compared >= PatternDetector.weightRiseShare &&
      averageDifferenceKg >= PatternDetector.weightRiseKg;
}

/// Everything the Insights screen shows (apart from the PMS check, which
/// has its own analyzer).
@immutable
class PatternReport {
  const PatternReport({
    required this.cycleStats,
    required this.symptomTimings,
    required this.mood,
    required this.energy,
  });

  final InsightResult<CycleStatsInsight> cycleStats;

  /// Ready with an empty list when there is enough history but no symptom
  /// clearly follows the cycle.
  final InsightResult<List<SymptomTiming>> symptomTimings;
  final InsightResult<PhaseAverages> mood;
  final InsightResult<PhaseAverages> energy;
}

/// Rule-based pattern detection over the user's own history. Every check
/// has a minimum amount of data and a confidence level; the thresholds are
/// constants so the tests can pin them down.
abstract final class PatternDetector {
  /// Measured cycles needed for cycle statistics and symptom timing.
  static const int minCycles = 3;

  /// Most recent cycles used for statistics.
  static const int recentCycles = 12;

  /// Cycles a symptom must appear in before its timing is reported.
  static const int minSymptomCycles = 3;

  /// Share of those cycles in which it appeared in the same phase.
  static const double symptomPhaseShare = 0.6;

  /// Logged days needed for mood or energy by phase, from at least
  /// [minMoodCycles] cycles, with [minLogsPerPhase] in at least 2 phases.
  static const int minMoodLogs = 12;
  static const int minMoodCycles = 2;
  static const int minLogsPerPhase = 3;

  /// Difference (on the 1–5 scale) between phases worth pointing out.
  static const double meaningfulDifference = 0.5;

  /// Only finished cycles of a plausible length are used for timing.
  static const int minTimingCycle = 17;
  static const int maxTimingCycle = 90;

  static PatternReport analyze({
    required List<Cycle> cycles,
    required List<CycleSample> samples,
    required List<DayLog> dayLogs,
    required List<SymptomLog> symptomLogs,
    required List<SymptomType> symptomTypes,
    required int typicalPeriodLength,
  }) {
    final sorted = [...cycles]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final phases = HistoricalPhases(sorted, typicalPeriodLength);
    return PatternReport(
      cycleStats: _cycleStats(sorted, samples),
      symptomTimings: _symptomTimings(phases, symptomLogs, symptomTypes),
      mood: _phaseAverages(phases, dayLogs, (l) => l.mood),
      energy: _phaseAverages(phases, dayLogs, (l) => l.energy),
    );
  }

  /// Finished cycles with weights both before the period and after it
  /// needed before saying anything about weight.
  static const int minWeightCycles = 3;

  /// Difference (kg) between the week before a period and the days after
  /// it that counts as "a little higher".
  static const double weightRiseKg = 0.3;

  /// Share of compared cycles that must show the rise.
  static const double weightRiseShare = 0.6;

  /// Compares, cycle by cycle, the average weight in the 7 days before each
  /// period with the average from the end of the period to ovulation.
  static InsightResult<WeightPattern> weightPattern({
    required List<Cycle> cycles,
    required Map<LocalDate, double> weightsKg,
    required int typicalPeriodLength,
  }) {
    final sorted = [...cycles]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final phases = HistoricalPhases(sorted, typicalPeriodLength);
    final differences = <double>[];
    for (final w in phases.windows) {
      double? mean(LocalDate from, LocalDate to) {
        final values = [
          for (var d = from; !d.isAfter(to); d = d.addDays(1)) ?weightsKg[d],
        ];
        return values.isEmpty
            ? null
            : values.reduce((a, b) => a + b) / values.length;
      }

      final before = mean(w.end.addDays(-6), w.end);
      final after = mean(w.start.addDays(w.periodLength), w.ovulation);
      if (before != null && after != null) differences.add(before - after);
    }
    if (differences.length < minWeightCycles) {
      return NeedsMoreData(have: differences.length, need: minWeightCycles);
    }
    return Ready(
      WeightPattern(
        compared: differences.length,
        higherBefore: differences.where((d) => d >= weightRiseKg).length,
        averageDifferenceKg:
            differences.reduce((a, b) => a + b) / differences.length,
      ),
      confidence: _byCount(differences.length, medium: 4, high: 6),
      basedOn: differences.length,
    );
  }

  static Confidence _byCount(int n, {required int medium, required int high}) =>
      n >= high
      ? Confidence.high
      : n >= medium
      ? Confidence.medium
      : Confidence.low;

  static InsightResult<CycleStatsInsight> _cycleStats(
    List<Cycle> sorted,
    List<CycleSample> samples,
  ) {
    final used = [
      for (final s in samples)
        if (s.isUsed) s.lengthDays,
    ];
    if (used.length < minCycles) {
      return NeedsMoreData(have: used.length, need: minCycles);
    }
    final recent = used.length <= recentCycles
        ? used
        : used.sublist(used.length - recentCycles);
    final periods = [for (final c in sorted) ?c.periodLength];
    final recentPeriods = periods.length <= recentCycles
        ? periods
        : periods.sublist(periods.length - recentCycles);
    return Ready(
      CycleStatsInsight(
        averageLength: (recent.reduce((a, b) => a + b) / recent.length).round(),
        shortest: recent.reduce(math.min),
        longest: recent.reduce(math.max),
        averagePeriodLength: recentPeriods.length >= minCycles
            ? (recentPeriods.reduce((a, b) => a + b) / recentPeriods.length)
                  .round()
            : null,
      ),
      confidence: _byCount(recent.length, medium: 4, high: 6),
      basedOn: recent.length,
    );
  }

  static InsightResult<List<SymptomTiming>> _symptomTimings(
    HistoricalPhases phases,
    List<SymptomLog> logs,
    List<SymptomType> types,
  ) {
    if (phases.cycleCount < minCycles) {
      return NeedsMoreData(have: phases.cycleCount, need: minCycles);
    }
    // symptom -> cycle index -> phases it was logged in.
    final seen = <int, Map<int, Set<CyclePhase>>>{};
    for (final log in logs) {
      final at = phases.at(log.date);
      if (at == null) continue;
      seen
          .putIfAbsent(log.symptomTypeId, () => {})
          .putIfAbsent(at.cycle, () => {})
          .add(at.phase);
    }
    final byId = {for (final t in types) t.id: t};
    final timings = <SymptomTiming>[];
    for (final MapEntry(key: id, value: cycles) in seen.entries) {
      final type = byId[id];
      if (type == null || cycles.length < minSymptomCycles) continue;
      final perPhase = <CyclePhase, int>{};
      for (final inCycle in cycles.values) {
        for (final p in inCycle) {
          perPhase[p] = (perPhase[p] ?? 0) + 1;
        }
      }
      final best = perPhase.entries.reduce((a, b) => b.value > a.value ? b : a);
      // The phase must stand out: present in most of the cycles, and more
      // often than any other phase.
      final tied = perPhase.values.where((v) => v == best.value).length > 1;
      if (tied || best.value / cycles.length < symptomPhaseShare) continue;
      timings.add(
        SymptomTiming(
          type: type,
          phase: best.key,
          cyclesInPhase: best.value,
          cyclesWithSymptom: cycles.length,
          confidence: _byCount(cycles.length, medium: 4, high: 6),
        ),
      );
    }
    timings.sort((a, b) {
      final share = (b.cyclesInPhase / b.cyclesWithSymptom).compareTo(
        a.cyclesInPhase / a.cyclesWithSymptom,
      );
      return share != 0
          ? share
          : b.cyclesWithSymptom.compareTo(a.cyclesWithSymptom);
    });
    return Ready(
      timings,
      confidence: _byCount(phases.cycleCount, medium: 4, high: 6),
      basedOn: phases.cycleCount,
    );
  }

  static InsightResult<PhaseAverages> _phaseAverages(
    HistoricalPhases phases,
    List<DayLog> logs,
    int? Function(DayLog) value,
  ) {
    final values = <CyclePhase, List<int>>{};
    final cyclesSeen = <int>{};
    var count = 0;
    for (final log in logs) {
      final v = value(log);
      final at = phases.at(log.date);
      if (v == null || at == null) continue;
      values.putIfAbsent(at.phase, () => []).add(v);
      cyclesSeen.add(at.cycle);
      count++;
    }
    final covered = {
      for (final MapEntry(:key, value: list) in values.entries)
        if (list.length >= minLogsPerPhase)
          key: list.reduce((a, b) => a + b) / list.length,
    };
    if (count < minMoodLogs ||
        cyclesSeen.length < minMoodCycles ||
        covered.length < 2) {
      return NeedsMoreData(
        have: math.min(count, minMoodLogs - 1),
        need: minMoodLogs,
      );
    }
    return Ready(
      PhaseAverages(covered),
      confidence: count >= 40 && cyclesSeen.length >= 3
          ? Confidence.high
          : count >= 20
          ? Confidence.medium
          : Confidence.low,
      basedOn: count,
    );
  }
}

/// Phases of past days, for finished cycles only (their length is known,
/// so ovulation can be placed about 14 days before the next start). Shared
/// with the weight analysis.
class HistoricalPhases {
  /// [sorted] must be oldest first.
  HistoricalPhases(List<Cycle> sorted, int typicalPeriodLength) {
    for (var i = 0; i < sorted.length - 1; i++) {
      final cycle = sorted[i];
      final next = sorted[i + 1].startDate;
      final length = cycle.startDate.daysUntil(next);
      if (cycle.excludeFromStats ||
          length < PatternDetector.minTimingCycle ||
          length > PatternDetector.maxTimingCycle) {
        continue;
      }
      final periodLength = math.min(
        cycle.periodLength ?? typicalPeriodLength,
        length - 1,
      );
      final ovulation = cycle.startDate.addDays(
        math.max(length - CycleEngine.lutealDays, periodLength),
      );
      _cycles.add((
        cycle: cycle,
        end: next.addDays(-1),
        periodLength: periodLength,
        ovulation: ovulation,
      ));
    }
  }

  final _cycles =
      <({Cycle cycle, LocalDate end, int periodLength, LocalDate ovulation})>[];

  int get cycleCount => _cycles.length;

  /// Each finished cycle: its first and last day, its (estimated) ovulation
  /// day and its period length, oldest first.
  List<
    ({LocalDate start, LocalDate end, LocalDate ovulation, int periodLength})
  >
  get windows => [
    for (final c in _cycles)
      (
        start: c.cycle.startDate,
        end: c.end,
        ovulation: c.ovulation,
        periodLength: c.periodLength,
      ),
  ];

  /// The finished cycle (by index) and phase of [date], or null.
  ({int cycle, CyclePhase phase})? at(LocalDate date) {
    for (final (i, c) in _cycles.indexed) {
      if (date.isWithin(c.cycle.startDate, c.end)) {
        return (
          cycle: i,
          phase: CycleEngine.phaseOn(
            date,
            cycle: c.cycle,
            periodLength: c.periodLength,
            estimatedOvulation: c.ovulation,
          ),
        );
      }
    }
    return null;
  }
}
