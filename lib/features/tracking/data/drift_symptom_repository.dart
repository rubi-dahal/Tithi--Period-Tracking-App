import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';
import 'package:tithi/features/tracking/domain/symptom_repository.dart';

class DriftSymptomRepository implements SymptomRepository {
  DriftSymptomRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$SymptomTypesTable, SymptomTypeRow> _types(
    bool includeArchived,
  ) {
    final query = _db.select(_db.symptomTypes)
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.id),
      ]);
    if (!includeArchived) query.where((t) => t.isArchived.equals(false));
    return query;
  }

  @override
  Stream<List<SymptomType>> watchTypes({bool includeArchived = false}) =>
      _types(includeArchived)
          .watch()
          .map((rows) => rows.map(_typeToDomain).toList());

  @override
  Future<List<SymptomType>> getTypes({bool includeArchived = false}) async =>
      (await _types(includeArchived).get()).map(_typeToDomain).toList();

  @override
  Future<SymptomType> addCustomType(
    String label,
    SymptomCategory category,
  ) async {
    final name = label.trim();
    if (name.isEmpty || name.length > 50) {
      throw ArgumentError.value(label, 'label', 'must be 1-50 characters');
    }
    return _db.transaction(() async {
      final customs = await (_db.select(
        _db.symptomTypes,
      )..where((t) => t.isCustom.equals(true))).get();
      final lower = name.toLowerCase();
      for (final row in customs) {
        if ((row.label ?? '').toLowerCase() != lower) continue;
        if (!row.isArchived) throw DuplicateSymptomException(name);
        await restoreType(row.id);
        return _typeToDomain(row.copyWith(isArchived: false));
      }
      final maxOrder = _db.symptomTypes.sortOrder.max();
      final last = await (_db.selectOnly(
        _db.symptomTypes,
      )..addColumns([maxOrder])).map((r) => r.read(maxOrder)).getSingle();
      // Insert with a temporary unique code, then set code from the id so
      // custom codes are stable and never collide with built-ins.
      final tempCode =
          'custom_pending_${DateTime.now().microsecondsSinceEpoch}';
      final id = await _db
          .into(_db.symptomTypes)
          .insert(
            SymptomTypesCompanion.insert(
              code: tempCode,
              label: Value(name),
              category: category,
              isCustom: const Value(true),
              sortOrder: Value((last ?? 0) + 1),
            ),
          );
      await (_db.update(_db.symptomTypes)..where((t) => t.id.equals(id))).write(
        SymptomTypesCompanion(code: Value('custom_$id')),
      );
      final row = await (_db.select(
        _db.symptomTypes,
      )..where((t) => t.id.equals(id))).getSingle();
      return _typeToDomain(row);
    });
  }

  @override
  Future<void> archiveType(int id) => _setArchived(id, archived: true);

  @override
  Future<void> restoreType(int id) => _setArchived(id, archived: false);

  Future<void> _setArchived(int id, {required bool archived}) async {
    final changed =
        await (_db.update(_db.symptomTypes)..where((t) => t.id.equals(id)))
            .write(SymptomTypesCompanion(isArchived: Value(archived)));
    if (changed == 0) throw StateError('No symptom type with id $id');
  }

  @override
  Future<void> logSymptom(SymptomLog log) async {
    await _db
        .into(_db.symptomLogs)
        .insert(
          SymptomLogsCompanion.insert(
            date: log.date,
            symptomTypeId: log.symptomTypeId,
            severity: log.severity.value,
          ),
          onConflict: DoUpdate(
            (_) => SymptomLogsCompanion(severity: Value(log.severity.value)),
            target: [_db.symptomLogs.date, _db.symptomLogs.symptomTypeId],
          ),
        );
  }

  @override
  Future<void> removeSymptom(LocalDate date, int symptomTypeId) =>
      (_db.delete(_db.symptomLogs)..where(
            (l) =>
                l.date.equals(date.epochDay) &
                l.symptomTypeId.equals(symptomTypeId),
          ))
          .go();

  @override
  Stream<List<SymptomLog>> watchDay(LocalDate date) =>
      (_db.select(_db.symptomLogs)
            ..where((l) => l.date.equals(date.epochDay))
            ..orderBy([(l) => OrderingTerm.asc(l.symptomTypeId)]))
          .watch()
          .map((rows) => rows.map(_logToDomain).toList());

  @override
  Future<List<SymptomLog>> getRange(LocalDate from, LocalDate to) async =>
      (await _range(from, to).get()).map(_logToDomain).toList();

  @override
  Stream<List<SymptomLog>> watchRange(LocalDate from, LocalDate to) =>
      _range(from, to).watch().map((rows) => rows.map(_logToDomain).toList());

  Selectable<SymptomLogRow> _range(LocalDate from, LocalDate to) =>
      (_db.select(_db.symptomLogs)
        ..where((l) => l.date.isBetweenValues(from.epochDay, to.epochDay))
        ..orderBy([
          (l) => OrderingTerm.asc(l.date),
          (l) => OrderingTerm.asc(l.symptomTypeId),
        ]));

  SymptomType _typeToDomain(SymptomTypeRow row) => SymptomType(
    id: row.id,
    code: row.code,
    label: row.label,
    category: row.category,
    isCustom: row.isCustom,
    isArchived: row.isArchived,
    sortOrder: row.sortOrder,
  );

  SymptomLog _logToDomain(SymptomLogRow row) => SymptomLog(
    date: row.date,
    symptomTypeId: row.symptomTypeId,
    severity: SymptomSeverity.fromValue(row.severity),
  );
}
