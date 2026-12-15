import 'package:meta/meta.dart';
import 'package:tithi/core/model_utils.dart';
import 'package:tithi/core/time/local_date.dart';

/// One period start (and, once known, its end).
///
/// The cycle length is not stored: it is the number of days from this
/// cycle's start to the next cycle's start, computed by the cycle engine.
@immutable
class Cycle {
  const Cycle({
    required this.startDate,
    this.id,
    this.periodEndDate,
    this.excludeFromStats = false,
    this.note,
  });

  /// Database id; null until the cycle is saved.
  final int? id;

  /// First day of bleeding.
  final LocalDate startDate;

  /// Last day of bleeding, or null while the period is ongoing or unknown.
  final LocalDate? periodEndDate;

  /// When true, the cycle is kept in history but left out of averages and
  /// predictions (e.g. illness, coming off the pill, pregnancy).
  final bool excludeFromStats;

  final String? note;

  /// Number of bleeding days, counting both ends, or null if not ended.
  int? get periodLength =>
      periodEndDate == null ? null : startDate.daysUntil(periodEndDate!) + 1;

  /// Throws [ArgumentError] if the cycle is not internally consistent.
  void validate() {
    final end = periodEndDate;
    if (end != null && end.isBefore(startDate)) {
      throw ArgumentError.value(
        end,
        'periodEndDate',
        'cannot be before the start date $startDate',
      );
    }
    if (note != null && note!.length > 2000) {
      throw ArgumentError.value(note!.length, 'note', 'max 2000 characters');
    }
  }

  Cycle copyWith({
    Object? id = unset,
    LocalDate? startDate,
    Object? periodEndDate = unset,
    bool? excludeFromStats,
    Object? note = unset,
  }) {
    return Cycle(
      id: pick<int?>(id, this.id),
      startDate: startDate ?? this.startDate,
      periodEndDate: pick<LocalDate?>(periodEndDate, this.periodEndDate),
      excludeFromStats: excludeFromStats ?? this.excludeFromStats,
      note: pick<String?>(note, this.note),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Cycle &&
      other.id == id &&
      other.startDate == startDate &&
      other.periodEndDate == periodEndDate &&
      other.excludeFromStats == excludeFromStats &&
      other.note == note;

  @override
  int get hashCode =>
      Object.hash(id, startDate, periodEndDate, excludeFromStats, note);

  @override
  String toString() =>
      'Cycle(id: $id, start: $startDate, end: $periodEndDate, '
      'excluded: $excludeFromStats)';
}
