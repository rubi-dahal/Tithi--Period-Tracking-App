import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

/// "Headaches tend to start about 2 days before your period."
@immutable
class SymptomLead {
  const SymptomLead({
    required this.type,
    required this.daysBefore,
    required this.cyclesWith,
    required this.cyclesAnalyzed,
    required this.lift,
    required this.confidence,
  });

  final SymptomType type;

  /// Typical (median) number of days before the period it starts.
  final int daysBefore;

  /// Cycles where it started in the 10 days before the period.
  final int cyclesWith;
  final int cyclesAnalyzed;

  /// How many times more often it is logged in those 10 days than on other
  /// days of the cycle.
  final double lift;
  final Confidence confidence;
}

/// Pairs of daily logs that are checked for a link.
enum FactorPair {
  /// Sleep logged for a day (the night before) and that day's mood.
  sleepMood,

  /// Sleep and energy on the same day.
  sleepEnergy,

  /// Stress and mood on the same day.
  stressMood,
}

/// A link between two things the user logs. Never presented as cause.
@immutable
class FactorLink {
  const FactorLink({
    required this.pair,
    required this.r,
    required this.days,
    required this.confidence,
  });

  final FactorPair pair;

  /// Pearson correlation, −1 to 1. Positive: they rise together.
  final double r;

  /// Days with both values logged.
  final int days;
  final Confidence confidence;

  bool get positive => r > 0;

  /// |r| of 0.5 or more.
  bool get strong => r.abs() >= 0.5;
}

/// Layer D: lagged and conditional-frequency patterns on the user's own
/// logs, each with minimum-data rules and a confidence level.
abstract final class CorrelationEngine {
  /// Days before the next period that are searched for a symptom's start.
  static const int leadWindow = 10;
  static const int minCycles = 3;
  static const double minShare = 0.6;
  static const double minLift = 2;

  /// The start days may differ between cycles by at most this much
  /// (interquartile range).
  static const int maxLeadSpread = 3;

  /// Logged days needed in the window, and outside it, for a cycle to count.
  static const int minWindowLogs = 3;
  static const int minOutsideLogs = 5;
  static const int recentCycles = 12;

  static const int minPairedDays = 14;
  static const double minAbsR = 0.3;

  /// Two-sided 5% significance with the Fisher z test.
  static const double zCritical = 1.96;

  /// When symptoms tend to start relative to the period, over finished
  /// cycles of 17–90 days. A day counts as "logged" when it has any day log
  /// or symptom log.
  static InsightResult<List<SymptomLead>> symptomLeads({
    required List<Cycle> cycles,
    required List<DayLog> dayLogs,
    required List<SymptomLog> symptomLogs,
    required List<SymptomType> types,
  }) {
    final sorted = [...cycles]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final logged = <LocalDate>{
      for (final l in dayLogs)
        if (!l.isEmpty) l.date,
      for (final s in symptomLogs) s.date,
    };
    final bySymptom = <int, Set<LocalDate>>{};
    for (final s in symptomLogs) {
      bySymptom.putIfAbsent(s.symptomTypeId, () => {}).add(s.date);
    }

    final windows =
        <({LocalDate start, LocalDate windowStart, LocalDate next})>[];
    for (var i = 0; i < sorted.length - 1; i++) {
      final c = sorted[i];
      final next = sorted[i + 1].startDate;
      final length = c.startDate.daysUntil(next);
      if (c.excludeFromStats ||
          length < PatternDetector.minTimingCycle ||
          length > PatternDetector.maxTimingCycle) {
        continue;
      }
      final windowStart = next.addDays(-leadWindow);
      var inWindow = 0;
      var outside = 0;
      for (var d = c.startDate; d.isBefore(next); d = d.addDays(1)) {
        if (!logged.contains(d)) continue;
        if (d.isBefore(windowStart)) {
          outside++;
        } else {
          inWindow++;
        }
      }
      if (inWindow >= minWindowLogs && outside >= minOutsideLogs) {
        windows.add((start: c.startDate, windowStart: windowStart, next: next));
      }
    }
    final analyzed = windows.length <= recentCycles
        ? windows
        : windows.sublist(windows.length - recentCycles);
    if (analyzed.length < minCycles) {
      return NeedsMoreData(have: analyzed.length, need: minCycles);
    }

    final byId = {for (final t in types) t.id: t};
    final leads = <SymptomLead>[];
    for (final MapEntry(key: id, value: dates) in bySymptom.entries) {
      final type = byId[id];
      if (type == null) continue;
      final onsets = <int>[];
      var windowDays = 0, windowHits = 0, outsideDays = 0, outsideHits = 0;
      for (final w in analyzed) {
        int? onset;
        for (var d = w.start; d.isBefore(w.next); d = d.addDays(1)) {
          if (!logged.contains(d)) continue;
          final hit = dates.contains(d);
          if (d.isBefore(w.windowStart)) {
            outsideDays++;
            if (hit) outsideHits++;
          } else {
            windowDays++;
            if (hit) {
              windowHits++;
              onset ??= d.daysUntil(w.next);
            }
          }
        }
        if (onset != null) onsets.add(onset);
      }
      if (onsets.length < minCycles ||
          onsets.length / analyzed.length < minShare) {
        continue;
      }
      final windowRate = windowHits / windowDays;
      final outsideRate = outsideHits / outsideDays;
      final lift = outsideRate == 0
          ? double.infinity
          : windowRate / outsideRate;
      if (lift < minLift) continue;
      final sortedOnsets = [...onsets]..sort();
      final q1 = _quantile(sortedOnsets, 0.25);
      final q3 = _quantile(sortedOnsets, 0.75);
      if (q3 - q1 > maxLeadSpread) continue;
      leads.add(
        SymptomLead(
          type: type,
          daysBefore: _quantile(sortedOnsets, 0.5).round(),
          cyclesWith: onsets.length,
          cyclesAnalyzed: analyzed.length,
          lift: lift,
          confidence: onsets.length >= 6
              ? Confidence.high
              : onsets.length >= 4
              ? Confidence.medium
              : Confidence.low,
        ),
      );
    }
    leads.sort((a, b) {
      final c = (b.cyclesWith / b.cyclesAnalyzed).compareTo(
        a.cyclesWith / a.cyclesAnalyzed,
      );
      return c != 0 ? c : a.daysBefore.compareTo(b.daysBefore);
    });
    return Ready(
      leads,
      confidence: analyzed.length >= 6
          ? Confidence.high
          : analyzed.length >= 4
          ? Confidence.medium
          : Confidence.low,
      basedOn: analyzed.length,
    );
  }

