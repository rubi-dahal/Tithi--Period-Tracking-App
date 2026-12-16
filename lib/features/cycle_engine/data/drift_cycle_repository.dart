import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_repository.dart';

class DriftCycleRepository implements CycleRepository {
  DriftCycleRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$CyclesTable, CycleRow> _ordered() =>
      _db.select(_db.cycles)..orderBy([(c) => OrderingTerm.asc(c.startDate)]);

  @override
  Stream<List<Cycle>> watchAll() =>
      _ordered().watch().map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<Cycle>> getAll() async =>
      (await _ordered().get()).map(_toDomain).toList();

  @override
  Future<Cycle?> getById(int id) async {
    final row = await (_db.select(
      _db.cycles,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<Cycle?> getLatest() async {
    final row =
        await (_db.select(_db.cycles)
              ..orderBy([(c) => OrderingTerm.desc(c.startDate)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<Cycle> add(Cycle cycle) async {
    cycle.validate();
    final exists =
        await (_db.select(_db.cycles)
              ..where((c) => c.startDate.equals(cycle.startDate.epochDay)))
            .getSingleOrNull();
    if (exists != null) throw DuplicateCycleException(cycle.startDate);
    final id = await _db
        .into(_db.cycles)
        .insert(
          CyclesCompanion.insert(
            startDate: cycle.startDate,
            periodEndDate: Value(cycle.periodEndDate),
            excludeFromStats: Value(cycle.excludeFromStats),
            note: Value(cycle.note),
          ),
        );
    return cycle.copyWith(id: id);
  }

  @override
  Future<void> update(Cycle cycle) async {
    final id = cycle.id;
    if (id == null) throw StateError('Cannot update a cycle without an id');
    cycle.validate();
    final clash =
        await (_db.select(_db.cycles)..where(
              (c) =>
                  c.startDate.equals(cycle.startDate.epochDay) &
                  c.id.equals(id).not(),
            ))
            .getSingleOrNull();
    if (clash != null) throw DuplicateCycleException(cycle.startDate);
    final changed =
        await (_db.update(_db.cycles)..where((c) => c.id.equals(id))).write(
          CyclesCompanion(
            startDate: Value(cycle.startDate),
            periodEndDate: Value(cycle.periodEndDate),
            excludeFromStats: Value(cycle.excludeFromStats),
            note: Value(cycle.note),
            // Changed by the user: no longer part of an import, so "Undo
            // last import" keeps it.
            importBatchId: const Value(null),
          ),
        );
    if (changed == 0) throw StateError('No cycle with id $id');
  }

  @override
  Future<void> delete(int id) =>
      (_db.delete(_db.cycles)..where((c) => c.id.equals(id))).go();

  Cycle _toDomain(CycleRow row) => Cycle(
    id: row.id,
    startDate: row.startDate,
    periodEndDate: row.periodEndDate,
    excludeFromStats: row.excludeFromStats,
    note: row.note,
  );
}
