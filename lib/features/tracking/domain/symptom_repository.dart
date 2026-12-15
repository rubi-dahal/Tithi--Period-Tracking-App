import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

/// Thrown when a custom symptom has the same name as one that exists.
class DuplicateSymptomException implements Exception {
  const DuplicateSymptomException(this.label);

  final String label;

  @override
  String toString() => 'A symptom called "$label" already exists';
}

abstract interface class SymptomRepository {
  /// Symptom types in display order. Archived ones only if asked for.
  Stream<List<SymptomType>> watchTypes({bool includeArchived = false});

  Future<List<SymptomType>> getTypes({bool includeArchived = false});

  /// Adds a custom symptom. If an archived custom symptom with the same name
  /// exists it is restored instead. Throws [DuplicateSymptomException] if an
  /// active one with that name exists.
  Future<SymptomType> addCustomType(String label, SymptomCategory category);

  /// Hides a symptom from the picker; its logged history is kept.
  Future<void> archiveType(int id);

  Future<void> restoreType(int id);

  /// Logs (or changes the severity of) a symptom on a day.
  Future<void> logSymptom(SymptomLog log);

  Future<void> removeSymptom(LocalDate date, int symptomTypeId);

  Stream<List<SymptomLog>> watchDay(LocalDate date);

  /// Logs from [from] to [to], both included, oldest first.
  Future<List<SymptomLog>> getRange(LocalDate from, LocalDate to);

  Stream<List<SymptomLog>> watchRange(LocalDate from, LocalDate to);
}