  /// Links between sleep, stress, mood and energy on the same day.
  static InsightResult<List<FactorLink>> factorLinks(List<DayLog> dayLogs) {
    final links = <FactorLink>[];
    var mostPairs = 0;
    for (final pair in FactorPair.values) {
      final xs = <double>[];
      final ys = <double>[];
      for (final l in dayLogs) {
        final (x, y) = switch (pair) {
          FactorPair.sleepMood => (l.sleepHours, l.mood?.toDouble()),
          FactorPair.sleepEnergy => (l.sleepHours, l.energy?.toDouble()),
          FactorPair.stressMood => (l.stress?.toDouble(), l.mood?.toDouble()),
        };
        if (x != null && y != null) {
          xs.add(x);
          ys.add(y);
        }
      }
      mostPairs = math.max(mostPairs, xs.length);
      if (xs.length < minPairedDays) continue;
      final r = pearson(xs, ys);
      if (r == null || r.abs() < minAbsR) continue;
      final z = _atanh(r) * math.sqrt(xs.length - 3);
      if (z.abs() < zCritical) continue;
      links.add(
        FactorLink(
          pair: pair,
          r: r,
          days: xs.length,
          confidence: xs.length >= 60 && r.abs() >= 0.4
              ? Confidence.high
              : xs.length >= 30
              ? Confidence.medium
              : Confidence.low,
        ),
      );
    }
    if (mostPairs < minPairedDays) {
      return NeedsMoreData(have: mostPairs, need: minPairedDays);
    }
    links.sort((a, b) => b.r.abs().compareTo(a.r.abs()));
    return Ready(
      links,
      confidence: mostPairs >= 60
          ? Confidence.high
          : mostPairs >= 30
          ? Confidence.medium
          : Confidence.low,
      basedOn: mostPairs,
    );
  }

  /// Null when either side never changes.
  static double? pearson(List<double> xs, List<double> ys) {
    final n = xs.length;
    final mx = xs.reduce((a, b) => a + b) / n;
    final my = ys.reduce((a, b) => a + b) / n;
    var sxy = 0.0, sxx = 0.0, syy = 0.0;
    for (var i = 0; i < n; i++) {
      final dx = xs[i] - mx;
      final dy = ys[i] - my;
      sxy += dx * dy;
      sxx += dx * dx;
      syy += dy * dy;
    }
    if (sxx == 0 || syy == 0) return null;
    return sxy / math.sqrt(sxx * syy);
  }

  static double _atanh(double r) {
    final c = r.clamp(-0.999999, 0.999999);
    return 0.5 * math.log((1 + c) / (1 - c));
  }

  static double _quantile(List<int> sorted, double p) {
    final pos = (sorted.length - 1) * p;
    final lo = pos.floor();
    final hi = pos.ceil();
    return sorted[lo] + (sorted[hi] - sorted[lo]) * (pos - lo);
  }
}
