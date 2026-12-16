import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';

/// What an unusual value was measured on.
enum AnomalyMetric {
  /// The most recent finished cycle's length, in days (longer or shorter).
  cycleLength,

  /// The most recent finished period's length, in days (longer only).
  periodLength,

  /// Heavy or very heavy days in the most recent period (more only).
  heavyDays,
}

/// One value that is unusual **for this user**, compared with their own
/// history. Informational, never a diagnosis.
@immutable
class Anomaly {
  const Anomaly({
    required this.metric,
    required this.value,
    required this.usualLow,
    required this.usualHigh,
    required this.basedOn,
    required this.confidence,
    required this.higher,
    required this.periodStart,
  });

  final AnomalyMetric metric;
  final int value;

  /// The middle half of the user's own values (quartiles, rounded).
  final int usualLow;
  final int usualHigh;

  /// How many earlier values it was compared with.
  final int basedOn;
  final Confidence confidence;

  /// Above the usual range (false: below).
  final bool higher;

  /// Start of the cycle or period the value belongs to.
  final LocalDate periodStart;

  @override
  bool operator ==(Object other) =>
      other is Anomaly &&
      other.metric == metric &&
      other.value == value &&
      other.usualLow == usualLow &&
      other.usualHigh == usualHigh &&
      other.basedOn == basedOn &&
      other.confidence == confidence &&
      other.higher == higher &&
      other.periodStart == periodStart;

  @override
  int get hashCode => Object.hash(
    metric,
    value,
    usualLow,
    usualHigh,
    basedOn,
    confidence,
    higher,
    periodStart,
  );
}

/// Layer C: flags the latest cycle or period when it falls outside the
/// user's own usual range. Statistical thresholds only:
///
/// * At least [minHistory] earlier values; only the last [maxHistory] count.
/// * Tukey fences: outside Q1 − 1.5 × IQR … Q3 + 1.5 × IQR, with a floor
///   on the IQR so a very steady history doesn't flag a 1-day change.
/// * The value must also be at least a minimum number of days from the
///   median (5 for cycle length, 2 for period length and heavy days), so
///   only differences a person would notice are reported.
/// * Robust z-score (distance from the median in MADs) of 3 or more for
///   high confidence, together with 12+ values.
abstract final class AnomalyDetector {
  static const int minHistory = 6;
  static const int maxHistory = 12;
  static const double fence = 1.5;

  static const Map<AnomalyMetric, double> minIqr = {
    AnomalyMetric.cycleLength: 2,
    AnomalyMetric.periodLength: 1,
    AnomalyMetric.heavyDays: 1,
  };
  static const Map<AnomalyMetric, int> minDeviation = {
    AnomalyMetric.cycleLength: 5,
    AnomalyMetric.periodLength: 2,
    AnomalyMetric.heavyDays: 2,
  };

  /// Looks at the latest finished cycle and period.
  static InsightResult<List<Anomaly>> detect({
    required List<CycleSample> samples,
    required List<Cycle> cycles,
    required List<DayLog> dayLogs,
  }) {
    final used = [
      for (final s in samples)
        if (s.isUsed) s,
    ];
    final ended = [
      for (final c in [
        ...cycles,
      ]..sort((a, b) => a.startDate.compareTo(b.startDate)))
        if (c.periodEndDate != null && !c.excludeFromStats) c,
    ];
    final have = math.max(used.length, ended.length) - 1;
    if (have < minHistory) {
      return NeedsMoreData(have: math.max(have, 0), need: minHistory);
    }

    final found = <Anomaly>[];
    if (used.length > minHistory) {
      final a = check(AnomalyMetric.cycleLength, [
        for (final s in used) s.lengthDays,
      ], periodStart: used.last.start);
      if (a != null) found.add(a);
    }
    if (ended.length > minHistory) {
      final p = check(AnomalyMetric.periodLength, [
        for (final c in ended) c.periodLength!,
      ], periodStart: ended.last.startDate);
      if (p != null) found.add(p);

      final flow = {for (final l in dayLogs) l.date: l.flow};
      final heavy = [
        for (final c in ended)
          [
            for (
              var d = c.startDate;
              !d.isAfter(c.periodEndDate!);
              d = d.addDays(1)
            )
              if (flow[d] == FlowLevel.heavy || flow[d] == FlowLevel.veryHeavy)
                d,
          ].length,
      ];
      // Only when flow was actually logged for those periods.
      final loggedFlow = ended
          .where(
            (c) =>
                flow.keys.any((d) => d.isWithin(c.startDate, c.periodEndDate!)),
          )
          .length;
      if (loggedFlow == ended.length) {
        final h = check(
          AnomalyMetric.heavyDays,
          heavy,
          periodStart: ended.last.startDate,
        );
        if (h != null) found.add(h);
      }
    }
    return Ready(
      found,
      confidence: have >= maxHistory
          ? Confidence.high
          : have >= 8
          ? Confidence.medium
          : Confidence.low,
      basedOn: math.min(have, maxHistory),
    );
  }

  /// Checks the last of [values] against the ones before it. Null when it
  /// is within the usual range, or there is too little history.
  static Anomaly? check(
    AnomalyMetric metric,
    List<int> values, {
    required LocalDate periodStart,
  }) {
    if (values.length <= minHistory) return null;
    final latest = values.last;
    final before = values.sublist(0, values.length - 1);
    final history = before.length <= maxHistory
        ? before
        : before.sublist(before.length - maxHistory);
    final sorted = [...history]..sort();
    final q1 = percentile(sorted, 0.25);
    final q3 = percentile(sorted, 0.75);
    final median = percentile(sorted, 0.5);
    final iqr = math.max(q3 - q1, minIqr[metric]!);
    final upper = q3 + fence * iqr;
    final lower = q1 - fence * iqr;
    final higher = latest > upper;
    final lowerOut = latest < lower;
    if (!higher && !(lowerOut && metric == AnomalyMetric.cycleLength)) {
      return null;
    }
    if ((latest - median).abs() < minDeviation[metric]!) return null;

    final deviations = [for (final v in history) (v - median).abs()]..sort();
    final mad = math.max(percentile(deviations, 0.5), minIqr[metric]! / 2);
    final z = (latest - median).abs() / (1.4826 * mad);
    final n = history.length;
    return Anomaly(
      metric: metric,
      value: latest,
      usualLow: q1.round(),
      usualHigh: q3.round(),
      basedOn: n,
      confidence: n >= maxHistory && z >= 3
          ? Confidence.high
          : n >= 8
          ? Confidence.medium
          : Confidence.low,
      higher: higher,
      periodStart: periodStart,
    );
  }

  /// Linear-interpolation percentile of sorted values (p from 0 to 1).
  static double percentile(List<num> sorted, double p) {
    if (sorted.isEmpty) throw ArgumentError('percentile of nothing');
    final pos = (sorted.length - 1) * p;
    final lo = pos.floor();
    final hi = pos.ceil();
    return sorted[lo] + (sorted[hi] - sorted[lo]) * (pos - lo);
  }
}
