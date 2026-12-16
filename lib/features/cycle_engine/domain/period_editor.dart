import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_repository.dart';
import 'package:tithi/features/daily_log/domain/daily_log_service.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/day_log_repository.dart';

/// A period the user is adding or editing by its dates.
@immutable
class PeriodDraft {
  const PeriodDraft({required this.start, this.end, this.editing});

  final LocalDate start;

  /// Last day; null while the period is still going.
  final LocalDate? end;

  /// The saved period being edited; null when adding.
  final Cycle? editing;

  bool get ongoing => end == null;
}

/// Why a draft cannot be saved.
enum PeriodProblem {
  /// The end is before the start.
  endBeforeStart,

  /// The start is after today: logged periods are never in the future.
  startInFuture,

  /// The end is after today (a period still going has no end yet).
  endInFuture,

  /// Only the most recent period can still be going.
  ongoingNotLatest,
}

/// Something worth a second look, but never a reason to refuse.
enum PeriodWarning {
  /// Longer than [PeriodEditor.longPeriodDays] days (or still going after
  /// that many).
  longPeriod,
}

/// The result of checking a draft.
@immutable
sealed class PeriodCheck {
  const PeriodCheck();
}

final class PeriodInvalid extends PeriodCheck {
  const PeriodInvalid(this.problem);
  final PeriodProblem problem;
}

final class PeriodValid extends PeriodCheck {
  const PeriodValid({required this.warnings, required this.overlaps});

  final Set<PeriodWarning> warnings;

  /// Other saved periods that share at least one day with the draft. Saving
  /// means merging them into one period (or cancelling).
  final List<Cycle> overlaps;
}

/// What saving will do: the period to keep, the periods merged into it (to
/// remove), and the days whose logged bleeding is no longer inside any
/// period (offered to the user for clearing).
@immutable
class PeriodPlan {
  const PeriodPlan({
    required this.period,
    this.mergedIds = const [],
    this.orphanedFlowDays = const [],
  });

  final Cycle period;
  final List<int> mergedIds;
  final List<LocalDate> orphanedFlowDays;
}

/// Rules for adding, editing, merging and deleting periods by date, for
/// any month or year. Pure: no database, so every rule is unit-tested.
abstract final class PeriodEditor {
  /// Periods longer than this get a gentle "longer than usual" note.
  static const int longPeriodDays = 10;

  /// How far back the date pickers go.
  static const int maxYearsBack = 30;

  /// The days a saved period covers. A period still going covers up to
  /// [today]; an older one without an end covers only its first day (its
  /// length is unknown).
  static (LocalDate, LocalDate) span(
    Cycle c, {
    required LocalDate today,
    required bool isLatest,
  }) {
    final end = c.periodEndDate;
    if (end != null) return (c.startDate, end);
    final last = isLatest && !c.startDate.isAfter(today) ? today : c.startDate;
    return (c.startDate, last);
  }

  static PeriodCheck check(
    PeriodDraft draft, {
    required List<Cycle> existing,
    required LocalDate today,
  }) {
    final start = draft.start;
    final end = draft.end;
    if (start.isAfter(today)) {
      return const PeriodInvalid(PeriodProblem.startInFuture);
    }
    if (end != null && end.isBefore(start)) {
      return const PeriodInvalid(PeriodProblem.endBeforeStart);
    }
    if (end != null && end.isAfter(today)) {
      return const PeriodInvalid(PeriodProblem.endInFuture);
    }
    final others = _others(draft, existing);
    if (end == null && others.any((c) => c.startDate.isAfter(start))) {
      return const PeriodInvalid(PeriodProblem.ongoingNotLatest);
    }

    final lastDay = end ?? today;
    final overlaps = <Cycle>[];
    final latest = _latest(others);
    for (final c in others) {
      final (s, e) = span(c, today: today, isLatest: c == latest);
      if (!s.isAfter(lastDay) && !e.isBefore(start)) overlaps.add(c);
    }
    final days = start.daysUntil(lastDay) + 1;
    return PeriodValid(
      warnings: {if (days > longPeriodDays) PeriodWarning.longPeriod},
      overlaps: overlaps,
    );
  }

