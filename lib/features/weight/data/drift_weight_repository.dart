import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/weight/domain/weight.dart';

class DriftWeightRepository implements WeightRepository {
  DriftWeightRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$WeightLogsTable, WeightLogRow> get _all =>
      _db.select(_db.weightLogs)..orderBy([(w) => OrderingTerm.asc(w.date)]);

  @override
  Stream<List<WeightEntry>> watchAll() =>
      _all.watch().map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<WeightEntry>> getAll() async =>
      (await _all.get()).map(_toDomain).toList();

  @override
  Future<void> save(WeightEntry entry) {
    entry.validate();
    return _db
        .into(_db.weightLogs)
        .insertOnConflictUpdate(
          WeightLogsCompanion(date: Value(entry.date), kg: Value(entry.kg)),
        );
  }

  @override
  Future<void> deleteDay(LocalDate date) =>
      (_db.delete(_db.weightLogs)..where((w) => w.date.equalsValue(date))).go();

  WeightEntry _toDomain(WeightLogRow row) =>
      WeightEntry(date: row.date, kg: row.kg);
}
