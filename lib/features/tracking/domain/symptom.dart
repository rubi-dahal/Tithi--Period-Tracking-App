import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';

/// Stored by name; never rename a value.
enum SymptomCategory { pain, digestion, skin, body, mood, other }

/// How strong a logged symptom was.
enum SymptomSeverity {
  mild(1),
  moderate(2),
  severe(3);

  const SymptomSeverity(this.value);

  final int value;

  static SymptomSeverity fromValue(int value) =>
      SymptomSeverity.values.firstWhere(
        (s) => s.value == value,
        orElse: () =>
            throw ArgumentError.value(value, 'severity', 'must be 1, 2 or 3'),
      );
}

/// A kind of symptom the user can log: built-in or custom.
///
/// Built-in symptoms have a stable [code] (e.g. `cramps`) that the UI
/// translates. Custom symptoms carry the user's own [label].
@immutable
class SymptomType {
  const SymptomType({
    required this.id,
    required this.code,
    required this.category,
    this.label,
    this.isCustom = false,
    this.isArchived = false,
    this.sortOrder = 0,
  });

  final int id;
  final String code;
  final SymptomCategory category;

  /// User-entered name for custom symptoms; null for built-ins.
  final String? label;
  final bool isCustom;

  /// Archived symptoms are hidden from the picker but keep their history.
  final bool isArchived;
  final int sortOrder;

  @override
  bool operator ==(Object other) =>
      other is SymptomType &&
      other.id == id &&
      other.code == code &&
      other.category == category &&
      other.label == label &&
      other.isCustom == isCustom &&
      other.isArchived == isArchived &&
      other.sortOrder == sortOrder;

  @override
  int get hashCode =>
      Object.hash(id, code, category, label, isCustom, isArchived, sortOrder);

  @override
  String toString() => 'SymptomType($code${isArchived ? ', archived' : ''})';
}

/// One symptom logged on one day.
@immutable
class SymptomLog {
  const SymptomLog({
    required this.date,
    required this.symptomTypeId,
    required this.severity,
  });

  final LocalDate date;
  final int symptomTypeId;
  final SymptomSeverity severity;

  @override
  bool operator ==(Object other) =>
      other is SymptomLog &&
      other.date == date &&
      other.symptomTypeId == symptomTypeId &&
      other.severity == severity;

  @override
  int get hashCode => Object.hash(date, symptomTypeId, severity);

  @override
  String toString() => 'SymptomLog($date, type $symptomTypeId, $severity)';
}

/// Built-in symptoms seeded when the database is created. Codes must never
/// change once released: logs refer to them.
const List<(String code, SymptomCategory category)> builtInSymptoms = [
  ('cramps', SymptomCategory.pain),
  ('headache', SymptomCategory.pain),
  ('back_pain', SymptomCategory.pain),
  ('breast_tenderness', SymptomCategory.pain),
  ('joint_pain', SymptomCategory.pain),
  ('bloating', SymptomCategory.digestion),
  ('nausea', SymptomCategory.digestion),
  ('constipation', SymptomCategory.digestion),
  ('diarrhea', SymptomCategory.digestion),
  ('cravings', SymptomCategory.digestion),
  ('acne', SymptomCategory.skin),
  ('oily_skin', SymptomCategory.skin),
  ('dry_skin', SymptomCategory.skin),
  ('fatigue', SymptomCategory.body),
  ('dizziness', SymptomCategory.body),
  ('hot_flashes', SymptomCategory.body),
  ('night_sweats', SymptomCategory.body),
  ('insomnia', SymptomCategory.body),
  // Added in schema v3 (Phase 4). Mood symptoms feed the PMS/PMDD pattern
  // check; the rest support condition modes.
  ('irritability', SymptomCategory.mood),
  ('anxiety', SymptomCategory.mood),
  ('low_mood', SymptomCategory.mood),
  ('mood_swings', SymptomCategory.mood),
  ('overwhelmed', SymptomCategory.mood),
  ('poor_concentration', SymptomCategory.mood),
  ('pelvic_pain', SymptomCategory.pain),
  ('painful_sex', SymptomCategory.pain),
  ('painful_bowel_movements', SymptomCategory.pain),
  ('clots', SymptomCategory.body),
  ('vaginal_dryness', SymptomCategory.body),
  ('excess_hair_growth', SymptomCategory.skin),
  ('hair_thinning', SymptomCategory.skin),
];
