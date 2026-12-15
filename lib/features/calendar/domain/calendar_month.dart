import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';

/// How one calendar cell is drawn.
@immutable
class CalendarDay {
  const CalendarDay({
    required this.date,
    required this.inMonth,
    this.isToday = false,
    this.isPeriod = false,
    this.isPredictedPeriod = false,
    this.isFertile = false,
    this.hasLog = false,
    this.isFuture = false,
  });

  final LocalDate date;

  /// False for the leading/trailing days of neighbouring months.
  final bool inMonth;
  final bool isToday;

  /// A logged (actual) period day.
  final bool isPeriod;

  /// A future day in the predicted next period.
  final bool isPredictedPeriod;

  /// Inside the estimated fertile window (and not a period day).
  final bool isFertile;
  final bool hasLog;

  /// After today: shown, but not open for logging.
  final bool isFuture;
}

/// Builds the 6 × 7 grid (weeks start on Monday) for the month containing
/// [month], marking period, predicted, fertile, today and logged days.
abstract final class CalendarMonth {
  static LocalDate firstOfMonth(LocalDate d) => LocalDate(d.year, d.month, 1);

  static LocalDate gridStart(LocalDate month) {
    final first = firstOfMonth(month);
    return first.addDays(-(first.weekday - DateTime.monday));
  }

  static List<CalendarDay> build({
    required LocalDate month,
    required LocalDate today,
    required List<Cycle> cycles,
    required List<DayLog> logs,
    required int periodLength,
    CycleSnapshot? snapshot,
  }) {
    final first = firstOfMonth(month);
    final start = gridStart(month);

    final periodDays = <LocalDate>{};
    for (final c in cycles) {
      final end =
          c.periodEndDate ?? _min(c.startDate.addDays(periodLength - 1), today);
      for (var d = c.startDate; !d.isAfter(end); d = d.addDays(1)) {
        periodDays.add(d);
      }
    }
    final logged = <LocalDate>{};
    for (final l in logs) {
      logged.add(l.date);
      if (l.isBleeding) periodDays.add(l.date);
    }

    final predicted = <LocalDate>{};
    final next = snapshot?.nextPeriod;
    if (next != null) {
      final last = next.expected.addDays(periodLength - 1);
      for (var d = next.range.start; !d.isAfter(last); d = d.addDays(1)) {
        if (d.isAfter(today)) predicted.add(d);
      }
    }
    final fertile = snapshot?.fertileWindow?.window;

    return [
      for (var i = 0; i < 42; i++)
        () {
          final d = start.addDays(i);
          final isPeriod = periodDays.contains(d);
          return CalendarDay(
            date: d,
            inMonth: d.month == first.month && d.year == first.year,
            isToday: d == today,
            isPeriod: isPeriod,
            isPredictedPeriod: !isPeriod && predicted.contains(d),
            isFertile: !isPeriod && (fertile?.contains(d) ?? false),
            hasLog: logged.contains(d),
            isFuture: d.isAfter(today),
          );
        }(),
    ];
  }

  static LocalDate _min(LocalDate a, LocalDate b) => a.isBefore(b) ? a : b;
}
