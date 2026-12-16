import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

void main() {
  final first = LocalDate(2026, 1, 5);
  const headache = SymptomType(
    id: 1,
    code: 'headache',
    category: SymptomCategory.pain,
  );
  const acne = SymptomType(id: 2, code: 'acne', category: SymptomCategory.skin);
  const custom = SymptomType(
    id: 3,
    code: 'custom_3',
    category: SymptomCategory.other,
    label: 'Jaw ache',
    isCustom: true,
  );
  const types = [headache, acne, custom];

  /// Cycles of the given lengths from [first], each with a 5-day period,
  /// plus the current (unfinished) cycle.
  List<Cycle> cyclesOf(List<int> lengths, {bool periodEnds = true}) {
    final cycles = <Cycle>[];
    var start = first;
    for (final l in [...lengths, 0]) {
      cycles.add(
        Cycle(
          startDate: start,
          periodEndDate: periodEnds ? start.addDays(4) : null,
        ),
      );
      start = start.addDays(l);
    }
    return cycles;
  }

  PatternReport analyze(
    List<Cycle> cycles, {
    List<DayLog> logs = const [],
    List<SymptomLog> symptoms = const [],
  }) {
    final sorted = [...cycles]
      ..sort((a, b) => a.startDate.compareTo(b.startDate));
    return PatternDetector.analyze(
      cycles: cycles,
      samples: CycleEngine.buildSamples(sorted, const []),
      dayLogs: logs,
      symptomLogs: symptoms,
      symptomTypes: types,
      typicalPeriodLength: 5,
    );
  }

  /// (have, need) of a "needs more data" result.
  (int, int) needs(InsightResult<Object> r) => switch (r) {
    NeedsMoreData(:final have, :final need) => (have, need),
    Ready() => fail('expected NeedsMoreData, got Ready'),
  };

  /// Cycle day [day] (1-based) of cycle [index] in a run of 28-day cycles.
  LocalDate dayOf(int index, int day) => first.addDays(index * 28 + day - 1);

  SymptomLog log(SymptomType t, LocalDate d) => SymptomLog(
    date: d,
    symptomTypeId: t.id,
    severity: SymptomSeverity.moderate,
  );

  group('cycle statistics', () {
    test('fewer than 3 measured cycles: needs more data, says how much', () {
      final r = analyze(cyclesOf([28, 29])).cycleStats;
      expect(r, isA<NeedsMoreData<CycleStatsInsight>>());
      expect(needs(r), (2, 3));
    });

    test('3 cycles: low confidence; 4-5 medium; 6+ high', () {
      Confidence of(int n) =>
          (analyze(cyclesOf(List.filled(n, 28))).cycleStats
                  as Ready<CycleStatsInsight>)
              .confidence;
      expect(of(3), Confidence.low);
      expect(of(4), Confidence.medium);
      expect(of(5), Confidence.medium);
      expect(of(6), Confidence.high);
    });

    test('average, shortest, longest and period length', () {
      final r =
          analyze(cyclesOf([27, 30, 28, 29])).cycleStats
              as Ready<CycleStatsInsight>;
      expect(r.basedOn, 4);
      expect(r.value.averageLength, 29, reason: '28.5 rounds to 29');
      expect(r.value.shortest, 27);
      expect(r.value.longest, 30);
      expect(r.value.variation, 3);
      expect(r.value.irregular, isFalse);
      expect(r.value.averagePeriodLength, 5);
    });

    test('a spread of 8+ days counts as irregular', () {
      final r =
          analyze(cyclesOf([26, 34, 28])).cycleStats
              as Ready<CycleStatsInsight>;
      expect(r.value.variation, 8);
      expect(r.value.irregular, isTrue);
    });

    test('period length needs 3 finished periods', () {
      final r =
          analyze(cyclesOf([28, 28, 28], periodEnds: false)).cycleStats
              as Ready<CycleStatsInsight>;
      expect(r.value.averagePeriodLength, isNull);
    });

    test('only the most recent 12 cycles count', () {
      final r =
          analyze(cyclesOf([...List.filled(5, 40), ...List.filled(12, 28)]))
                  .cycleStats
              as Ready<CycleStatsInsight>;
      expect(r.basedOn, 12);
      expect(r.value.longest, 28);
    });

    test('cycles the user excluded do not count', () {
      final cycles = cyclesOf([28, 60, 28, 28]);
      cycles[1] = Cycle(
        startDate: cycles[1].startDate,
        periodEndDate: cycles[1].periodEndDate,
        excludeFromStats: true,
      );
      final r = analyze(cycles).cycleStats as Ready<CycleStatsInsight>;
      expect(r.basedOn, 3);
      expect(r.value.longest, 28);
    });
  });

  group('symptom timing', () {
    final cycles = cyclesOf([28, 28, 28, 28]);

    test('needs 3 finished cycles', () {
      final r = analyze(
        cyclesOf([28, 28]),
        symptoms: [log(headache, dayOf(0, 25))],
      ).symptomTimings;
      expect(r, isA<NeedsMoreData<List<SymptomTiming>>>());
      expect(needs(r), (2, 3));
    });

    test('a symptom that comes in the same phase is reported', () {
      final r =
          analyze(
                cycles,
                symptoms: [
                  // Luteal (days 17-28) in all 4 cycles, menstrual in 1.
                  for (var c = 0; c < 4; c++) ...[
                    log(headache, dayOf(c, 24)),
                    log(headache, dayOf(c, 25)),
                  ],
                  log(headache, dayOf(2, 2)),
                ],
              ).symptomTimings
              as Ready<List<SymptomTiming>>;
      final t = r.value.single;
      expect(t.type, headache);
      expect(t.phase, CyclePhase.luteal);
      expect((t.cyclesInPhase, t.cyclesWithSymptom), (4, 4));
      expect(t.confidence, Confidence.medium);
      expect(r.basedOn, 4);
    });

    test('phases: period, follicular, around ovulation, luteal', () {
      // In a 28-day cycle with a 5-day period, ovulation is estimated on
      // day 15: days 1-5 menstrual, 6-13 follicular, 14-16 ovulatory.
      CyclePhase? phaseOfDay(int day) {
        final r =
            analyze(
                  cycles,
                  symptoms: [
                    for (var c = 0; c < 3; c++) log(acne, dayOf(c, day)),
                  ],
                ).symptomTimings
                as Ready<List<SymptomTiming>>;
        return r.value.singleOrNull?.phase;
      }

      expect(phaseOfDay(1), CyclePhase.menstrual);
      expect(phaseOfDay(5), CyclePhase.menstrual);
      expect(phaseOfDay(6), CyclePhase.follicular);
      expect(phaseOfDay(13), CyclePhase.follicular);
      expect(phaseOfDay(14), CyclePhase.ovulatory);
      expect(phaseOfDay(16), CyclePhase.ovulatory);
      expect(phaseOfDay(17), CyclePhase.luteal);
      expect(phaseOfDay(28), CyclePhase.luteal);
    });

    test('seen in only 2 cycles: not reported', () {
      final r =
          analyze(
                cycles,
                symptoms: [
                  log(headache, dayOf(0, 24)),
                  log(headache, dayOf(1, 24)),
                ],
              ).symptomTimings
              as Ready<List<SymptomTiming>>;
      expect(r.value, isEmpty);
    });

    test('spread across phases: not reported', () {
      final r =
          analyze(
                cycles,
                symptoms: [
                  log(acne, dayOf(0, 2)),
                  log(acne, dayOf(1, 8)),
                  log(acne, dayOf(2, 20)),
                  log(acne, dayOf(3, 15)),
                ],
              ).symptomTimings
              as Ready<List<SymptomTiming>>;
      expect(r.value, isEmpty);
    });

    test('two phases equally often: not reported', () {
      final r =
          analyze(
                cycles,
                symptoms: [
                  for (var c = 0; c < 3; c++) ...[
                    log(acne, dayOf(c, 2)),
                    log(acne, dayOf(c, 20)),
                  ],
                ],
              ).symptomTimings
              as Ready<List<SymptomTiming>>;
      expect(r.value, isEmpty);
    });

    test('custom symptoms count; days in the current cycle do not', () {
      final r =
          analyze(
                cycles,
                symptoms: [
                  for (var c = 0; c < 3; c++) log(custom, dayOf(c, 3)),
                  // The 5th (current) cycle has no known end yet.
                  for (var d = 1; d < 5; d++) log(headache, dayOf(4, d)),
                ],
              ).symptomTimings
              as Ready<List<SymptomTiming>>;
      expect(r.value.single.type, custom);
      expect(r.value.single.confidence, Confidence.low);
    });

    test('sorted by how consistent the timing is', () {
      final r =
          analyze(
                cycles,
                symptoms: [
                  // acne: 3 of 4 cycles in luteal.
                  for (var c = 0; c < 3; c++) log(acne, dayOf(c, 22)),
                  log(acne, dayOf(3, 8)),
                  // headache: 3 of 3 menstrual.
                  for (var c = 0; c < 3; c++) log(headache, dayOf(c, 1)),
                ],
              ).symptomTimings
              as Ready<List<SymptomTiming>>;
      expect(r.value.map((t) => t.type), [headache, acne]);
    });
  });

  group('mood and energy by phase', () {
    final cycles = cyclesOf([28, 28, 28, 28]);

    List<DayLog> moods(Map<int, int> dayToMood, {int cycleCount = 3}) => [
      for (var c = 0; c < cycleCount; c++)
        for (final MapEntry(key: day, value: mood) in dayToMood.entries)
          DayLog(date: dayOf(c, day), mood: mood, energy: mood),
    ];

    test('fewer than 12 logged days: needs more data', () {
      final logs = moods({8: 4, 9: 4, 22: 2, 23: 2}, cycleCount: 2)
        ..removeLast();
      final r = analyze(cycles, logs: logs).mood;
      expect(r, isA<NeedsMoreData<PhaseAverages>>());
      expect(needs(r), (7, 12));
    });

    test('enough days but from only 1 cycle: needs more data', () {
      final logs = [
        for (var d = 6; d <= 28; d++)
          DayLog(date: dayOf(0, d), mood: d < 14 ? 4 : 2),
      ];
      expect(
        analyze(cycles, logs: logs).mood,
        isA<NeedsMoreData<PhaseAverages>>(),
      );
    });

    test('lowest and highest phases, with averages', () {
      final r =
          analyze(cycles, logs: moods({8: 4, 9: 5, 10: 4, 22: 2, 23: 2})).mood
              as Ready<PhaseAverages>;
      expect(r.basedOn, 15);
      expect(r.confidence, Confidence.low);
      expect(r.value.lowest, CyclePhase.luteal);
      expect(r.value.highest, CyclePhase.follicular);
      expect(r.value.averages[CyclePhase.follicular], closeTo(4.33, 0.01));
      expect(r.value.averages[CyclePhase.luteal], 2);
      expect(r.value.averages.containsKey(CyclePhase.menstrual), isFalse);
    });

    test('differences under half a point read as steady', () {
      final r =
          analyze(cycles, logs: moods({8: 3, 9: 3, 10: 4, 22: 3, 23: 3})).mood
              as Ready<PhaseAverages>;
      expect(r.value.lowest, isNull);
      expect(r.value.highest, isNull);
    });

    test('confidence grows with logged days and cycles', () {
      final many = moods({
        for (var d = 6; d <= 13; d++) d: 4,
        for (var d = 20; d <= 26; d++) d: 2,
      }, cycleCount: 4);
      final r = analyze(cycles, logs: many).energy as Ready<PhaseAverages>;
      expect(r.basedOn, 60);
      expect(r.confidence, Confidence.high);
    });

    test('a phase needs 3 logs to be shown', () {
      final r =
          analyze(
                cycles,
                logs: [
                  ...moods({8: 4, 9: 4, 22: 2, 23: 2}),
                  DayLog(date: dayOf(0, 2), mood: 1),
                  DayLog(date: dayOf(1, 2), mood: 1),
                ],
              ).mood
              as Ready<PhaseAverages>;
      expect(r.value.averages.containsKey(CyclePhase.menstrual), isFalse);
    });
  });
}
