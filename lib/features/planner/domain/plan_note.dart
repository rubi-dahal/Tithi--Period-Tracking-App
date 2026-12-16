import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/planner/domain/phase_forecast.dart';

enum PlanNoteKind { period, fertile }

/// A soft note for the Add plan form: the picked day may fall in a
/// predicted period or the estimated fertile window. It never blocks
/// saving, and it is only ever shown inside the form.
@immutable
class PlanNote {
  const PlanNote(this.kind, {required this.rough});

  final PlanNoteKind kind;

  /// Low confidence, or a cycle projected past the next prediction: the
  /// form adds "This is a rough estimate."
  final bool rough;

  /// The note for [date], or null. Only while predictions are active (as
  /// for the rest of the planner); a period wins over the fertile window.
  static PlanNote? forDate(CycleSnapshot snapshot, LocalDate date) {
    final next = snapshot.nextPeriod;
    final day = PhaseForecast.on(snapshot, date);
    if (day == null || next == null) return null;
    final rough = day.projected || next.confidence == Confidence.low;
    final inStartRange = date.isWithin(next.range.start, next.range.end);
    if (day.periodLikely || inStartRange) {
      return PlanNote(PlanNoteKind.period, rough: rough);
    }
    if (day.fertile) return PlanNote(PlanNoteKind.fertile, rough: rough);
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is PlanNote && other.kind == kind && other.rough == rough;

  @override
  int get hashCode => Object.hash(kind, rough);

  @override
  String toString() => 'PlanNote(${kind.name}, rough: $rough)';
}
