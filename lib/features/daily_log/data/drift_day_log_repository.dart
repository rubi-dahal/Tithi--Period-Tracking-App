import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/domain/day_log_repository.dart';

class DriftDayLogRepository implements DayLogRepository {
  DriftDayLogRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  SimpleSelectStatement<$DayLogsTable, DayLogRow> _day(LocalDate date) =>
      _db.select(_db.dayLogs)..where((d) => d.date.equals(date.epochDay));

  SimpleSelectStatement<$DayLogsTable, DayLogRow> _range(
    LocalDate from,
    LocalDate to,
  ) => _db.select(_db.dayLogs)
    ..where((d) => d.date.isBetweenValues(from.epochDay, to.epochDay))
    ..orderBy([(d) => OrderingTerm.asc(d.date)]);

  @override
  Stream<DayLog?> watchDay(LocalDate date) =>
      _day(date)
          .watchSingleOrNull()
          .map((row) => row == null ? null : _toDomain(row));

  @override
  Future<DayLog?> getDay(LocalDate date) async {
    final row = await _day(date).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Stream<List<DayLog>> watchRange(LocalDate from, LocalDate to) =>
      _range(from, to).watch().map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<DayLog>> getRange(LocalDate from, LocalDate to) async =>
      (await _range(from, to).get()).map(_toDomain).toList();

  @override
  Future<void> save(DayLog log) async {
    log.validate();
    if (log.isEmpty) {
      await deleteDay(log.date);
      return;
    }
    await _db
        .into(_db.dayLogs)
        .insertOnConflictUpdate(
          DayLogsCompanion.insert(
            date: Value(log.date),
            flow: Value(log.flow),
            mood: Value(log.mood),
            energy: Value(log.energy),
            stress: Value(log.stress),
            libido: Value(log.libido),
            sleepHours: Value(log.sleepHours),
            sleepQuality: Value(log.sleepQuality),
            discharge: Value(log.discharge),
            bbtCelsius: Value(log.bbtCelsius),
            ovulationTest: Value(log.ovulationTest),
            notes: Value(log.notes),
            updatedAt: _clock.now(),
            // Saved by the user: no longer part of an import.
            importBatchId: const Value(null),
          ),
        );
  }

  @override
  Future<void> deleteDay(LocalDate date) => (_db.delete(
    _db.dayLogs,
  )..where((d) => d.date.equals(date.epochDay))).go();

  DayLog _toDomain(DayLogRow row) => DayLog(
    date: row.date,
    flow: row.flow,
    mood: row.mood,
    energy: row.energy,
    stress: row.stress,
    libido: row.libido,
    sleepHours: row.sleepHours,
    sleepQuality: row.sleepQuality,
    discharge: row.discharge,
    bbtCelsius: row.bbtCelsius,
    ovulationTest: row.ovulationTest,
    notes: row.notes,
    updatedAt: row.updatedAt,
  );
}
