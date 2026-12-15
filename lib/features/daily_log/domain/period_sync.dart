import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';

/// What to change in the period list after a day's flow was logged.
@immutable
sealed class PeriodChange {
  const PeriodChange();
}

final class NoPeriodChange extends PeriodChange {
  const NoPeriodChange();
}

final class StartPeriod extends PeriodChange {
  const StartPeriod(this.date);
  final LocalDate date;
}

final class UpdatePeriod extends PeriodChange {
  const UpdatePeriod(this.cycle);
  final Cycle cycle;
}

final class RemovePeriod extends PeriodChange {
  const RemovePeriod(this.cycle);
  final Cycle cycle;
}

/// Keeps the period list in step with the flow logged day by day, so the
/// user only ever taps a flow level: no separate "start/end period" steps.
///
/// Rules (bleeding = light, medium, heavy or very heavy; spotting is not a
/// period):
/// * Bleeding up to [joinGapDays] days after a period's last bleeding day,
///   within [maxPeriodDays] of its start, extends that period.
/// * Bleeding up to [joinGapDays] days before a period's start moves the
///   start earlier.
/// * Other bleeding starts a new period.
/// * Clearing bleeding on a period's first day moves the start to the next
///   logged bleeding day (or the next day); if it was the only day, the
///   period is removed.
/// * Clearing bleeding on a period's last day moves the end one day earlier.
/// * Clearing a day in the middle changes nothing: one lighter day does not
///   end a period.
abstract final class PeriodSync {
  static const int joinGapDays = 3;
  static const int maxPeriodDays = 15;

  static bool isBleeding(FlowLevel? flow) =>
      flow == FlowLevel.light ||
      flow == FlowLevel.medium ||
      flow == FlowLevel.heavy ||
      flow == FlowLevel.veryHeavy;

  /// [cycles] are all periods; [bleedingDays] are the other days already
  /// logged as bleeding (any order, [date] itself excluded).
  static PeriodChange onFlowLogged({
    required LocalDate date,
    required FlowLevel? flow,
    required List<Cycle> cycles,
    required Set<LocalDate> bleedingDays,
  }) {
    final sorted = [...cycles]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    return isBleeding(flow)
        ? _onBleeding(date, sorted)
        : _onNotBleeding(date, sorted, bleedingDays);
  }

  static PeriodChange _onBleeding(LocalDate date, List<Cycle> sorted) {
    for (final c in sorted) {
      final end = c.periodEndDate ?? c.startDate;
      if (date.isWithin(c.startDate, end)) return const NoPeriodChange();
      final daysAfterEnd = end.daysUntil(date);
      if (daysAfterEnd > 0 &&
          daysAfterEnd <= joinGapDays + 1 &&
          c.startDate.daysUntil(date) < maxPeriodDays) {
        return UpdatePeriod(c.copyWith(periodEndDate: date));
      }
      final daysBeforeStart = date.daysUntil(c.startDate);
      if (daysBeforeStart > 0 && daysBeforeStart <= joinGapDays + 1) {
        final previous = _previous(sorted, c);
        final clash =
            previous != null &&
            !(previous.periodEndDate ?? previous.startDate).isBefore(date);
        if (!clash) {
          return UpdatePeriod(
            c.copyWith(startDate: date, periodEndDate: c.periodEndDate ?? end),
          );
        }
      }
    }
    return StartPeriod(date);
  }

  static PeriodChange _onNotBleeding(
    LocalDate date,
    List<Cycle> sorted,
    Set<LocalDate> bleedingDays,
  ) {
    for (final c in sorted) {
      final end = c.periodEndDate ?? c.startDate;
      if (!date.isWithin(c.startDate, end)) continue;
      if (date == c.startDate) {
        if (date == end) return RemovePeriod(c);
        final later =
            bleedingDays
                .where((d) => d.isAfter(date) && !d.isAfter(end))
                .toList()
              ..sort();
        return UpdatePeriod(
          c.copyWith(startDate: later.isEmpty ? date.addDays(1) : later.first),
        );
      }
      if (date == end) {
        return UpdatePeriod(c.copyWith(periodEndDate: date.addDays(-1)));
      }
      return const NoPeriodChange();
    }
    return const NoPeriodChange();
  }

  static Cycle? _previous(List<Cycle> sorted, Cycle c) {
    final i = sorted.indexOf(c);
    return i > 0 ? sorted[i - 1] : null;
  }
}
