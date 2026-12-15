import 'package:meta/meta.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

enum PmsPattern {
  /// Fewer than [PmsAnalyzer.minCycles] cycles with enough logged days.
  notEnoughData,

  /// Symptoms are not clearly worse before periods.
  none,

  /// Symptoms are clearly worse in the week before periods and ease after.
  pms,

  /// Like [pms], with several symptoms including strong mood symptoms in
  /// most cycles: a pattern similar to PMDD. Only a doctor can diagnose it.
  pmddLike,
}

/// One complete cycle, scored.
@immutable
class PmsCycleScore {
  const PmsCycleScore({
    required this.cycleStart,
    required this.premenstrualMean,
    required this.postmenstrualMean,
    required this.premenstrualSymptoms,
    required this.strongMoodDays,
    required this.symptomatic,
    required this.pmddLike,
  });

  final LocalDate cycleStart;

  /// Average daily score in the 7 days before the next period.
  final double premenstrualMean;

  /// Average daily score on cycle days 4–10.
  final double postmenstrualMean;

  /// Distinct symptom codes logged in the premenstrual week (low mood from
  /// the mood scale counts as `low_mood`).
  final Set<String> premenstrualSymptoms;

  /// Premenstrual days with a core mood symptom at moderate or severe.
  final int strongMoodDays;

  final bool symptomatic;
  final bool pmddLike;
}

@immutable
class PmsReport {
  const PmsReport({
    required this.pattern,
    required this.confidence,
    required this.cyclesAnalyzed,
    required this.cyclesSymptomatic,
    required this.topSymptoms,
    required this.cycles,
  });

  final PmsPattern pattern;
  final Confidence confidence;
  final int cyclesAnalyzed;
  final int cyclesSymptomatic;

  /// Most frequent premenstrual symptoms, most frequent first (max 5).
  final List<String> topSymptoms;
  final List<PmsCycleScore> cycles;
}

/// Looks for symptoms that come in the week before periods and ease after
/// them, the way PMS and PMDD are tracked with daily ratings over at least
/// two cycles.
///
/// Per complete cycle it compares the **premenstrual week** (the 7 days
/// before the next period) with **cycle days 4–10**. A cycle is
/// symptomatic when the premenstrual score is at least [minPremenstrualMean]
/// and at least 30% higher than after the period. The pattern needs
/// [minCycles] symptomatic cycles that are also the majority of the cycles
/// with enough logs.
///
/// It is PMDD-like when, in most symptomatic cycles, the premenstrual week
/// has [pmddMinSymptoms] or more distinct symptoms, including a core mood
/// symptom at moderate or severe on [pmddMinStrongMoodDays] or more days,
/// and those mood symptoms are mostly gone after the period.
abstract final class PmsAnalyzer {
  static const int minCycles = 2;
  static const int minLoggedDaysPerWindow = 3;
  static const double minPremenstrualMean = 1.5;
  static const double minIncreaseRatio = 1.3;
  static const int pmddMinSymptoms = 5;
  static const int pmddMinStrongMoodDays = 2;

  /// Mood symptoms at the heart of PMDD.
  static const Set<String> coreMood = {
    'irritability',
    'anxiety',
    'low_mood',
    'mood_swings',
  };

  /// Every symptom that counts towards the score.
  static const Set<String> scored = {
    ...coreMood,
    'overwhelmed',
    'poor_concentration',
    'fatigue',
    'insomnia',
    'cravings',
    'bloating',
    'breast_tenderness',
    'headache',
    'joint_pain',
    'cramps',
    'back_pain',
    'acne',
  };

