import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';

/// Thrown when a cycle would start on the same day as an existing one.
class DuplicateCycleException implements Exception {
  const DuplicateCycleException(this.startDate);

  final LocalDate startDate;

  @override
  String toString() => 'A period already starts on $startDate';
}

abstract interface class CycleRepository {
  /// All cycles, oldest first. Emits again whenever cycles change.
  Stream<List<Cycle>> watchAll();

  /// All cycles, oldest first.
  Future<List<Cycle>> getAll();

  Future<Cycle?> getById(int id);

  /// The cycle with the latest start date, or null if none are logged.
  Future<Cycle?> getLatest();

  /// Saves a new cycle and returns it with its id.
  /// Throws [DuplicateCycleException] if one already starts that day.
  Future<Cycle> add(Cycle cycle);

  /// Updates an existing cycle. Throws [StateError] if it does not exist.
  Future<void> update(Cycle cycle);

  Future<void> delete(int id);
}
