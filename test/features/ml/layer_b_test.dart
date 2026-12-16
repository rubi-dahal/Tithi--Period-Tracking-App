import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/baseline_predictor.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/ml/data/litert_cycle_model.dart';
import 'package:tithi/features/ml/domain/cycle_features.dart';
import 'package:tithi/features/ml/domain/cycle_model.dart';
import 'package:tithi/features/ml/domain/personalized_predictor.dart';

/// A model that returns a fixed output, or throws.
class _FixedModel implements CycleModel {
  _FixedModel(this.shiftDays, this.scaleDays, {this.error});

  final double shiftDays;
  final double scaleDays;
  final Object? error;
  Float32List? lastFeatures;

  @override
  ModelOutput run(Float32List features) {
    lastFeatures = features;
    if (error != null) throw error!;
    return ModelOutput(
      shift: shiftDays / 10,
      logScale: math.log(scaleDays / 10),
    );
  }
}

Uint8List _asset(String path) => File(path).readAsBytesSync();

void main() {
  final last = LocalDate(2026, 12, 1);
  PredictorInput input(
    List<int> lengths, {
    int typical = 28,
    int? signal,
    List<int> luteal = const [],
  }) => PredictorInput(
    lastPeriodStart: last,
    usedCycleLengths: lengths,
    typicalCycleLength: typical,
    ovulationSignalDay: signal,
    lutealHistory: luteal,
  );

  group('parity with the Python training code (real TFLite model)', () {
    final fixture = jsonDecode(
      File('test/fixtures/ml_parity.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final cases = (fixture['cases']! as List).cast<Map<String, Object?>>();
    late LiteRtCycleModel model;
    late ModelMetadata meta;

    setUpAll(() {
      model = LiteRtCycleModel.fromBytes(_asset(ModelAssets.model));
      meta = ModelMetadata.fromJson(
        jsonDecode(File(ModelAssets.metadata).readAsStringSync())
            as Map<String, Object?>,
      );
    });
    tearDownAll(() => model.close());

    test('the fixture covers every profile, cold start and signals', () {
      expect(cases.length, greaterThanOrEqualTo(40));
      expect(cases.map((c) => c['profile']).toSet(), {
        'regular',
        'irregular',
        'pcos',
        'perimenopause',
      });
      expect(cases.any((c) => (c['lengths']! as List).length < 3), isTrue);
      expect(cases.any((c) => c['signalDay'] != null), isTrue);
      expect(
        cases.any((c) => (c['result']! as Map)['personalized'] == true),
        isTrue,
      );
      expect(
        cases.any((c) => (c['result']! as Map)['personalized'] == false),
        isTrue,
      );
    });

    test('baseline, features, model output and final prediction match', () {
      for (final c in cases) {
        final lengths = (c['lengths']! as List).cast<int>();
        final luteal = (c['lutealHistory']! as List).cast<int>();
        final signal = c['signalDay'] as int?;
        final i = input(
          lengths,
          typical: c['typical']! as int,
          signal: signal,
          luteal: luteal,
        );
        final base = const BaselinePredictor().predict(i);
        expect(base.predictedCycleLength, c['baseline'], reason: '$c');
        expect(
          base.range.lengthInDays,
          2 * (c['baselineHalfWidth']! as int) + 1,
          reason: '$c',
        );

        final f = CycleFeatures.build(
          lengths: lengths,
          baseline: base.predictedCycleLength,
          signalDay: signal,
          lutealHistory: luteal,
        );
        final want = (c['features']! as List).cast<num>();
        for (var k = 0; k < CycleFeatures.count; k++) {
          expect(f[k], closeTo(want[k], 1e-6), reason: 'feature $k of $c');
        }

        final out = model.run(f);
        final wantOut = (c['output']! as List).cast<num>();
        expect(out.shift, closeTo(wantOut[0], 1e-5), reason: '$c');
        expect(out.logScale, closeTo(wantOut[1], 1e-5), reason: '$c');

        final p = PersonalizedPredictor(
          model: model,
          gate: meta.gate,
        ).predict(i);
        final r = c['result']! as Map<String, Object?>;
        expect(p.predictedCycleLength, r['length'], reason: '$c');
        expect(p.range.lengthInDays, 2 * (r['halfWidth']! as int) + 1);
        expect(
          p.source == PredictionSource.personalized,
          r['personalized'],
          reason: '$c',
        );
        if (r['personalized'] == false) {
          expect(p.fallbackReason?.name, r['reason'], reason: '$c');
        }
      }
    });

    test('model file is under 2 MB and inference is under 100 ms', () {
      expect(_asset(ModelAssets.model).length, lessThan(2 * 1024 * 1024));
      final f = CycleFeatures.build(
        lengths: [28, 30, 27, 33, 29],
        baseline: 29,
        signalDay: 16,
        lutealHistory: [14, 13],
      );
      for (var i = 0; i < 20; i++) {
        model.run(f);
      }
      final times = <int>[];
      for (var i = 0; i < 500; i++) {
        final sw = Stopwatch()..start();
        model.run(f);
        times.add(sw.elapsedMicroseconds);
      }
      times.sort();
      final p99 = times[(times.length * 0.99).floor()];
      expect(p99, lessThan(100000), reason: 'p99 $p99 µs');
    });

    test('the shipped metadata matches the app', () {
      expect(meta.featureVersion, CycleFeatures.version);
      expect(meta.features, CycleFeatures.count);
      expect(meta.gate.minCycles, 3);
      expect(meta.gate.maxScaleDays, 5.0);
    });

    test('a logged ovulation signal moves the prediction toward it', () {
      final lengths = [30, 38, 33, 41, 35, 36];
      final p = PersonalizedPredictor(model: model, gate: meta.gate);
      final without = p.predict(input(lengths, luteal: [13, 13, 14]));
      final early = p.predict(input(lengths, signal: 14, luteal: [13, 13]));
      final late = p.predict(input(lengths, signal: 30, luteal: [13, 13]));
      expect(early.source, PredictionSource.personalized);
      expect(early.predictedCycleLength, inInclusiveRange(25, 28));
      expect(late.predictedCycleLength, inInclusiveRange(41, 44));
      expect(early.basis.usedOvulationSignal, isTrue);
      expect(early.basis.lutealDays, 13);
      expect(without.basis.usedOvulationSignal, isFalse);
      expect(
        early.range.lengthInDays,
        lessThan(without.range.lengthInDays),
        reason: 'a signal makes the model surer',
      );
    });
  });

  group('safe fallback to the baseline', () {
    final regular = [28, 29, 28, 30, 28];
    final base = const BaselinePredictor().predict(input(regular));

    void expectFallback(PeriodPrediction p, FallbackReason reason) {
      expect(p.source, PredictionSource.baseline);
      expect(p.fallbackReason, reason);
      expect(p.range, base.range);
      expect(p.expected, base.expected);
      expect(p.confidence, base.confidence);
    }

    test('no model loaded', () {
      expectFallback(
        const PersonalizedPredictor(model: null).predict(input(regular)),
        FallbackReason.unavailable,
      );
    });

    test('the model throws: baseline, and the error is reported', () {
      final errors = <Object>[];
      final p = PersonalizedPredictor(
        model: _FixedModel(0, 1, error: StateError('boom')),
        onError: (e, _) => errors.add(e),
      ).predict(input(regular));
      expectFallback(p, FallbackReason.error);
      expect(errors.single, isA<StateError>());
    });

    test('low confidence (typical error above 5 days)', () {
      expectFallback(
        PersonalizedPredictor(model: _FixedModel(2, 5.01))
            .predict(input(regular)),
        FallbackReason.lowConfidence,
      );
    });

    test('implausible: not a number, or a correction over 30 days', () {
      expectFallback(
        PersonalizedPredictor(model: _FixedModel(double.nan, 1))
            .predict(input(regular)),
        FallbackReason.implausible,
      );
      expectFallback(
        PersonalizedPredictor(model: _FixedModel(double.infinity, 1))
            .predict(input(regular)),
        FallbackReason.implausible,
      );
      expectFallback(
        PersonalizedPredictor(model: _FixedModel(31, 1))
            .predict(input(regular)),
        FallbackReason.implausible,
      );
    });

    test('cold start: fewer than 3 cycles never run the model', () {
      final model = _FixedModel(5, 1);
      for (final lengths in [
        <int>[],
        [30],
        [30, 32],
      ]) {
        final p = PersonalizedPredictor(model: model).predict(input(lengths));
        expect(p.source, PredictionSource.baseline);
        expect(p.fallbackReason, FallbackReason.coldStart);
        expect(p.basis.isColdStart, isTrue);
      }
      expect(model.lastFeatures, isNull);
    });

    test('a confident model is used: shift, range and confidence', () {
      final model = _FixedModel(2.4, 1.2);
      final p = PersonalizedPredictor(model: model).predict(input(regular));
      expect(p.source, PredictionSource.personalized);
      expect(p.fallbackReason, isNull);
      expect(p.predictedCycleLength, base.predictedCycleLength + 2);
      expect(p.expected, last.addDays(base.predictedCycleLength + 2));
      expect(p.range.lengthInDays, 2 * 2 + 1); // ceil(1.6 × 1.2) = 2
      expect(p.confidence, Confidence.high);
      expect(model.lastFeatures!.length, CycleFeatures.count);
      expect(
        PersonalizedPredictor(model: _FixedModel(0, 2.5))
            .predict(input(regular))
            .confidence,
        Confidence.medium,
      );
      expect(
        PersonalizedPredictor(model: _FixedModel(0, 4))
            .predict(input(regular))
            .confidence,
        Confidence.low,
      );
    });

    test('the range never exceeds ±14 days or a length outside 15–180', () {
      final p = PersonalizedPredictor(
        model: _FixedModel(-30, 5),
        gate: const ModelGate(maxScaleDays: 20),
      ).predict(input([20, 20, 20]));
      expect(p.predictedCycleLength, 15);
      final wide = PersonalizedPredictor(
        model: _FixedModel(0, 12),
        gate: const ModelGate(maxScaleDays: 20),
      ).predict(input(regular));
      expect(wide.range.lengthInDays, 29);
    });
  });

  group('loading the model', () {
    Future<Uint8List> Function(String) reader(Map<String, Uint8List> files) =>
        (asset) async => files[asset] ?? (throw StateError('missing $asset'));
    final goodMeta = utf8.encode(
      jsonEncode({
        'version': 1,
        'featureVersion': 1,
        'features': 14,
        'gate': {'minCycles': 3, 'maxScaleDays': 4.0, 'maxShiftDays': 25},
      }),
    );

    test('the real bundled files load', () async {
      final loaded = await loadCycleModel((a) async => _asset(a));
      expect(loaded, isNotNull);
      expect(loaded!.metadata.version, greaterThanOrEqualTo(1));
      (loaded.model as LiteRtCycleModel).close();
    });

    test('custom gate values come from the metadata', () async {
      final loaded = await loadCycleModel(
        reader({
          ModelAssets.metadata: goodMeta,
          ModelAssets.model: Uint8List(1),
        }),
        create: (_) => _FixedModel(0, 1),
      );
      expect(loaded!.metadata.gate.maxScaleDays, 4.0);
      expect(loaded.metadata.gate.maxShiftDays, 25.0);
    });

    test(
      'missing files, wrong feature version or a bad model give null',
      () async {
        final errors = <Object>[];
        void onError(Object e, StackTrace _) => errors.add(e);

        expect(await loadCycleModel(reader({}), onError: onError), isNull);
        final wrongVersion = utf8.encode(
          jsonEncode({
            'version': 2,
            'featureVersion': 2,
            'features': 20,
            'gate': {'minCycles': 3, 'maxScaleDays': 5, 'maxShiftDays': 30},
          }),
        );
        expect(
          await loadCycleModel(
            reader({
              ModelAssets.metadata: wrongVersion,
              ModelAssets.model: _asset(ModelAssets.model),
            }),
            onError: onError,
          ),
          isNull,
        );
        expect(
          await loadCycleModel(
            reader({
              ModelAssets.metadata: utf8.encode('{"version": 1}'),
              ModelAssets.model: _asset(ModelAssets.model),
            }),
            onError: onError,
          ),
          isNull,
        );
        expect(
          await loadCycleModel(
            reader({
              ModelAssets.metadata: goodMeta,
              ModelAssets.model: Uint8List.fromList([1, 2, 3, 4]),
            }),
            onError: onError,
          ),
          isNull,
        );
        expect(errors, hasLength(4));
        expect(errors[1], isA<FormatException>());
      },
    );

    test('a model with the wrong input size is rejected', () {
      expect(
        () =>
            LiteRtCycleModel.fromBytes(_asset(ModelAssets.model))
                .run(Float32List(3)),
        throwsArgumentError,
      );
    });
  });
}
