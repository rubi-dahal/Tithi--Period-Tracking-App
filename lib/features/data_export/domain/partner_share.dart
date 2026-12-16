import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

/// What the user may choose to share with a partner. Nothing is shared
/// unless picked.
enum PartnerField {
  nextPeriod,
  periodNow,
  phase,
  fertileWindow,
  mood,
  symptoms,
}

/// Fields that cannot be worded neutrally: the fertile window always
/// carries a contraception caveat, which would give the topic away.
const Set<PartnerField> notInNeutralWording = {PartnerField.fertileWindow};

/// The shared details for today. A field the user did not pick is never
/// read into this object, so it cannot leak into the message or QR code.
/// The same goes for the name: it is only here when the user chose it.
class PartnerShare {
  const PartnerShare._({
    required this.date,
    required this.fields,
    required this.neutral,
    required this.supportLine,
    this.name,
    this.nextPeriod,
    this.periodDay,
    this.phase,
    this.fertileWindow,
    this.mood,
    this.energy,
    this.symptoms,
  });

  /// Builds the share from today's picture, copying only [fields]. With
  /// [neutral] wording, fields in [notInNeutralWording] are dropped. [name]
  /// is passed only when the user chose to include it; blank counts as none.
  factory PartnerShare.build({
    required Set<PartnerField> fields,
    required CycleSnapshot snapshot,
    required DayLog? todayLog,
    required List<SymptomType> todaySymptoms,
    bool neutral = false,
    bool supportLine = false,
    String? name,
  }) {
    final picked = neutral ? fields.difference(notInNeutralWording) : fields;
    bool has(PartnerField f) => picked.contains(f);
    final onPeriod = _onPeriod(snapshot, todayLog);
    final trimmed = name?.trim();
    return PartnerShare._(
      date: snapshot.today,
      fields: Set.unmodifiable(picked),
      neutral: neutral,
      supportLine: supportLine,
      name: trimmed == null || trimmed.isEmpty ? null : trimmed,
      nextPeriod: has(PartnerField.nextPeriod)
          ? snapshot.nextPeriod?.range
          : null,
      periodDay: has(PartnerField.periodNow) && onPeriod
          ? snapshot.cycleDay
          : null,
      phase: has(PartnerField.phase) ? snapshot.phase : null,
      fertileWindow: has(PartnerField.fertileWindow)
          ? snapshot.fertileWindow?.window
          : null,
      mood: has(PartnerField.mood) ? todayLog?.mood : null,
      energy: has(PartnerField.mood) ? todayLog?.energy : null,
      symptoms: has(PartnerField.symptoms)
          ? List.unmodifiable(todaySymptoms)
          : null,
    );
  }

  final LocalDate date;

  /// What the user picked, so the message can say "not predicted yet"
  /// for a picked field with no value, and stay silent about the rest.
  final Set<PartnerField> fields;
  final DateRange? nextPeriod;

  /// The cycle day while the period is on; null when it is not (or not
  /// picked).
  final int? periodDay;
  final CyclePhase? phase;
  final DateRange? fertileWindow;
  final int? mood;
  final int? energy;
  final List<SymptomType>? symptoms;

  /// Worded so it does not mention periods, for a message others may see.
  final bool neutral;

  /// Adds a short, general "how to support" line.
  final bool supportLine;

  /// The user's name, only when they chose to include it.
  final String? name;

  /// Nothing picked: there is nothing to share (a name or the support line
  /// alone is not a message).
  bool get isEmpty => fields.isEmpty;

  /// On period today: the current cycle's logged bleeding covers today, or
  /// today's log has bleeding.
  static bool _onPeriod(CycleSnapshot snapshot, DayLog? todayLog) {
    final flow = todayLog?.flow;
    if (flow != null && flow != FlowLevel.none) return true;
    final current = snapshot.currentCycle;
    if (current == null || snapshot.status == EngineStatus.noData) return false;
    final end = current.periodEndDate;
    if (end != null) return snapshot.today.isWithin(current.startDate, end);
    return snapshot.cycleDay != null &&
        snapshot.cycleDay! <= snapshot.estimatedPeriodLength;
  }
}
