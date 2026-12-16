import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/ml/domain/cycle_model.dart';
import 'package:tithi/features/ml/domain/ovulation_detector.dart';
import 'package:tithi/features/ml/domain/personalized_predictor.dart';

class _Recorder implements CycleModel {
  Float32List? features;

  @override
  ModelOutput run(Float32List f) {
    features = f;
    return ModelOutput(shift: 0, logScale: math.log(0.1));
  }
}

void main() {
  final start = LocalDate(2026, 10, 1);
  DayLog lh(int day, OvulationTestResult r) =>
      DayLog(date: start.addDays(day - 1), ovulationTest: r);

  /// Temperatures from cycle day [from], one per day.
  List<DayLog> temps(int from, List<double> values) => [
    for (var i = 0; i < values.length; i++)
      DayLog(date: start.addDays(from - 1 + i), bbtCelsius: values[i]),
  ];

  group('ovulation test', () {
    test('first positive: ovulation the next day', () {
      final logs = [
        lh(11, OvulationTestResult.negative),
        lh(13, OvulationTestResult.positive),
        lh(14, OvulationTestResult.positive),
      ];
      expect(OvulationDetector.detect([start], logs), [start.addDays(13)]);
    });

    test('a peak wins over an earlier positive', () {
      final logs = [
        lh(12, OvulationTestResult.positive),
        lh(14, OvulationTestResult.peak),
      ];
      expect(OvulationDetector.fromLh(logs), start.addDays(14));
    });

    test('only negatives: nothing', () {
      expect(
        OvulationDetector.detect(
          [start],
          [lh(12, OvulationTestResult.negative)],
        ),
        isEmpty,
      );
    });
  });

  group('temperature (3 over 6)', () {
    test('three highs after six lows: ovulation the day before the rise', () {
      final logs = temps(8, [
        36.4, 36.3, 36.4, 36.5, 36.4, 36.3, // days 8-13
        36.6, 36.7, 36.8, // days 14-16
      ]);
      expect(OvulationDetector.detect([start], logs), [start.addDays(12)]);
    });

    test('a rise under 0.2 °C does not count', () {
      final logs = temps(8, [
        36.4, 36.3, 36.4, 36.5, 36.4, 36.3, //
        36.6, 36.6, 36.6,
      ]);
      expect(OvulationDetector.fromBbt(logs), isNull);
    });

    test('exactly 0.2 °C above counts (despite floating point)', () {
      final logs = temps(8, [
        36.4, 36.4, 36.4, 36.4, 36.4, 36.4, //
        36.5, 36.5, 36.6,
      ]);
      expect(OvulationDetector.fromBbt(logs), start.addDays(12));
    });

    test('a gap inside the three highs does not count', () {
      final logs = [
        ...temps(8, [36.4, 36.3, 36.4, 36.5, 36.4, 36.3, 36.7]),
        ...temps(16, [36.8, 36.9]),
      ];
      expect(OvulationDetector.fromBbt(logs), isNull);
    });

    test('fewer than six lows, or lows spread too far back: nothing', () {
      expect(
        OvulationDetector.fromBbt(
          temps(10, [36.4, 36.3, 36.4, 36.5, 36.8, 36.9, 37.0]),
        ),
        isNull,
      );
      final spread = [
        for (final d in [1, 3, 5, 7, 9, 11])
          DayLog(date: start.addDays(d - 1), bbtCelsius: 36.3),
        ...temps(13, [36.7, 36.8, 36.9]),
      ];
      expect(OvulationDetector.fromBbt(spread), isNull);
    });

    test('an ovulation test wins when both are logged', () {
      final logs = [
        ...temps(8, [36.4, 36.3, 36.4, 36.5, 36.4, 36.3, 36.6, 36.7, 36.8]),
        lh(15, OvulationTestResult.positive),
      ];
      expect(OvulationDetector.detect([start], logs), [start.addDays(15)]);
    });
  });

  test('one estimate per cycle, each within its own cycle', () {
    final second = start.addDays(30);
    final logs = [
      lh(14, OvulationTestResult.positive),
      DayLog(date: second.addDays(15), ovulationTest: OvulationTestResult.peak),
      // The day before the next period: ovulation would fall in cycle 2.
      DayLog(
        date: second.addDays(-1),
        ovulationTest: OvulationTestResult.positive,
      ),
    ];
    expect(OvulationDetector.detect([second, start], logs), [
      start.addDays(14),
      second.addDays(16),
    ]);
    expect(OvulationDetector.detect([], logs), isEmpty);
  });

  group('the engine passes signals to the personal model', () {
    final starts = [for (var i = 0; i < 5; i++) start.addDays(30 * i)];
    final cycles = [
      for (final s in starts) Cycle(id: s.epochDay, startDate: s),
    ];
    final current = starts.last;

    test('luteal history from past cycles and today\'s signal day', () {
      final model = _Recorder();
      final engine = CycleEngine(
        predictor: PersonalizedPredictor(model: model),
      );
      final snap = engine.analyze(
        EngineInput(
          cycles: cycles,
          today: current.addDays(18),
          ovulationDates: [
            starts[1].addDays(16), // luteal 30 - 16 = 14
            starts[2].addDays(17), // 13
            starts[3].addDays(15), // 15
            current.addDays(16), // cycle day 17
          ],
        ),
      );
      expect(snap.nextPeriod!.source, PredictionSource.personalized);
      expect(snap.nextPeriod!.basis.usedOvulationSignal, isTrue);
      expect(snap.nextPeriod!.basis.lutealDays, 14);
      final f = model.features!;
      expect(f[10], 1);
      expect(f[11], closeTo((17 + 14 - 1 - 30) / 10, 1e-6));
      expect(f[12], 1);
      expect(
        CycleEngine.lutealHistory(snap.samples, [
          starts[1].addDays(16),
          starts[2].addDays(17),
          starts[3].addDays(15),
        ]),
        [14, 13, 15],
      );
    });

    test('a signal more than a day ahead of today is ignored', () {
      final model = _Recorder();
      CycleEngine(predictor: PersonalizedPredictor(model: model)).analyze(
        EngineInput(
          cycles: cycles,
          today: current.addDays(10),
          ovulationDates: [current.addDays(14)],
        ),
      );
      expect(model.features![10], 0);
    });

    test('a positive test today (ovulation tomorrow) counts', () {
      final model = _Recorder();
      CycleEngine(predictor: PersonalizedPredictor(model: model)).analyze(
        EngineInput(
          cycles: cycles,
          today: current.addDays(12),
          ovulationDates: [current.addDays(13)],
        ),
      );
      expect(model.features![10], 1);
    });
  });
}
