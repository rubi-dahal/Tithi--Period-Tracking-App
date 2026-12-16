import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/planner/domain/phase_forecast.dart';

/// Parts of the cycle the forecast distinguishes. The last 5 days of the
/// luteal phase are separate, because that is where premenstrual changes
/// usually show.
enum CycleBin { menstrual, follicular, ovulatory, luteal, premenstrual }

enum ForecastMetric { mood, energy }

/// How a forecast day compares with the user's own average.
enum DayOutlook { good, usual, low }

@immutable
class ForecastedDay {
  const ForecastedDay({
    required this.date,
    required this.bin,
    required this.value,
    required this.outlook,
  });

  final LocalDate date;
  final CycleBin bin;

  /// Predicted level on the 1–5 scale.
  final double value;
  final DayOutlook outlook;
}

@immutable
class MoodForecast {
  const MoodForecast({
    required this.metric,
    required this.days,
    required this.average,
    required this.logs,
    required this.cycles,
    required this.improvement,
  });

  final ForecastMetric metric;
  final List<ForecastedDay> days;

  /// The user's own average level.
  final double average;
  final int logs;
  final int cycles;

  /// How much smaller the cross-validated error is than always guessing
  /// the average (0.1 = 10% smaller). Never negative: a forecast that does
  /// not beat the average is not shown.
  final double improvement;

  List<ForecastedDay> get goodDays => [
    for (final d in days)
      if (d.outlook == DayOutlook.good) d,
  ];
  List<ForecastedDay> get lowDays => [
    for (final d in days)
      if (d.outlook == DayOutlook.low) d,
  ];
}

/// Layer E: a phase-aware regression of mood or energy.
///
/// level ≈ personal average + an effect for each part of the cycle, with
/// ridge shrinkage: each effect is pulled toward 0 as if it had [ridge]
/// extra days at the average, so a part of the cycle with few logs cannot
/// swing the forecast.
///
/// **It must beat the simple baseline.** Leave-one-cycle-out: for each
/// finished cycle, fit on the others and predict its days. The forecast is
/// shown only when its error is no larger than always guessing the
/// average. Otherwise the result is "needs more data".
abstract final class MoodForecaster {
  static const double ridge = 3;
  static const int minLogs = 20;
  static const int minCycles = 3;
  static const int horizonDays = 14;
  static const int premenstrualDays = 5;

  /// An effect of at least this much (on the 1–5 scale) marks a good or
  /// low day.
  static const double meaningfulEffect = 0.3;

  static InsightResult<MoodForecast> forecast({
    required ForecastMetric metric,
    required List<Cycle> cycles,
    required List<DayLog> dayLogs,
    required CycleSnapshot snapshot,
    required int typicalPeriodLength,
  }) {
    final points = history(
      metric: metric,
      cycles: cycles,
      dayLogs: dayLogs,
      typicalPeriodLength: typicalPeriodLength,
    );
    final cycleIds = {for (final p in points) p.cycle};
    if (points.length < minLogs || cycleIds.length < minCycles) {
      return NeedsMoreData(
        have: math.min(points.length, minLogs - 1),
        need: minLogs,
      );
    }

    // Leave-one-cycle-out check against the "always the average" baseline.
    var modelError = 0.0;
    var meanError = 0.0;
    for (final held in cycleIds) {
      final train = [
        for (final p in points)
          if (p.cycle != held) p,
      ];
      final test = [
        for (final p in points)
          if (p.cycle == held) p,
      ];
      final fit = _fit(train);
      for (final p in test) {
        modelError += (p.value - fit.predict(p.bin)).abs();
        meanError += (p.value - fit.mean).abs();
      }
    }
    if (meanError == 0 || modelError > meanError) {
      return NeedsMoreData(have: points.length, need: points.length + 10);
    }
    final improvement = 1 - modelError / meanError;

    final fit = _fit(points);
    final upcoming = PhaseForecast.range(
      snapshot,
      snapshot.today.addDays(1),
      horizonDays + premenstrualDays,
    );
    final days = <ForecastedDay>[];
    for (var i = 0; i < horizonDays && i < upcoming.length; i++) {
      final d = upcoming[i];
      if (d == null) continue;
      final nextStartSoon = [
        for (var k = 1; k <= premenstrualDays && i + k < upcoming.length; k++)
          upcoming[i + k],
      ].any((f) => f?.cycleDay == 1);
      final bin = d.phase == CyclePhase.luteal && nextStartSoon
          ? CycleBin.premenstrual
          : _bin(d.phase);
      final effect = fit.effects[bin] ?? 0;
      days.add(
        ForecastedDay(
          date: d.date,
          bin: bin,
          value: (fit.mean + effect).clamp(1, 5).toDouble(),
          outlook: effect >= meaningfulEffect
              ? DayOutlook.good
              : effect <= -meaningfulEffect
              ? DayOutlook.low
              : DayOutlook.usual,
        ),
      );
    }
    if (days.isEmpty) {
      return NeedsMoreData(have: points.length, need: points.length);
    }
    return Ready(
      MoodForecast(
        metric: metric,
        days: days,
        average: fit.mean,
        logs: points.length,
        cycles: cycleIds.length,
        improvement: improvement,
      ),
      confidence:
          points.length >= 60 && cycleIds.length >= 4 && improvement >= 0.1
          ? Confidence.high
          : points.length >= 30
          ? Confidence.medium
          : Confidence.low,
      basedOn: points.length,
    );
  }

