import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/period_sync.dart';

/// Runs [action] atomically (the database's transaction method).
typedef TransactionRunner = Future<T> Function<T>(Future<T> Function() action);

/// Saving a day: stores the log and keeps the period list in step with the
/// flow, in one transaction so they can never disagree.
class DailyLogService {
  DailyLogService({
    required this._dayLogs,
    required this._cycles,
    required this._transaction,
  });

  final DayLogRepository _dayLogs;
  final CycleRepository _cycles;
  final TransactionRunner _transaction;

  Future<void> saveDay(DayLog log) => _transaction(() async {
    final before = await _dayLogs.getDay(log.date);
    await _dayLogs.save(log);
    final wasBleeding = PeriodSync.isBleeding(before?.flow);
    final isBleeding = PeriodSync.isBleeding(log.flow);
    if (wasBleeding == isBleeding) return;
    await _syncPeriods(log.date, log.flow);
  });

  Future<void> _syncPeriods(LocalDate date, FlowLevel? flow) async {
    final window = await _dayLogs.getRange(
      date.addDays(-PeriodSync.maxPeriodDays - 5),
      date.addDays(PeriodSync.maxPeriodDays + 5),
    );
    final change = PeriodSync.onFlowLogged(
      date: date,
      flow: flow,
      cycles: await _cycles.getAll(),
      bleedingDays: {
        for (final l in window)
          if (l.date != date && l.isBleeding) l.date,
      },
    );
    switch (change) {
      case NoPeriodChange():
        return;
      case StartPeriod(:final date):
        await _cycles.add(Cycle(startDate: date, periodEndDate: date));
      case UpdatePeriod(:final cycle):
        await _cycles.update(cycle);
      case RemovePeriod(:final cycle):
        await _cycles.delete(cycle.id!);
    }
  }
}