  static PmsReport analyze({
    required List<Cycle> cycles,
    required List<DayLog> dayLogs,
    required List<SymptomLog> symptomLogs,
    required List<SymptomType> symptomTypes,
  }) {
    final codeById = {
      for (final t in symptomTypes)
        if (scored.contains(t.code)) t.id: t.code,
    };
    // date → code → severity (1-3)
    final byDay = <LocalDate, Map<String, int>>{};
    for (final s in symptomLogs) {
      final code = codeById[s.symptomTypeId];
      if (code == null) continue;
      (byDay[s.date] ??= {})[code] = s.severity.value;
    }
    final logged = <LocalDate>{
      for (final l in dayLogs) l.date,
      for (final s in symptomLogs) s.date,
    };
    for (final l in dayLogs) {
      // Mood 1 (very low) and 2 (low) count as low mood.
      final mood = l.mood;
      if (mood != null && mood <= 2) {
        final map = byDay[l.date] ??= {};
        final fromScale = mood == 1 ? 3 : 2;
        final current = map['low_mood'] ?? 0;
        if (fromScale > current) map['low_mood'] = fromScale;
      }
    }

    final sorted = [...cycles]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final scores = <PmsCycleScore>[];
    for (var i = 0; i + 1 < sorted.length; i++) {
      final start = sorted[i].startDate;
      final next = sorted[i + 1].startDate;
      final length = start.daysUntil(next);
      // Windows must not overlap: needs at least 17 days.
      if (length < 17 || length > 90) continue;
      final post = [for (var d = 3; d <= 9; d++) start.addDays(d)];
      final pre = [for (var d = 7; d >= 1; d--) next.addDays(-d)];
      final postLogged = post.where(logged.contains).toList();
      final preLogged = pre.where(logged.contains).toList();
      if (postLogged.length < minLoggedDaysPerWindow ||
          preLogged.length < minLoggedDaysPerWindow) {
        continue;
      }
      double mean(List<LocalDate> days) =>
          days.map((d) => _dayScore(byDay[d])).fold(0.0, (a, b) => a + b) /
          days.length;
      final preMean = mean(preLogged);
      final postMean = mean(postLogged);
      final symptoms = {for (final d in preLogged) ...?byDay[d]?.keys};
      final strongMood = preLogged
          .where(
            (d) => (byDay[d] ?? const {}).entries.any(
              (e) => coreMood.contains(e.key) && e.value >= 2,
            ),
          )
          .length;
      final postCoreMean =
          postLogged
              .map(
                (d) => (byDay[d] ?? const {}).entries
                    .where((e) => coreMood.contains(e.key))
                    .fold(0, (a, e) => a + e.value),
              )
              .fold(0, (a, b) => a + b) /
          postLogged.length;
      final symptomatic =
          preMean >= minPremenstrualMean &&
          preMean >= postMean * minIncreaseRatio;
      final pmddLike =
          symptomatic &&
          symptoms.length >= pmddMinSymptoms &&
          symptoms.any(coreMood.contains) &&
          strongMood >= pmddMinStrongMoodDays &&
          postCoreMean < 1;
      scores.add(
        PmsCycleScore(
          cycleStart: start,
          premenstrualMean: preMean,
          postmenstrualMean: postMean,
          premenstrualSymptoms: symptoms,
          strongMoodDays: strongMood,
          symptomatic: symptomatic,
          pmddLike: pmddLike,
        ),
      );
    }

    final analyzed = scores.length;
    final symptomatic = scores.where((s) => s.symptomatic).toList();
    final counts = <String, int>{};
    for (final s in symptomatic) {
      for (final code in s.premenstrualSymptoms) {
        counts[code] = (counts[code] ?? 0) + 1;
      }
    }
    final top = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : a.compareTo(b);
      });

    final PmsPattern pattern;
    if (analyzed < minCycles) {
      pattern = PmsPattern.notEnoughData;
    } else if (symptomatic.length >= minCycles &&
        symptomatic.length * 2 > analyzed) {
      final pmdd = symptomatic.where((s) => s.pmddLike).length;
      pattern = pmdd >= minCycles && pmdd * 2 > symptomatic.length
          ? PmsPattern.pmddLike
          : PmsPattern.pms;
    } else {
      pattern = PmsPattern.none;
    }

    return PmsReport(
      pattern: pattern,
      confidence: analyzed >= 4
          ? Confidence.high
          : analyzed == 3
          ? Confidence.medium
          : Confidence.low,
      cyclesAnalyzed: analyzed,
      cyclesSymptomatic: symptomatic.length,
      topSymptoms: top.take(5).toList(),
      cycles: scores,
    );
  }

  /// Sum of scored symptom severities that day (0 if nothing logged).
  static double _dayScore(Map<String, int>? day) =>
      day == null ? 0 : day.values.fold(0, (a, b) => a + b).toDouble();
}
