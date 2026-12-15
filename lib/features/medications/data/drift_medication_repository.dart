import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/medications/domain/medication.dart';
import 'package:tithi/features/medications/domain/medication_repository.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';

class DriftMedicationRepository implements MedicationRepository {
  DriftMedicationRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$MedicationsTable, MedicationRow> _all(
    bool activeOnly,
  ) {
    final query = _db.select(_db.medications)
      ..orderBy([(m) => OrderingTerm.asc(m.name)]);
    if (activeOnly) query.where((m) => m.active.equals(true));
    return query;
  }

  @override
  Stream<List<Medication>> watchAll({bool activeOnly = false}) =>
      _all(activeOnly).watch().map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<Medication>> getAll({bool activeOnly = false}) async =>
      (await _all(activeOnly).get()).map(_toDomain).toList();

  @override
  Future<Medication?> getById(int id) async {
    final row = await (_db.select(
      _db.medications,
    )..where((m) => m.id.equals(id))).getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  @override
  Future<Medication> add(Medication medication) async {
    medication.validate();
    final id = await _db
        .into(_db.medications)
        .insert(
          MedicationsCompanion.insert(
            name: medication.name.trim(),
            kind: medication.kind,
            scheduleJson: medication.schedule.toJson(),
            startDate: medication.startDate,
            endDate: Value(medication.endDate),
            active: Value(medication.active),
            notes: Value(medication.notes),
          ),
        );
    return medication.copyWith(id: id, name: medication.name.trim());
  }

  @override
  Future<void> update(Medication medication) async {
    final id = medication.id;
    if (id == null) {
      throw StateError('Cannot update a medication without an id');
    }
    medication.validate();
    final changed =
        await (_db.update(
          _db.medications,
        )..where((m) => m.id.equals(id))).write(
          MedicationsCompanion(
            name: Value(medication.name.trim()),
            kind: Value(medication.kind),
            scheduleJson: Value(medication.schedule.toJson()),
            startDate: Value(medication.startDate),
            endDate: Value(medication.endDate),
            active: Value(medication.active),
            notes: Value(medication.notes),
          ),
        );
    if (changed == 0) throw StateError('No medication with id $id');
  }

  @override
  Future<void> delete(int id) =>
      (_db.delete(_db.medications)..where((m) => m.id.equals(id))).go();

  @override
  Future<void> logDose(MedicationLog log) async {
    await _db
        .into(_db.medicationLogs)
        .insert(
          MedicationLogsCompanion.insert(
            medicationId: log.medicationId,
            date: log.date,
            doseIndex: Value(log.doseIndex),
            status: log.status,
            takenAt: Value(log.takenAt),
          ),
          onConflict: DoUpdate(
            (_) => MedicationLogsCompanion(
              status: Value(log.status),
              takenAt: Value(log.takenAt),
            ),
            target: [
              _db.medicationLogs.medicationId,
              _db.medicationLogs.date,
              _db.medicationLogs.doseIndex,
            ],
          ),
        );
  }

  @override
  Future<void> removeDose(
    int medicationId,
    LocalDate date, {
    int doseIndex = 0,
  }) =>
      (_db.delete(_db.medicationLogs)..where(
            (l) =>
                l.medicationId.equals(medicationId) &
                l.date.equals(date.epochDay) &
                l.doseIndex.equals(doseIndex),
          ))
          .go();

  @override
  Stream<List<MedicationLog>> watchDosesOn(LocalDate date) =>
      (_db.select(_db.medicationLogs)
            ..where((l) => l.date.equals(date.epochDay))
            ..orderBy([
              (l) => OrderingTerm.asc(l.medicationId),
              (l) => OrderingTerm.asc(l.doseIndex),
            ]))
          .watch()
          .map((rows) => rows.map(_logToDomain).toList());

  @override
  Future<List<MedicationLog>> getDoses(
    int medicationId,
    LocalDate from,
    LocalDate to,
  ) async {
    final rows =
        await (_db.select(_db.medicationLogs)
              ..where(
                (l) =>
                    l.medicationId.equals(medicationId) &
                    l.date.isBetweenValues(from.epochDay, to.epochDay),
              )
              ..orderBy([
                (l) => OrderingTerm.asc(l.date),
                (l) => OrderingTerm.asc(l.doseIndex),
              ]))
            .get();
    return rows.map(_logToDomain).toList();
  }

  Medication _toDomain(MedicationRow row) => Medication(
    id: row.id,
    name: row.name,
    kind: row.kind,
    schedule: MedicationSchedule.fromJson(row.scheduleJson),
    startDate: row.startDate,
    endDate: row.endDate,
    active: row.active,
    notes: row.notes,
  );

  MedicationLog _logToDomain(MedicationLogRow row) => MedicationLog(
    medicationId: row.medicationId,
    date: row.date,
    doseIndex: row.doseIndex,
    status: row.status,
    takenAt: row.takenAt,
  );
}
