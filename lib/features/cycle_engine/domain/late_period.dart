import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/medications/domain/medication.dart';

/// "Is your period here?": when to ask, and when to add the calm "cycles
/// can be late for many reasons" card. Pure, so every rule is unit-tested.
///
/// The question comes once today is past the end of the predicted range,
/// plus the condition mode's grace days (PCOS and perimenopause already
/// widen it), plus a margin that grows as the prediction gets less sure:
///
/// | Prediction | Extra days after the range |
/// |---|---|
/// | High confidence, regular cycles | 0 |
/// | Medium confidence | 2 |
/// | Low confidence, or irregular cycles | 4 |
///
/// The info card joins the question at [infoDays] days past the expected
/// date ([infoDaysUnsure] at low confidence or with irregular cycles).
///
/// Never asked while predictions are paused or off (pregnancy, postpartum,
/// menopause), with no period logged, or while a patch, ring or injection
/// is an active medication: hormonal contraception changes or stops
/// bleeding, so "late" means little. (A "pill" is not counted: in Tithi it
/// can be any tablet.)
abstract final class LatePeriod {
  static const int marginMedium = 2;
  static const int marginUnsure = 4;
  static const int infoDays = 7;
  static const int infoDaysUnsure = 10;

  /// How long "Not yet" waits before asking again.
  static const int notYetDays = 2;

  /// How long "Remind me tomorrow" waits.
  static const int tomorrowDays = 1;

  static const Set<MedicationKind> hormonalKinds = {
    MedicationKind.patch,
    MedicationKind.ring,
    MedicationKind.injection,
  };

  /// Whether [prediction] should be treated as unsure.
  static bool unsure(PeriodPrediction prediction) =>
      prediction.confidence == Confidence.low || prediction.basis.irregular;

  /// Extra days after the predicted range before asking.
  static int margin(PeriodPrediction prediction) {
    if (unsure(prediction)) return marginUnsure;
    return prediction.confidence == Confidence.medium ? marginMedium : 0;
  }

  /// True when an active medication is a hormonal patch, ring or injection.
  static bool onHormonalContraception(List<Medication> active) =>
      active.any((m) => m.active && hormonalKinds.contains(m.kind));

  /// The first day the question may be asked for the current cycle, or
  /// null when it never applies. Used both for the card and to schedule
  /// the notification ahead of time.
  static LocalDate? firstAskDay(
    CycleSnapshot? snapshot, {
    required int graceDays,
    LocalDate? snoozedUntil,
    bool hormonal = false,
  }) {
    if (snapshot == null || hormonal) return null;
    final status = snapshot.status;
    if (status != EngineStatus.active && status != EngineStatus.late) {
      return null;
    }
    final next = snapshot.nextPeriod;
    if (next == null) return null;
    var day = next.range.end.addDays(graceDays + margin(next) + 1);
    if (snoozedUntil != null && snoozedUntil.isAfter(day)) day = snoozedUntil;
    return day;
  }

  /// What to show today, or null for nothing.
  static LateCheck? check(
    CycleSnapshot? snapshot, {
    required int graceDays,
    LocalDate? snoozedUntil,
    bool hormonal = false,
  }) {
    if (snapshot == null || snapshot.status != EngineStatus.late) return null;
    final first = firstAskDay(
      snapshot,
      graceDays: graceDays,
      snoozedUntil: snoozedUntil,
      hormonal: hormonal,
    );
    final today = snapshot.today;
    if (first == null || today.isBefore(first)) return null;
    final next = snapshot.nextPeriod!;
    final daysLate = snapshot.daysLate ?? next.expected.daysUntil(today);
    final infoAt = unsure(next) ? infoDaysUnsure : infoDays;
    return LateCheck(daysLate: daysLate, showInfo: daysLate >= infoAt);
  }

  /// The day the question comes back after "Not yet".
  static LocalDate notYet(LocalDate today) => today.addDays(notYetDays);

  /// The day the question comes back after "Remind me tomorrow".
  static LocalDate tomorrow(LocalDate today) => today.addDays(tomorrowDays);
}

/// The question is due: [daysLate] days after the expected date, with the
/// calm info card when [showInfo].
@immutable
class LateCheck {
  const LateCheck({required this.daysLate, required this.showInfo});

  final int daysLate;
  final bool showInfo;

  @override
  bool operator ==(Object other) =>
      other is LateCheck &&
      other.daysLate == daysLate &&
      other.showInfo == showInfo;

  @override
  int get hashCode => Object.hash(daysLate, showInfo);

  @override
  String toString() => 'LateCheck($daysLate days, info: $showInfo)';
}