  /// The plan for saving [draft] after [check] said it is valid, merging
  /// every overlapping period into one. [bleedingDays] are the days logged
  /// with bleeding, used to find flow left outside any period.
  static PeriodPlan plan(
    PeriodDraft draft,
    PeriodValid check, {
    required List<Cycle> existing,
    required Set<LocalDate> bleedingDays,
    required LocalDate today,
  }) {
    var start = draft.start;
    LocalDate? end = draft.end;
    var ongoing = draft.ongoing;
    final latest = _latest(existing);
    for (final c in check.overlaps) {
      if (c.startDate.isBefore(start)) start = c.startDate;
      if (c.periodEndDate == null && c == latest) {
        ongoing = true;
      } else {
        final (_, e) = span(c, today: today, isLatest: c == latest);
        if (end != null && e.isAfter(end)) end = e;
      }
    }
    final base = draft.editing;
    final period = Cycle(
      id: base?.id,
      startDate: start,
      periodEndDate: ongoing ? null : end,
      excludeFromStats: base?.excludeFromStats ?? false,
      note: base?.note,
    );

    // Bleeding days the edited period used to cover, now outside every
    // period: the user decides whether to clear them.
    final orphaned = <LocalDate>[];
    if (base != null) {
      final (oldStart, oldEnd) = span(
        base,
        today: today,
        isLatest: base == latest,
      );
      final (newStart, newEnd) = span(
        period,
        today: today,
        isLatest: !existing.any(
          (c) => c.id != base.id && c.startDate.isAfter(period.startDate),
        ),
      );
      for (var d = oldStart; !d.isAfter(oldEnd); d = d.addDays(1)) {
        if (bleedingDays.contains(d) && !d.isWithin(newStart, newEnd)) {
          orphaned.add(d);
        }
      }
    }
    return PeriodPlan(
      period: period,
      mergedIds: [
        for (final c in check.overlaps)
          if (c.id != null && c.id != base?.id) c.id!,
      ],
      orphanedFlowDays: orphaned,
    );
  }

  /// The days of [period] that have bleeding logged: cleared on delete if
  /// the user agrees, so the calendar stops showing them as a period.
  static List<LocalDate> flowDaysOf(
    Cycle period, {
    required List<Cycle> existing,
    required Set<LocalDate> bleedingDays,
    required LocalDate today,
  }) {
    final (s, e) = span(
      period,
      today: today,
      isLatest: period == _latest(existing),
    );
    return [
      for (var d = s; !d.isAfter(e); d = d.addDays(1))
        if (bleedingDays.contains(d)) d,
    ];
  }

  /// The saved period that covers [day], if any.
  static Cycle? periodOn(
    LocalDate day, {
    required List<Cycle> existing,
    required LocalDate today,
  }) {
    final latest = _latest(existing);
    for (final c in existing) {
      final (s, e) = span(c, today: today, isLatest: c == latest);
      if (day.isWithin(s, e)) return c;
    }
    return null;
  }

  /// The period that "ended on [day]" most likely belongs to: the latest one
  /// that started before [day], at most [maxEndGapDays] days earlier, and
  /// does not already cover it.
  static const int maxEndGapDays = 15;
  static Cycle? periodEndingOn(LocalDate day, {required List<Cycle> existing}) {
    Cycle? best;
    for (final c in existing) {
      if (!c.startDate.isBefore(day)) continue;
      if (c.startDate.daysUntil(day) >= maxEndGapDays) continue;
      final end = c.periodEndDate;
      if (end != null && !end.isBefore(day)) continue;
      if (best == null || c.startDate.isAfter(best.startDate)) best = c;
    }
    return best;
  }

  static List<Cycle> _others(PeriodDraft draft, List<Cycle> existing) => [
    for (final c in existing)
      if (draft.editing == null || c.id != draft.editing!.id) c,
  ];

  static Cycle? _latest(List<Cycle> cycles) {
    Cycle? latest;
    for (final c in cycles) {
      if (latest == null || c.startDate.isAfter(latest.startDate)) latest = c;
    }
    return latest;
  }
}

/// Saves the result of [PeriodEditor] in one transaction, so a merge or a
/// flow clean-up can never be half done. Used by the calendar, and later by
/// the import and the "Is your period here?" prompt.
class PeriodService {
  PeriodService({
    required this._cycles,
    required this._dayLogs,
    required this._transaction,
  });

  final CycleRepository _cycles;
  final DayLogRepository _dayLogs;
  final TransactionRunner _transaction;

  /// Saves [plan.period], removes the merged periods, and clears the flow
  /// on [clearFlowOn] (other details logged on those days are kept).
  Future<Cycle> save(
    PeriodPlan plan, {
    List<LocalDate> clearFlowOn = const [],
  }) => _transaction(() async {
    for (final id in plan.mergedIds) {
      await _cycles.delete(id);
    }
    final period = plan.period;
    final Cycle saved;
    if (period.id == null) {
      saved = await _cycles.add(period);
    } else {
      await _cycles.update(period);
      saved = period;
    }
    await _clearFlow(clearFlowOn);
    return saved;
  });

  /// Deletes [period], and clears the flow on [clearFlowOn].
  Future<void> delete(Cycle period, {List<LocalDate> clearFlowOn = const []}) =>
      _transaction(() async {
        await _cycles.delete(period.id!);
        await _clearFlow(clearFlowOn);
      });

  Future<void> _clearFlow(List<LocalDate> days) async {
    for (final d in days) {
      final log = await _dayLogs.getDay(d);
      if (log == null || log.flow == null) continue;
      await _dayLogs.save(log.copyWith(flow: null));
    }
  }

  /// Days with bleeding logged between [from] and [to].
  Future<Set<LocalDate>> bleedingDays(LocalDate from, LocalDate to) async => {
    for (final DayLog l in await _dayLogs.getRange(from, to))
      if (l.isBleeding) l.date,
  };
}
