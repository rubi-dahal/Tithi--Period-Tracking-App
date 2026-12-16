import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/baseline_predictor.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/ml/data/litert_cycle_model.dart';
import 'package:tithi/features/ml/domain/cycle_features.dart';
import 'package:tithi/features/ml/domain/cycle_model.dart';
import 'package:tithi/features/ml/domain/personalized_predictor.dart';

/// Runs on a real phone:
///   flutter test integration_test/ml_inference_test.dart
/// Loads the bundled model from the app's assets with the real LiteRT
/// runtime, checks a few known outputs and measures inference time.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the bundled model loads, is correct and fast on the phone', (
    tester,
  ) async {
    final loaded = await loadCycleModel(
      (asset) async => (await rootBundle.load(asset)).buffer.asUint8List(),
    );
    expect(loaded, isNotNull, reason: 'model or metadata failed to load');
    final model = loaded!.model;
    final meta = ModelMetadata.fromJson(
      jsonDecode(await rootBundle.loadString(ModelAssets.metadata))
          as Map<String, Object?>,
    );
    expect(meta.featureVersion, CycleFeatures.version);
    final size = (await rootBundle.load(ModelAssets.model)).lengthInBytes;
    expect(size, lessThan(2 * 1024 * 1024));

    // A logged ovulation signal must pull the prediction toward it.
    final predictor = PersonalizedPredictor(model: model, gate: meta.gate);
    PeriodPrediction predict(int? signal) => predictor.predict(
      PredictorInput(
        lastPeriodStart: LocalDate(2026, 12, 1),
        usedCycleLengths: const [30, 38, 33, 41, 35, 36],
        typicalCycleLength: 30,
        ovulationSignalDay: signal,
        lutealHistory: const [13, 13],
      ),
    );
    expect(predict(14).source, PredictionSource.personalized);
    expect(predict(14).predictedCycleLength, inInclusiveRange(25, 28));
    expect(predict(30).predictedCycleLength, inInclusiveRange(41, 44));

    final features = CycleFeatures.build(
      lengths: const [28, 30, 27, 33, 29],
      baseline: 29,
      signalDay: 16,
      lutealHistory: const [14, 13],
    );
    final first = Stopwatch()..start();
    model.run(features);
    final firstMicros = first.elapsedMicroseconds;
    final times = <int>[];
    for (var i = 0; i < 200; i++) {
      final sw = Stopwatch()..start();
      model.run(features);
      times.add(sw.elapsedMicroseconds);
    }
    times.sort();
    final median = times[times.length ~/ 2];
    final p99 = times[(times.length * 0.99).floor()];
    binding.reportData = {
      'model_bytes': size,
      'first_inference_us': firstMicros,
      'median_inference_us': median,
      'p99_inference_us': p99,
    };
    // ignore: avoid_print
    print(
      'ML inference on device: first $firstMicros µs, median $median µs, '
      'p99 $p99 µs, model $size bytes',
    );
    expect(p99, lessThan(100000), reason: 'p99 must be under 100 ms');
    expect(firstMicros, lessThan(100000));
    (model as LiteRtCycleModel).close();
  });
}
