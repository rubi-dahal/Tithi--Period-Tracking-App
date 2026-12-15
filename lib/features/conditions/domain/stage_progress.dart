import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';

/// How far along a pregnancy is, counted the usual way from the first day of
/// the last period (LMP).
@immutable
class PregnancyProgress {
  const PregnancyProgress({
    required this.lastPeriodStart,
    required this.week,
    required this.dueDate,
  });

  /// Weeks since the last period started, counting the first week as 1.
  final int week;
  final LocalDate lastPeriodStart;

  /// LMP + 280 days.
  final LocalDate dueDate;

  @override
  bool operator ==(Object other) =>
      other is PregnancyProgress &&
      other.week == week &&
      other.lastPeriodStart == lastPeriodStart &&
      other.dueDate == dueDate;

  @override
  int get hashCode => Object.hash(week, lastPeriodStart, dueDate);
}

abstract final class StageProgress {
  /// A typical pregnancy, from LMP, in days.
  static const int pregnancyDays = 280;

  /// The latest period that started up to this long before today counts as
  /// the LMP; older ones are ignored.
  static const int maxPregnancyDays = 300;

  /// Pregnancy progress from the latest period start (or, failing that, the
  /// day pregnancy mode was turned on). Null when there is no usable date.
  static PregnancyProgress? pregnancy({
    required List<Cycle> cycles,
    required LocalDate today,
    LocalDate? stageStartedOn,
  }) {
    final starts =
        cycles
            .map((c) => c.startDate)
            .where(
              (d) =>
                  !d.isAfter(today) && d.daysUntil(today) <= maxPregnancyDays,
            )
            .toList()
          ..sort();
    final lmp = starts.isNotEmpty
        ? starts.last
        : (stageStartedOn != null && !stageStartedOn.isAfter(today)
              ? stageStartedOn
              : null);
    if (lmp == null) return null;
    return PregnancyProgress(
      lastPeriodStart: lmp,
      week: lmp.daysUntil(today) ~/ 7 + 1,
      dueDate: lmp.addDays(pregnancyDays),
    );
  }

  /// Whole weeks since postpartum mode was turned on (taken as the birth
  /// date); null without a date.
  static int? postpartumWeeks({
    required LocalDate today,
    LocalDate? stageStartedOn,
  }) {
    if (stageStartedOn == null || stageStartedOn.isAfter(today)) return null;
    return stageStartedOn.daysUntil(today) ~/ 7;
  }
}
