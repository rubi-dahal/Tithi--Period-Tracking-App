import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';

abstract interface class DayLogRepository {
  /// The log for [date], or null if nothing is logged. Emits on change.
  Stream<DayLog?> watchDay(LocalDate date);

  Future<DayLog?> getDay(LocalDate date);

  /// Logs from [from] to [to], both included, oldest first.
  Stream<List<DayLog>> watchRange(LocalDate from, LocalDate to);

  Future<List<DayLog>> getRange(LocalDate from, LocalDate to);

  /// Inserts or replaces the log for its date. An empty log deletes the day,
  /// so the database never holds rows with nothing in them.
  Future<void> save(DayLog log);

  Future<void> deleteDay(LocalDate date);
}
