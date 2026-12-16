import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';

/// Period products. Stored by name; never rename a value.
enum PeriodProduct { pad, tampon, cup, disc, periodUnderwear, liner }

/// How many of one product were used on one day. Helps spot heavy bleeding
/// (e.g. changing products very often) without anyone measuring blood.
@immutable
class ProductLog {
  ProductLog({required this.date, required this.product, required this.count}) {
    if (count < 1 || count > maxCount) {
      throw ArgumentError.value(count, 'count', 'must be 1-$maxCount');
    }
  }

  static const int maxCount = 50;

  final LocalDate date;
  final PeriodProduct product;
  final int count;

  @override
  bool operator ==(Object other) =>
      other is ProductLog &&
      other.date == date &&
      other.product == product &&
      other.count == count;

  @override
  int get hashCode => Object.hash(date, product, count);

  @override
  String toString() => 'ProductLog($date, ${product.name}, $count)';
}

abstract interface class ProductRepository {
  Stream<List<ProductLog>> watchDay(LocalDate date);

  /// Inclusive range, sorted by date.
  Future<List<ProductLog>> getRange(LocalDate from, LocalDate to);

  Stream<List<ProductLog>> watchRange(LocalDate from, LocalDate to);

  /// Sets the count for one product on one day; 0 removes it. When the
  /// count for today goes up, the time is kept for the change reminder.
  Future<void> setCount(LocalDate date, PeriodProduct product, int count);

  /// The last time a product count went up on its own day, or null.
  Stream<DateTime?> watchLastChange();
}
