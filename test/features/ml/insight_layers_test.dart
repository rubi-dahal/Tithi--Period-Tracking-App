import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/ml/domain/anomaly_detector.dart';
import 'package:tithi/features/ml/domain/correlation_engine.dart';
import 'package:tithi/features/ml/domain/mood_forecast.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

final origin = LocalDate(2025, 1, 1);

/// Cycles with these lengths (the last one is the current, unfinished
/// cycle), each with a period of [periods] days (5 if not given).
List<Cycle> cyclesOf(List<int> lengths, {List<int>? periods}) {
  final out = <Cycle>[];
  var start = origin;
  for (var i = 0; i <= lengths.length; i++) {
    final p = periods == null || i >= periods.length ? 5 : periods[i];
    out.add(
      Cycle(id: i + 1, startDate: start, periodEndDate: start.addDays(p - 1)),
    );
    if (i < lengths.length) start = start.addDays(lengths[i]);
  }
  return out;
}

List<CycleSample> samplesOf(List<Cycle> cycles) =>
    CycleEngine.buildSamples(cycles, const []);

T ready<T>(InsightResult<T> r) => switch (r) {
  Ready(:final value) => value,
  NeedsMoreData(:final have, :final need) => throw TestFailure(
    'needs more data: $have of $need',
  ),
};

({int have, int need}) needs<T>(InsightResult<T> r) => switch (r) {
  NeedsMoreData(:final have, :final need) => (have: have, need: need),
  Ready() => throw TestFailure('expected "needs more data"'),
};

