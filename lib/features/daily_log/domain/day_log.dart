import 'package:meta/meta.dart';
import 'package:tithi/core/model_utils.dart';
import 'package:tithi/core/time/local_date.dart';

/// Bleeding on a given day. Stored by name, so new values can be added
/// without breaking existing data.
enum FlowLevel { none, spotting, light, medium, heavy, veryHeavy }

/// Cervical mucus / discharge observation.
enum DischargeType { none, dry, sticky, creamy, watery, eggWhite, unusual }

/// Result of an ovulation (LH) test taken that day.
enum OvulationTestResult { negative, positive, peak }

/// Everything logged for one calendar day. Every field is optional, so
/// "not logged" (null) stays different from "none".
@immutable
class DayLog {
  const DayLog({
    required this.date,
    this.flow,
    this.mood,
    this.energy,
    this.stress,
    this.libido,
    this.sleepHours,
    this.sleepQuality,
    this.discharge,
    this.bbtCelsius,
    this.ovulationTest,
    this.notes,
    this.updatedAt,
  });

  final LocalDate date;
  final FlowLevel? flow;

  /// 1 (very low) to 5 (very good).
  final int? mood;

  /// 1 (exhausted) to 5 (energetic).
  final int? energy;

  /// 1 (calm) to 5 (very stressed).
  final int? stress;

  /// 1 (low) to 5 (high).
  final int? libido;

  /// 0 to 24 hours.
  final double? sleepHours;

  /// 1 (poor) to 5 (great).
  final int? sleepQuality;

  final DischargeType? discharge;

  /// Basal body temperature in °C, 34.0 to 43.0. Shown in the user's unit.
  final double? bbtCelsius;

  final OvulationTestResult? ovulationTest;
  final String? notes;

  /// Set by the repository when the log is saved.
  final DateTime? updatedAt;

  /// Whether nothing at all is logged for the day.
  bool get isEmpty =>
      flow == null &&
      mood == null &&
      energy == null &&
      stress == null &&
      libido == null &&
      sleepHours == null &&
      sleepQuality == null &&
      discharge == null &&
      bbtCelsius == null &&
      ovulationTest == null &&
      (notes == null || notes!.trim().isEmpty);

  /// Whether the day counts as bleeding (spotting excluded).
  bool get isBleeding =>
      flow != null && flow != FlowLevel.none && flow != FlowLevel.spotting;

  /// Throws [ArgumentError] when a value is out of range.
  void validate() {
    checkRange(mood, 1, 5, 'mood');
    checkRange(energy, 1, 5, 'energy');
    checkRange(stress, 1, 5, 'stress');
    checkRange(libido, 1, 5, 'libido');
    checkRange(sleepQuality, 1, 5, 'sleepQuality');
    checkRange(sleepHours, 0, 24, 'sleepHours');
    checkRange(bbtCelsius, 34, 43, 'bbtCelsius');
    if (notes != null && notes!.length > 5000) {
      throw ArgumentError.value(notes!.length, 'notes', 'max 5000 characters');
    }
  }

  DayLog copyWith({
    LocalDate? date,
    Object? flow = unset,
    Object? mood = unset,
    Object? energy = unset,
    Object? stress = unset,
    Object? libido = unset,
    Object? sleepHours = unset,
    Object? sleepQuality = unset,
    Object? discharge = unset,
    Object? bbtCelsius = unset,
    Object? ovulationTest = unset,
    Object? notes = unset,
    Object? updatedAt = unset,
  }) {
    return DayLog(
      date: date ?? this.date,
      flow: pick<FlowLevel?>(flow, this.flow),
      mood: pick<int?>(mood, this.mood),
      energy: pick<int?>(energy, this.energy),
      stress: pick<int?>(stress, this.stress),
      libido: pick<int?>(libido, this.libido),
      sleepHours: pick<double?>(sleepHours, this.sleepHours),
      sleepQuality: pick<int?>(sleepQuality, this.sleepQuality),
      discharge: pick<DischargeType?>(discharge, this.discharge),
      bbtCelsius: pick<double?>(bbtCelsius, this.bbtCelsius),
      ovulationTest: pick<OvulationTestResult?>(
        ovulationTest,
        this.ovulationTest,
      ),
      notes: pick<String?>(notes, this.notes),
      updatedAt: pick<DateTime?>(updatedAt, this.updatedAt),
    );
  }

  /// Equality ignores [updatedAt], which is bookkeeping, not data.
  @override
  bool operator ==(Object other) =>
      other is DayLog &&
      other.date == date &&
      other.flow == flow &&
      other.mood == mood &&
      other.energy == energy &&
      other.stress == stress &&
      other.libido == libido &&
      other.sleepHours == sleepHours &&
      other.sleepQuality == sleepQuality &&
      other.discharge == discharge &&
      other.bbtCelsius == bbtCelsius &&
      other.ovulationTest == ovulationTest &&
      other.notes == notes;

  @override
  int get hashCode => Object.hash(
    date,
    flow,
    mood,
    energy,
    stress,
    libido,
    sleepHours,
    sleepQuality,
    discharge,
    bbtCelsius,
    ovulationTest,
    notes,
  );

  @override
  String toString() => 'DayLog($date, flow: $flow, mood: $mood)';
}
