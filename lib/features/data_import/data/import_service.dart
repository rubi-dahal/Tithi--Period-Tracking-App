import 'package:drift/drift.dart';
import 'package:meta/meta.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/data_import/domain/import_plan.dart';

/// One finished import, as Settings shows it ("Undo last import").
@immutable
class ImportBatch {
  const ImportBatch({
    required this.id,
    required this.createdAt,
    required this.fileName,
    required this.periodCount,
    required this.flowDayCount,
  });

  final int id;
  final DateTime createdAt;
  final String fileName;
  final int periodCount;
  final int flowDayCount;
}

/// Saves an [ImportPlan] in one transaction, tagged with a batch id, and
/// takes the last one out again. Everything stays on the phone.
///
/// Predictions, insights, the calendar, Today and the widget all read the
/// same live queries, so they recompute as soon as the transaction ends:
/// the same path as adding a period by hand.
class ImportService {
  ImportService(this._db, {required this.clock});

  final AppDatabase _db;
  final Clock clock;

  /// Saves [plan]; returns the batch. If anything fails (for example a
  /// period added meanwhile on the same day), nothing is saved.
  Future<ImportBatch> apply(ImportPlan plan, {required String fileName}) =>
      _db.transaction(() async {
        final now = clock.now();
        final name = fileName.length > 255
            ? fileName.substring(0, 255)
            : fileName;
        final id = await _db
            .into(_db.importBatches)
            .insert(
              ImportBatchesCompanion.insert(
                createdAt: now,
                fileName: name,
                periodCount: Value(plan.periods.length),
                flowDayCount: Value(plan.flows.length),
              ),
            );
        for (final p in plan.periods) {
          await _db
              .into(_db.cycles)
              .insert(
                CyclesCompanion.insert(
                  startDate: p.startDate,
                  periodEndDate: Value(p.periodEndDate),
                  importBatchId: Value(id),
                ),
              );
        }
        for (final MapEntry(key: day, value: flow) in plan.flows.entries) {
          // Never over a day the user logged (checked again here).
          await _db
              .into(_db.dayLogs)
              .insert(
                DayLogsCompanion.insert(
                  date: Value(day),
                  flow: Value(flow),
                  updatedAt: now,
                  importBatchId: Value(id),
                ),
                mode: InsertMode.insertOrIgnore,
              );
        }
        return ImportBatch(
          id: id,
          createdAt: now,
          fileName: name,
          periodCount: plan.periods.length,
          flowDayCount: plan.flows.length,
        );
      });

  /// Every day with something logged: imported flow never goes there.
  Future<Set<LocalDate>> loggedDays() async => {
    for (final row in await _db.select(_db.dayLogs).get()) row.date,
  };

  /// The most recent import, or null.
  Stream<ImportBatch?> watchLast() =>
      (_db.select(_db.importBatches)
            ..orderBy([(b) => OrderingTerm.desc(b.id)])
            ..limit(1))
          .watchSingleOrNull()
          .map((r) => r == null ? null : _toDomain(r));

  Future<ImportBatch?> last() async {
    final row =
        await (_db.select(_db.importBatches)
              ..orderBy([(b) => OrderingTerm.desc(b.id)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _toDomain(row);
  }

  /// Removes what batch [id] added: its periods and the flow it set.
  /// Periods and days the user has saved since are theirs (saving clears
  /// the tag) and are kept.
  Future<void> undo(int id) => _db.transaction(() async {
    await (_db.delete(
      _db.cycles,
    )..where((c) => c.importBatchId.equals(id))).go();
    await (_db.delete(
      _db.dayLogs,
    )..where((d) => d.importBatchId.equals(id))).go();
    await (_db.delete(_db.importBatches)..where((b) => b.id.equals(id))).go();
  });

  ImportBatch _toDomain(ImportBatchRow r) => ImportBatch(
    id: r.id,
    createdAt: r.createdAt,
    fileName: r.fileName,
    periodCount: r.periodCount,
    flowDayCount: r.flowDayCount,
  );
}
