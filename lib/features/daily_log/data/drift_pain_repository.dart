import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/daily_log/domain/pain.dart';

class DriftPainRepository implements PainRepository {
  DriftPainRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<PainLog>> watchDay(LocalDate date) =>
      (_db.select(_db.painLogs)
            ..where((p) => p.date.equals(date.epochDay))
            ..orderBy([(p) => OrderingTerm.asc(p.region)]))
          .watch()
          .map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<PainLog>> getRange(LocalDate from, LocalDate to) async =>
      (await _range(from, to).get()).map(_toDomain).toList();

  @override
  Stream<List<PainLog>> watchRange(LocalDate from, LocalDate to) =>
      _range(from, to).watch().map((rows) => rows.map(_toDomain).toList());

  Selectable<PainLogRow> _range(LocalDate from, LocalDate to) =>
      (_db.select(_db.painLogs)
        ..where((p) => p.date.isBetweenValues(from.epochDay, to.epochDay))
        ..orderBy([
          (p) => OrderingTerm.asc(p.date),
          (p) => OrderingTerm.asc(p.region),
        ]));

  @override
  Future<void> setPain(LocalDate date, BodyRegion region, int intensity) async {
    if (intensity < 0 || intensity > 10) {
      throw ArgumentError.value(intensity, 'intensity', 'must be 0-10');
    }
    if (intensity == 0) {
      await (_db.delete(_db.painLogs)..where(
            (p) => p.date.equals(date.epochDay) & p.region.equalsValue(region),
          ))
          .go();
      return;
    }
    await _db
        .into(_db.painLogs)
        .insert(
          PainLogsCompanion.insert(
            date: date,
            region: region,
            intensity: intensity,
          ),
          onConflict: DoUpdate(
            (_) => PainLogsCompanion(intensity: Value(intensity)),
            target: [_db.painLogs.date, _db.painLogs.region],
          ),
        );
  }

  @override
  Future<void> clearDay(LocalDate date) => (_db.delete(
    _db.painLogs,
  )..where((p) => p.date.equals(date.epochDay))).go();

  PainLog _toDomain(PainLogRow row) =>
      PainLog(date: row.date, region: row.region, intensity: row.intensity);
}
