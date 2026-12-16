import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';

/// What a plan is for. Stored by name; never rename a value.
enum PlanCategory { workout, work, social, selfCare, travel, other }

/// Something the user has planned on a day, shown next to that day's
/// expected cycle phase.
@immutable
class PlanEvent {
  PlanEvent({
    required this.date,
    required String title,
    required this.category,
    String? notes,
    this.id,
  }) : title = title.trim(),
       notes = (notes == null || notes.trim().isEmpty) ? null : notes.trim() {
    if (this.title.isEmpty || this.title.length > maxTitleLength) {
      throw ArgumentError.value(
        title,
        'title',
        'must be 1-$maxTitleLength characters',
      );
    }
    if ((this.notes?.length ?? 0) > maxNotesLength) {
      throw ArgumentError.value(
        notes,
        'notes',
        'must be at most $maxNotesLength characters',
      );
    }
  }

  static const int maxTitleLength = 80;
  static const int maxNotesLength = 500;

  final int? id;
  final LocalDate date;
  final String title;
  final PlanCategory category;
  final String? notes;

  PlanEvent copyWith({
    LocalDate? date,
    String? title,
    PlanCategory? category,
    String? notes,
  }) => PlanEvent(
    id: id,
    date: date ?? this.date,
    title: title ?? this.title,
    category: category ?? this.category,
    notes: notes ?? this.notes,
  );

  @override
  bool operator ==(Object other) =>
      other is PlanEvent &&
      other.id == id &&
      other.date == date &&
      other.title == title &&
      other.category == category &&
      other.notes == notes;

  @override
  int get hashCode => Object.hash(id, date, title, category, notes);

  @override
  String toString() => 'PlanEvent($id, $date, $title, ${category.name})';
}

abstract interface class PlannerRepository {
  /// Inclusive range, sorted by date then id.
  Stream<List<PlanEvent>> watchRange(LocalDate from, LocalDate to);

  /// Inserts an event without an id, or replaces the one with its id.
  /// Returns the id.
  Future<int> save(PlanEvent event);
  Future<void> delete(int id);
}
