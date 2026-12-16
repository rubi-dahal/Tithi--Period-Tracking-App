import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/late_period.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/medications/domain/medication.dart';

/// The one thing the Today card suggests.
@immutable
sealed class NextAction {
  const NextAction();
}

/// A new user with no period logged: add one to begin.
final class StartTracking extends NextAction {
  const StartTracking();

  @override
  bool operator ==(Object other) => other is StartTracking;

  @override
  int get hashCode => (StartTracking).hashCode;
}

/// "Is your period here?" ([LatePeriod]).
final class ConfirmLate extends NextAction {
  const ConfirmLate(this.check);

  final LateCheck check;

  @override
  bool operator ==(Object other) =>
      other is ConfirmLate && other.check == check;

  @override
  int get hashCode => check.hashCode;
}

/// Log today. [logged] is true only as the last fallback, when today is
/// already logged and nothing else applies: the card then offers to edit.
final class LogToday extends NextAction {
  const LogToday({this.logged = false});

  final bool logged;

  @override
  bool operator ==(Object other) => other is LogToday && other.logged == logged;

  @override
  int get hashCode => logged.hashCode;
}

/// A medication due today that is not marked yet.
final class TakeMedication extends NextAction {
  const TakeMedication(this.medication);

  final Medication medication;

  @override
  bool operator ==(Object other) =>
      other is TakeMedication && other.medication.id == medication.id;

  @override
  int get hashCode => medication.id.hashCode;
}

/// A tip for the current phase.
final class PhaseTip extends NextAction {
  const PhaseTip(this.phase);

  final CyclePhase phase;

  @override
  bool operator ==(Object other) => other is PhaseTip && other.phase == phase;

  @override
  int get hashCode => phase.hashCode;
}

/// Picks the Today card's single suggestion, in this order:
///
/// 0. No period logged yet: add one (the new-user state).
/// 1. Confirm a late period, when "Is your period here?" is due.
/// 2. Log today, if nothing is logged yet.
/// 3. A medication due today and not yet marked (lowest id first).
/// 4. The tip for the current phase.
///
/// If none applies (today is logged, nothing is due, no phase is known,
/// for example in pregnancy mode), it offers to edit today's log.
abstract final class NextActions {
  static NextAction pick({
    required CycleSnapshot snapshot,
    required LateCheck? late,
    required bool loggedToday,
    required List<Medication> medications,
    required Set<int> markedToday,
    required LocalDate today,
  }) {
    if (snapshot.status == EngineStatus.noData) return const StartTracking();
    if (late != null) return ConfirmLate(late);
    if (!loggedToday) return const LogToday();
    final due = [
      for (final m in medications)
        if (m.id != null &&
            m.active &&
            m.isDueOn(today) &&
            !markedToday.contains(m.id))
          m,
    ]..sort((a, b) => a.id!.compareTo(b.id!));
    if (due.isNotEmpty) return TakeMedication(due.first);
    final phase = snapshot.phase;
    if (phase != null) return PhaseTip(phase);
    return const LogToday(logged: true);
  }
}
