import 'package:meta/meta.dart';
import 'package:tithi/core/model_utils.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';

enum MedicationKind { pill, patch, ring, injection, supplement, other }

enum DoseStatus { taken, skipped, late }

@immutable
class Medication {
  const Medication({
    required this.name,
    required this.kind,
    required this.schedule,
    required this.startDate,
    this.id,
    this.endDate,
    this.active = true,
    this.notes,
  });

  final int? id;
  final String name;
  final MedicationKind kind;
  final MedicationSchedule schedule;
  final LocalDate startDate;
  final LocalDate? endDate;
  final bool active;
  final String? notes;

  /// Whether birth control (shown with contraception-neutral wording).
  bool get isBirthControl =>
      kind == MedicationKind.pill ||
      kind == MedicationKind.patch ||
      kind == MedicationKind.ring ||
      kind == MedicationKind.injection;

  /// Whether a dose is due on [date], respecting start, end and [active].
  bool isDueOn(LocalDate date) {
    if (!active) return false;
    if (endDate != null && date.isAfter(endDate!)) return false;
    return schedule.isDueOn(date, startDate);
  }

  void validate() {
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 100) {
      throw ArgumentError.value(name, 'name', 'must be 1-100 characters');
    }
    if (endDate != null && endDate!.isBefore(startDate)) {
      throw ArgumentError.value(endDate, 'endDate', 'is before startDate');
    }
    if (notes != null && notes!.length > 2000) {
      throw ArgumentError.value(notes!.length, 'notes', 'max 2000 characters');
    }
  }

  Medication copyWith({
    Object? id = unset,
    String? name,
    MedicationKind? kind,
    MedicationSchedule? schedule,
    LocalDate? startDate,
    Object? endDate = unset,
    bool? active,
    Object? notes = unset,
  }) {
    return Medication(
      id: pick<int?>(id, this.id),
      name: name ?? this.name,
      kind: kind ?? this.kind,
      schedule: schedule ?? this.schedule,
      startDate: startDate ?? this.startDate,
      endDate: pick<LocalDate?>(endDate, this.endDate),
      active: active ?? this.active,
      notes: pick<String?>(notes, this.notes),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Medication &&
      other.id == id &&
      other.name == name &&
      other.kind == kind &&
      other.schedule == schedule &&
      other.startDate == startDate &&
      other.endDate == endDate &&
      other.active == active &&
      other.notes == notes;

  @override
  int get hashCode =>
      Object.hash(id, name, kind, schedule, startDate, endDate, active, notes);

  @override
  String toString() => 'Medication($id, $name, $kind)';
}

/// One dose taken or skipped. [doseIndex] allows more than one dose a day.
@immutable
class MedicationLog {
  const MedicationLog({
    required this.medicationId,
    required this.date,
    required this.status,
    this.doseIndex = 0,
    this.takenAt,
  });

  final int medicationId;
  final LocalDate date;
  final int doseIndex;
  final DoseStatus status;
  final DateTime? takenAt;

  @override
  bool operator ==(Object other) =>
      other is MedicationLog &&
      other.medicationId == medicationId &&
      other.date == date &&
      other.doseIndex == doseIndex &&
      other.status == status &&
      other.takenAt == takenAt;

  @override
  int get hashCode =>
      Object.hash(medicationId, date, doseIndex, status, takenAt);

  @override
  String toString() => 'MedicationLog($medicationId, $date, $status)';
}
