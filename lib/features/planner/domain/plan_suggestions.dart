import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/planner/domain/phase_forecast.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';

/// Suggests days that tend to suit a kind of plan, from the expected phase.
///
/// This is general guidance (many people have more energy in the
/// follicular and ovulatory phases and want to slow down around their
/// period), not a rule. When the user's own energy logs show a different
/// pattern, their pattern wins.
abstract final class PlanSuggestions {
  static const int maxSuggestions = 3;

  /// Phases that usually suit [category], best first; empty for none.
  /// [energyOrder] is the user's own phases from most to least energy.
  static List<CyclePhase> preferredPhases(
    PlanCategory category, {
    List<CyclePhase>? energyOrder,
  }) {
    final personal = energyOrder != null && energyOrder.length >= 2
        ? energyOrder.take(2).toList()
        : null;
    return switch (category) {
      PlanCategory.workout || PlanCategory.work =>
        personal ?? const [CyclePhase.follicular, CyclePhase.ovulatory],
      PlanCategory.social =>
        personal ?? const [CyclePhase.ovulatory, CyclePhase.follicular],
      PlanCategory.selfCare => const [CyclePhase.menstrual, CyclePhase.luteal],
      PlanCategory.travel => const [
        CyclePhase.follicular,
        CyclePhase.ovulatory,
        CyclePhase.luteal,
      ],
      PlanCategory.other => const [],
    };
  }

  /// Up to [maxSuggestions] days in [forecast] (soonest first) whose phase
  /// suits [category], skipping [busy] days. Travel also avoids likely
  /// period days.
  static List<LocalDate> goodDays(
    PlanCategory category,
    List<ForecastDay?> forecast, {
    Set<LocalDate> busy = const {},
    List<CyclePhase>? energyOrder,
  }) {
    final phases = preferredPhases(category, energyOrder: energyOrder);
    if (phases.isEmpty) return const [];
    final days = [
      for (final f in forecast)
        if (f != null &&
            phases.contains(f.phase) &&
            !busy.contains(f.date) &&
            !(category == PlanCategory.travel && f.periodLikely))
          f,
    ];
    // Best-fitting phase first, then soonest.
    days.sort((a, b) {
      final byPhase = phases
          .indexOf(a.phase)
          .compareTo(phases.indexOf(b.phase));
      return byPhase != 0 ? byPhase : a.date.compareTo(b.date);
    });
    final picked = days.take(maxSuggestions).map((f) => f.date).toList()
      ..sort();
    return picked;
  }
}
