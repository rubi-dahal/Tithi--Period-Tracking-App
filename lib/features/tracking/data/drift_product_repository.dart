import 'package:drift/drift.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/tracking/domain/product.dart';

class DriftProductRepository implements ProductRepository {
  DriftProductRepository(this._db, {this._clock = const SystemClock()});

  final AppDatabase _db;
  final Clock _clock;

  @override
  Stream<List<ProductLog>> watchDay(LocalDate date) =>
      (_db.select(_db.productLogs)
            ..where((p) => p.date.equals(date.epochDay))
            ..orderBy([(p) => OrderingTerm.asc(p.product)]))
          .watch()
          .map((rows) => rows.map(_toDomain).toList());

  @override
  Future<List<ProductLog>> getRange(LocalDate from, LocalDate to) async =>
      (await _range(from, to).get()).map(_toDomain).toList();

  @override
  Stream<List<ProductLog>> watchRange(LocalDate from, LocalDate to) =>
      _range(from, to).watch().map((rows) => rows.map(_toDomain).toList());

  Selectable<ProductLogRow> _range(LocalDate from, LocalDate to) =>
      (_db.select(_db.productLogs)
        ..where((p) => p.date.isBetweenValues(from.epochDay, to.epochDay))
        ..orderBy([
          (p) => OrderingTerm.asc(p.date),
          (p) => OrderingTerm.asc(p.product),
        ]));

  @override
  Stream<DateTime?> watchLastChange() {
    final latest = _db.productLogs.lastChangedAt.max();
    return (_db.selectOnly(
      _db.productLogs,
    )..addColumns([latest])).watchSingle().map((row) => row.read(latest));
  }

  @override
  Future<void> setCount(
    LocalDate date,
    PeriodProduct product,
    int count,
  ) async {
    if (count < 0 || count > ProductLog.maxCount) {
      throw ArgumentError.value(
        count,
        'count',
        'must be 0-${ProductLog.maxCount}',
      );
    }
    final where = (_db.select(_db.productLogs)
      ..where(
        (p) => p.date.equals(date.epochDay) & p.product.equalsValue(product),
      ));
    await _db.transaction(() async {
      if (count == 0) {
        await (_db.delete(_db.productLogs)..where(
              (p) =>
                  p.date.equals(date.epochDay) & p.product.equalsValue(product),
            ))
            .go();
        return;
      }
      final existing = await where.getSingleOrNull();
      final now = _clock.now();
      // Only a product added today, on today's log, starts the timer.
      final changedNow =
          date == LocalDate.fromDateTime(now) &&
          (existing == null || count > existing.count);
      final changedAt = changedNow ? now : existing?.lastChangedAt;
      if (existing == null) {
        await _db
            .into(_db.productLogs)
            .insert(
              ProductLogsCompanion.insert(
                date: date,
                product: product,
                count: count,
                lastChangedAt: Value(changedAt),
              ),
            );
      } else {
        await (_db.update(
          _db.productLogs,
        )..where((p) => p.id.equals(existing.id))).write(
          ProductLogsCompanion(
            count: Value(count),
            lastChangedAt: Value(changedAt),
          ),
        );
      }
    });
  }

  ProductLog _toDomain(ProductLogRow row) =>
      ProductLog(date: row.date, product: row.product, count: row.count);
}
