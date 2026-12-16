import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:tithi/features/ml/domain/cycle_features.dart';

/// Raw output of the Layer B network.
@immutable
class ModelOutput {
  const ModelOutput({required this.shift, required this.logScale});

  /// Correction to the baseline, in units of [CycleFeatures.scaleDays].
  final double shift;

  /// Natural log of the Laplace scale (typical error), same units.
  final double logScale;
}

/// The personal cycle-length model. The app runs a TFLite file through
/// LiteRT (see `LiteRtCycleModel`); tests can use any implementation.
abstract interface class CycleModel {
  /// [features] has [CycleFeatures.count] values. May throw.
  ModelOutput run(Float32List features);
}

/// When the app may use the model's answer. Comes from the model's
/// metadata file, so a retrained model can tighten it.
@immutable
class ModelGate {
  const ModelGate({
    this.minCycles = 3,
    this.maxScaleDays = 5.0,
    this.maxShiftDays = 30.0,
  });

  factory ModelGate.fromJson(Map<String, Object?> json) => ModelGate(
    minCycles: (json['minCycles']! as num).toInt(),
    maxScaleDays: (json['maxScaleDays']! as num).toDouble(),
    maxShiftDays: (json['maxShiftDays']! as num).toDouble(),
  );

  /// Cold start: fewer cycles than this always use the baseline.
  final int minCycles;

  /// The model is used only when its typical error is at most this.
  final double maxScaleDays;

  /// A larger correction than this is treated as a broken output.
  final double maxShiftDays;
}

/// The metadata shipped next to the model (`assets/ml/cycle_model.json`).
@immutable
class ModelMetadata {
  const ModelMetadata({
    required this.version,
    required this.featureVersion,
    required this.features,
    required this.gate,
  });

  /// Throws [FormatException] when the file does not describe a model this
  /// app version can feed.
  factory ModelMetadata.fromJson(Map<String, Object?> json) {
    try {
      final meta = ModelMetadata(
        version: (json['version']! as num).toInt(),
        featureVersion: (json['featureVersion']! as num).toInt(),
        features: (json['features']! as num).toInt(),
        gate: ModelGate.fromJson(json['gate']! as Map<String, Object?>),
      );
      if (meta.featureVersion != CycleFeatures.version ||
          meta.features != CycleFeatures.count) {
        throw FormatException(
          'model expects feature version ${meta.featureVersion} '
          '(${meta.features} features); the app builds version '
          '${CycleFeatures.version} (${CycleFeatures.count})',
        );
      }
      return meta;
    } on FormatException {
      rethrow;
    } on Object catch (e) {
      throw FormatException('invalid model metadata: $e');
    }
  }

  final int version;
  final int featureVersion;
  final int features;
  final ModelGate gate;
}
