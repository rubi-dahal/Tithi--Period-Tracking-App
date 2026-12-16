import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';

class DriftPlannerRepository implements PlannerRepository {
  DriftPlannerRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<PlanEvent>> watchRange(LocalDate from, LocalDate to) =>
      (_db.select(_db.plannerEvents)
            ..where((e) => e.date.isBetweenValues(from.epochDay, to.epochDay))
            ..orderBy([
              (e) => OrderingTerm.asc(e.date),
              (e) => OrderingTerm.asc(e.id),
            ]))
          .watch()
          .map((rows) => rows.map(_toDomain).toList());

  @override
  Future<int> save(PlanEvent event) async {
    final companion = PlannerEventsCompanion(
      date: Value(event.date),
      title: Value(event.title),
      category: Value(event.category),
      notes: Value(event.notes),
    );
    final id = event.id;
    if (id == null) {
      return _db.into(_db.plannerEvents).insert(companion);
    }
    final updated = await (_db.update(
      _db.plannerEvents,
    )..where((e) => e.id.equals(id))).write(companion);
    if (updated == 0) {
      throw StateError('No plan with id $id');
    }
    return id;
  }

  @override
  Future<void> delete(int id) =>
      (_db.delete(_db.plannerEvents)..where((e) => e.id.equals(id))).go();

  PlanEvent _toDomain(PlanEventRow row) => PlanEvent(
    id: row.id,
    date: row.date,
    title: row.title,
    category: row.category,
    notes: row.notes,
  );
}