  /// Logged values in finished cycles of 17–90 days, with their bin.
  static List<({int cycle, CycleBin bin, int value})> history({
    required ForecastMetric metric,
    required List<Cycle> cycles,
    required List<DayLog> dayLogs,
    required int typicalPeriodLength,
  }) {
    final sorted = [...cycles]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final byDate = {for (final l in dayLogs) l.date: l};
    final out = <({int cycle, CycleBin bin, int value})>[];
    for (var i = 0; i < sorted.length - 1; i++) {
      final c = sorted[i];
      final next = sorted[i + 1].startDate;
      final length = c.startDate.daysUntil(next);
      if (c.excludeFromStats ||
          length < PatternDetector.minTimingCycle ||
          length > PatternDetector.maxTimingCycle) {
        continue;
      }
      final periodLength = math.min(
        c.periodLength ?? typicalPeriodLength,
        length - 1,
      );
      final ovulation = c.startDate.addDays(
        math.max(length - CycleEngine.lutealDays, periodLength),
      );
      for (var d = c.startDate; d.isBefore(next); d = d.addDays(1)) {
        final log = byDate[d];
        final v = switch (metric) {
          ForecastMetric.mood => log?.mood,
          ForecastMetric.energy => log?.energy,
        };
        if (v == null) continue;
        final phase = CycleEngine.phaseOn(
          d,
          cycle: c,
          periodLength: periodLength,
          estimatedOvulation: ovulation,
        );
        final bin =
            phase == CyclePhase.luteal && d.daysUntil(next) <= premenstrualDays
            ? CycleBin.premenstrual
            : _bin(phase);
        out.add((cycle: i, bin: bin, value: v));
      }
    }
    return out;
  }

  static CycleBin _bin(CyclePhase p) => switch (p) {
    CyclePhase.menstrual => CycleBin.menstrual,
    CyclePhase.follicular => CycleBin.follicular,
    CyclePhase.ovulatory => CycleBin.ovulatory,
    CyclePhase.luteal => CycleBin.luteal,
  };

  static _Fit _fit(List<({int cycle, CycleBin bin, int value})> points) {
    var sum = 0.0;
    for (final p in points) {
      sum += p.value;
    }
    final mean = sum / points.length;
    final residual = <CycleBin, double>{};
    final count = <CycleBin, int>{};
    for (final p in points) {
      residual[p.bin] = (residual[p.bin] ?? 0) + (p.value - mean);
      count[p.bin] = (count[p.bin] ?? 0) + 1;
    }
    return _Fit(mean, {
      for (final b in residual.keys) b: residual[b]! / (count[b]! + ridge),
    });
  }
}

class _Fit {
  _Fit(this.mean, this.effects);

  final double mean;
  final Map<CycleBin, double> effects;

  double predict(CycleBin bin) => mean + (effects[bin] ?? 0);
}
