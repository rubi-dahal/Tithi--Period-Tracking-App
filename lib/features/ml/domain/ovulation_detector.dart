import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';

/// Estimates ovulation days from logged fertility signs, at most one per
/// cycle. Used as a signal by the personal model (Layer B). It is never
/// shown as a fact, and is not a method of contraception.
///
/// * **Ovulation (LH) test:** the first "peak" in the cycle, or else the
///   first "positive", means ovulation is likely the next day.
/// * **Basal body temperature (the "3 over 6" rule):** three readings on
///   consecutive days all above the highest of the 6 readings before them,
///   the third at least 0.2 °C above it. Ovulation is placed on the day
///   before the first high reading.
///
/// When both are logged, the ovulation test wins, because it is known
/// earlier.
abstract final class OvulationDetector {
  static const double bbtRiseCelsius = 0.2;
  static const int bbtLowReadings = 6;

  /// The 6 low readings must fall within this many days before the rise.
  static const int bbtLowSpanDays = 10;

  /// Period starts in any order; logs for any days.
  static List<LocalDate> detect(
    List<LocalDate> periodStarts,
    List<DayLog> logs,
  ) {
    if (periodStarts.isEmpty) return const [];
    final starts = [...periodStarts]..sort();
    final sortedLogs = [...logs]..sort((a, b) => a.date.compareTo(b.date));
    final out = <LocalDate>[];
    for (var i = 0; i < starts.length; i++) {
      final from = starts[i];
      final next = i + 1 < starts.length ? starts[i + 1] : null;
      final inCycle = [
        for (final l in sortedLogs)
          if (!l.date.isBefore(from) && (next == null || l.date.isBefore(next)))
            l,
      ];
      final found = fromLh(inCycle) ?? fromBbt(inCycle);
      if (found != null && (next == null || found.isBefore(next))) {
        out.add(found);
      }
    }
    return out;
  }

  /// Logs of one cycle, sorted by date.
  static LocalDate? fromLh(List<DayLog> cycleLogs) {
    LocalDate? positive;
    for (final l in cycleLogs) {
      if (l.ovulationTest == OvulationTestResult.peak) {
        return l.date.addDays(1);
      }
      if (l.ovulationTest == OvulationTestResult.positive) {
        positive ??= l.date;
      }
    }
    return positive?.addDays(1);
  }

  /// Logs of one cycle, sorted by date.
  static LocalDate? fromBbt(List<DayLog> cycleLogs) {
    final temps = [
      for (final l in cycleLogs)
        if (l.bbtCelsius != null) (date: l.date, t: l.bbtCelsius!),
    ];
    for (var i = bbtLowReadings; i + 2 < temps.length; i++) {
      final first = temps[i];
      if (temps[i + 1].date != first.date.addDays(1) ||
          temps[i + 2].date != first.date.addDays(2)) {
        continue;
      }
      final low = temps.sublist(i - bbtLowReadings, i);
      if (low.first.date.daysUntil(first.date) > bbtLowSpanDays) continue;
      final cover = low.map((r) => r.t).reduce((a, b) => a > b ? a : b);
      final highs = [first.t, temps[i + 1].t, temps[i + 2].t];
      // Small epsilon: 36.6 - 36.4 is 0.19999… in binary floating point.
      if (highs.every((t) => t > cover) &&
          highs.last - cover >= bbtRiseCelsius - 1e-9) {
        return first.date.addDays(-1);
      }
    }
    return null;
  }
}
