import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/medications/domain/medication.dart';

abstract interface class MedicationRepository {
  Stream<List<Medication>> watchAll({bool activeOnly = false});

  Future<List<Medication>> getAll({bool activeOnly = false});

  Future<Medication?> getById(int id);

  Future<Medication> add(Medication medication);

  /// Throws [StateError] if the medication does not exist.
  Future<void> update(Medication medication);

  /// Deletes the medication and all of its dose logs.
  Future<void> delete(int id);

  /// Records (or replaces) a dose for a medication, day and dose index.
  Future<void> logDose(MedicationLog log);

  Future<void> removeDose(
    int medicationId,
    LocalDate date, {
    int doseIndex = 0,
  });

  Stream<List<MedicationLog>> watchDosesOn(LocalDate date);

  Future<List<MedicationLog>> getDoses(
    int medicationId,
    LocalDate from,
    LocalDate to,
  );
}