void main() {
  group('Layer C: unusual for you', () {
    InsightResult<List<Anomaly>> run(
      List<int> lengths, {
      List<int>? periods,
      List<DayLog> logs = const [],
    }) {
      final cycles = cyclesOf(lengths, periods: periods);
      return AnomalyDetector.detect(
        samples: samplesOf(cycles),
        cycles: cycles,
        dayLogs: logs,
      );
    }

    test('fewer than 6 earlier cycles: needs more data', () {
      expect(needs(run([28, 29, 28, 30, 28])), (have: 5, need: 6));
    });

    test('a long cycle after steady ones is flagged with the usual range', () {
      final found = ready(run([28, 29, 28, 30, 28, 29, 28, 45]));
      final a = found.single;
      expect(a.metric, AnomalyMetric.cycleLength);
      expect(a.value, 45);
      expect(a.higher, isTrue);
      expect((a.usualLow, a.usualHigh), (28, 29));
      expect(a.basedOn, 7);
      expect(a.confidence, Confidence.low);
    });

    test('a much shorter cycle is flagged too', () {
      final a = ready(run([28, 29, 28, 30, 28, 29, 28, 21])).single;
      expect(a.higher, isFalse);
      expect(a.value, 21);
    });

    test('small differences are not flagged (fence and minimum days)', () {
      expect(ready(run([28, 29, 28, 30, 28, 29, 28, 31])), isEmpty);
      // Beyond the fence (32) but only 4 days from the median (29).
      expect(ready(run([28, 29, 29, 29, 29, 29, 29, 33])), isEmpty);
    });

    test('irregular histories need a bigger difference', () {
      final varied = [26, 35, 29, 40, 31, 37, 28];
      expect(ready(run([...varied, 44])), isEmpty);
      expect(ready(run([...varied, 70])).single.value, 70);
    });

    test('a long period is flagged; a short one is not', () {
      final periods = [5, 5, 4, 5, 5, 6, 5, 9];
      final found = ready(run([28, 28, 28, 28, 28, 28, 28], periods: periods));
      expect(found.single.metric, AnomalyMetric.periodLength);
      expect(found.single.value, 9);
      expect(
        ready(
          run([28, 28, 28, 28, 28, 28, 28], periods: [5, 5, 5, 5, 5, 5, 5, 2]),
        ),
        isEmpty,
      );
    });

    test('more heavy days than usual, only when flow was logged', () {
      final lengths = [28, 28, 28, 28, 28, 28, 28];
      final cycles = cyclesOf(lengths);
      final logs = <DayLog>[
        for (final c in cycles)
          for (var d = 0; d < 5; d++)
            DayLog(
              date: c.startDate.addDays(d),
              flow: c == cycles.last
                  ? (d < 4 ? FlowLevel.heavy : FlowLevel.light)
                  : (d == 0 ? FlowLevel.heavy : FlowLevel.medium),
            ),
      ];
      final found = ready(run(lengths, logs: logs));
      expect(found.single.metric, AnomalyMetric.heavyDays);
      expect(found.single.value, 4);
      expect((found.single.usualLow, found.single.usualHigh), (1, 1));
      // One period without any flow logged: the heavy-day check is skipped.
      final partial = logs.where((l) => l.date.isAfter(origin.addDays(10)));
      expect(ready(run(lengths, logs: partial.toList())), isEmpty);
    });

    test('confidence: high with 12 earlier values and a large z-score', () {
      final a = ready(run([28, 29, 28, 30, 28, 29, 28, 29, 28, 30, 28, 29, 45]))
          .single;
      expect(a.basedOn, 12);
      expect(a.confidence, Confidence.high);
      final medium = ready(run([28, 29, 28, 30, 28, 29, 28, 29, 46])).single;
      expect(medium.confidence, Confidence.medium);
    });

    test('percentile interpolates', () {
      expect(AnomalyDetector.percentile([1, 2, 3, 4], 0.5), 2.5);
      expect(AnomalyDetector.percentile([1, 2, 3, 4], 0.25), 1.75);
      expect(() => AnomalyDetector.percentile([], 0.5), throwsArgumentError);
    });
  });

  group('Layer D: when symptoms start', () {
    const headache = SymptomType(
      id: 1,
      code: 'headache',
      category: SymptomCategory.pain,
    );
    const bloating = SymptomType(
      id: 2,
      code: 'bloating',
      category: SymptomCategory.digestion,
    );
    const acne = SymptomType(
      id: 3,
      code: 'acne',
      category: SymptomCategory.skin,
    );
    final types = [headache, bloating, acne];

    /// Five 28-day cycles, a mood logged every day.
    final cycles = cyclesOf([28, 28, 28, 28, 28]);
    final allDays = [
      for (var d = origin; d.isBefore(cycles.last.startDate); d = d.addDays(1))
        d,
    ];
    final moodLogs = [for (final d in allDays) DayLog(date: d, mood: 3)];
    SymptomLog log(LocalDate d, int id) =>
        SymptomLog(date: d, symptomTypeId: id, severity: SymptomSeverity.mild);

    test('a symptom that starts 2 days before each period', () {
      final symptoms = [
        for (final c in cycles.skip(1)) ...[
          log(c.startDate.addDays(-2), 1),
          log(c.startDate.addDays(-1), 1),
        ],
        // Bloating every day: no lead, just always there.
        for (final d in allDays) log(d, 2),
        // Acne before only 2 of 5 periods: not enough.
        log(cycles[1].startDate.addDays(-3), 3),
        log(cycles[2].startDate.addDays(-3), 3),
      ];
      final result = CorrelationEngine.symptomLeads(
        cycles: cycles,
        dayLogs: moodLogs,
        symptomLogs: symptoms,
        types: types,
      );
      final leads = ready(result);
      expect(leads.single.type, headache);
      expect(leads.single.daysBefore, 2);
      expect(leads.single.cyclesWith, 5);
      expect(leads.single.cyclesAnalyzed, 5);
      expect(leads.single.lift, double.infinity);
      expect(leads.single.confidence, Confidence.medium);
      expect((result as Ready).basedOn, 5);
    });

    test('a start that wanders from cycle to cycle is not reported', () {
      final offsets = [1, 9, 2, 8, 5];
      final symptoms = [
        for (final (i, c) in cycles.skip(1).indexed)
          log(c.startDate.addDays(-offsets[i]), 1),
      ];
      expect(
        ready(
          CorrelationEngine.symptomLeads(
            cycles: cycles,
            dayLogs: moodLogs,
            symptomLogs: symptoms,
            types: types,
          ),
        ),
        isEmpty,
      );
    });

    test('fewer than 3 cycles with enough logged days: needs more data', () {
      final sparse = moodLogs
          .where((l) => l.date.isAfter(cycles[3].startDate))
          .toList();
      expect(
        needs(
          CorrelationEngine.symptomLeads(
            cycles: cycles,
            dayLogs: sparse,
            symptomLogs: const [],
            types: types,
          ),
        ),
        (have: 2, need: 3),
      );
    });

    test('unknown symptom ids are ignored', () {
      final symptoms = [
        for (final c in cycles.skip(1)) log(c.startDate.addDays(-1), 99),
      ];
      expect(
        ready(
          CorrelationEngine.symptomLeads(
            cycles: cycles,
            dayLogs: moodLogs,
            symptomLogs: symptoms,
            types: types,
          ),
        ),
        isEmpty,
      );
    });
  });

  group('Layer D: links in the logs', () {
    List<DayLog> days(int n, DayLog Function(int i, LocalDate d) make) => [
      for (var i = 0; i < n; i++) make(i, origin.addDays(i)),
    ];

    test('more sleep with better mood and energy: a positive link', () {
      final logs = days(30, (i, d) {
        final sleep = 5.0 + i % 5;
        return DayLog(
          date: d,
          sleepHours: sleep,
          mood: (sleep - 4).round(),
          energy: i.isEven ? (sleep - 4).round() : 3,
          stress: i.isEven ? 2 : 4,
        );
      });
      final links = ready(CorrelationEngine.factorLinks(logs));
      final pairs = links.map((l) => l.pair).toList();
      expect(pairs.first, FactorPair.sleepMood);
      expect(links.first.positive, isTrue);
      expect(links.first.strong, isTrue);
      expect(links.first.days, 30);
      expect(links.first.confidence, Confidence.medium);
      expect(pairs, contains(FactorPair.sleepEnergy));
      expect(pairs, isNot(contains(FactorPair.stressMood)));
    });

    test('stress with lower mood: a negative link', () {
      final logs = days(20, (i, d) {
        final stress = 1 + i % 5;
        return DayLog(date: d, stress: stress, mood: 6 - stress);
      });
      final link = ready(CorrelationEngine.factorLinks(logs)).single;
      expect(link.pair, FactorPair.stressMood);
      expect(link.positive, isFalse);
      expect(link.confidence, Confidence.low);
    });

    test('fewer than 14 days with both: needs more data', () {
      final logs = days(10, (i, d) => DayLog(date: d, sleepHours: 7, mood: 3));
      expect(needs(CorrelationEngine.factorLinks(logs)), (have: 10, need: 14));
    });

    test('nothing that varies together: no links', () {
      final logs = days(
        20,
        (i, d) => DayLog(date: d, sleepHours: 7.0 + i % 2, mood: 3),
      );
      expect(ready(CorrelationEngine.factorLinks(logs)), isEmpty);
      expect(CorrelationEngine.pearson([1, 1, 1], [1, 2, 3]), isNull);
      expect(CorrelationEngine.pearson([1, 2, 3], [2, 4, 6]), closeTo(1, 1e-9));
    });
  });

  group('Layer E: mood and energy forecast', () {
    final lengths = [28, 28, 28, 28, 28];
    final cycles = cyclesOf(lengths);
    final current = cycles.last.startDate;

    CycleSnapshot snapshotOn(LocalDate today) =>
        const CycleEngine().analyze(EngineInput(cycles: cycles, today: today));

    /// Mood by day: low in the 5 days before each period, otherwise good.
    List<DayLog> patterned() => [
      for (final c in cycles.take(cycles.length - 1))
        for (var d = 0; d < 28; d++)
          DayLog(
            date: c.startDate.addDays(d),
            mood: d >= 23 ? 2 : (d < 5 ? 3 : 4),
            energy: (c.startDate.addDays(d).epochDay * 7919 % 11).isEven
                ? 2
                : 4,
          ),
    ];

    test('a phase pattern forecasts low days before the next period', () {
      final today = current.addDays(14);
      final result = MoodForecaster.forecast(
        metric: ForecastMetric.mood,
        cycles: cycles,
        dayLogs: patterned(),
        snapshot: snapshotOn(today),
        typicalPeriodLength: 5,
      );
      final f = ready(result);
      expect(f.days, hasLength(MoodForecaster.horizonDays));
      expect(f.days.first.date, today.addDays(1));
      expect(f.lowDays, isNotEmpty);
      for (final d in f.lowDays) {
        expect(d.bin, anyOf(CycleBin.premenstrual, CycleBin.menstrual));
      }
      // Days 24-28 of this cycle (Dec 24 is day 24) are premenstrual.
      expect(
        f.days.where((d) => d.bin == CycleBin.premenstrual).map((d) => d.date),
        [for (var k = 23; k < 28; k++) current.addDays(k)],
      );
      expect(f.improvement, greaterThan(0.3));
      expect(f.logs, 140);
      expect(f.cycles, 5);
      expect((result as Ready).confidence, Confidence.high);
    });

    test('logs with no phase pattern do not beat the average: no forecast', () {
      final result = MoodForecaster.forecast(
        metric: ForecastMetric.energy,
        cycles: cycles,
        dayLogs: patterned(),
        snapshot: snapshotOn(current.addDays(3)),
        typicalPeriodLength: 5,
      );
      expect(result, isA<NeedsMoreData<MoodForecast>>());
    });

    test('too few logs or cycles: needs more data', () {
      final few = patterned().take(15).toList();
      expect(
        needs(
          MoodForecaster.forecast(
            metric: ForecastMetric.mood,
            cycles: cycles,
            dayLogs: few,
            snapshot: snapshotOn(current.addDays(3)),
            typicalPeriodLength: 5,
          ),
        ),
        (have: 15, need: 20),
      );
      final twoCycles = patterned().take(56).toList();
      expect(
        MoodForecaster.forecast(
          metric: ForecastMetric.mood,
          cycles: cycles,
          dayLogs: twoCycles,
          snapshot: snapshotOn(current.addDays(3)),
          typicalPeriodLength: 5,
        ),
        isA<NeedsMoreData<MoodForecast>>(),
      );
    });

    test('history bins: menstrual, ovulatory, premenstrual', () {
      final h = MoodForecaster.history(
        metric: ForecastMetric.mood,
        cycles: cycles,
        dayLogs: patterned(),
        typicalPeriodLength: 5,
      );
      final firstCycle = h.where((p) => p.cycle == 0).toList();
      expect(firstCycle, hasLength(28));
      expect(firstCycle.first.bin, CycleBin.menstrual);
      expect(firstCycle.last.bin, CycleBin.premenstrual);
      expect(firstCycle[14].bin, CycleBin.ovulatory);
    });

    test('paused predictions: nothing to forecast', () {
      final paused = const CycleEngine().analyze(
        EngineInput(
          cycles: cycles,
          today: current.addDays(3),
          lifeStage: LifeStage.pregnancy,
        ),
      );
      expect(
        MoodForecaster.forecast(
          metric: ForecastMetric.mood,
          cycles: cycles,
          dayLogs: patterned(),
          snapshot: paused,
          typicalPeriodLength: 5,
        ),
        isA<NeedsMoreData<MoodForecast>>(),
      );
    });
  });
}
