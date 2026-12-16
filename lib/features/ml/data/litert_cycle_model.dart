import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_litert/flutter_litert.dart';
import 'package:tithi/features/ml/domain/cycle_features.dart';
import 'package:tithi/features/ml/domain/cycle_model.dart';

/// Runs `cycle_model.tflite` with the LiteRT interpreter, on the device.
/// Inference happens on the calling thread: the model is a few KB and runs
/// in microseconds.
class LiteRtCycleModel implements CycleModel {
  LiteRtCycleModel._(this._interpreter);

  /// Throws if the bytes are not a model with one [1, 14] input and one
  /// [1, 2] output.
  factory LiteRtCycleModel.fromBytes(Uint8List bytes) {
    final interpreter = Interpreter.fromBuffer(bytes);
    try {
      final input = interpreter.getInputTensors().single.shape;
      final output = interpreter.getOutputTensors().single.shape;
      if (input.length != 2 ||
          input[1] != CycleFeatures.count ||
          output.length != 2 ||
          output[1] != 2) {
        throw FormatException('unexpected model shapes: $input -> $output');
      }
      return LiteRtCycleModel._(interpreter);
    } catch (_) {
      interpreter.close();
      rethrow;
    }
  }

  final Interpreter _interpreter;

  @override
  ModelOutput run(Float32List features) {
    if (features.length != CycleFeatures.count) {
      throw ArgumentError.value(features.length, 'features.length');
    }
    final output = [List<double>.filled(2, 0)];
    _interpreter.run([features.toList()], output);
    return ModelOutput(shift: output[0][0], logScale: output[0][1]);
  }

  void close() => _interpreter.close();
}

/// Where the bundled model lives.
abstract final class ModelAssets {
  static const String model = 'assets/ml/cycle_model.tflite';
  static const String metadata = 'assets/ml/cycle_model.json';
}

/// A loaded model plus its metadata.
typedef LoadedModel = ({CycleModel model, ModelMetadata metadata});

/// Loads the model, or returns null when anything is wrong (missing file,
/// bad metadata, a model the runtime rejects). The app then simply keeps
/// using the baseline. [read] returns an asset's bytes.
Future<LoadedModel?> loadCycleModel(
  Future<Uint8List> Function(String asset) read, {
  CycleModel Function(Uint8List bytes)? create,
  void Function(Object error, StackTrace stack)? onError,
}) async {
  try {
    final metaBytes = await read(ModelAssets.metadata);
    final meta = ModelMetadata.fromJson(
      jsonDecode(utf8.decode(metaBytes)) as Map<String, Object?>,
    );
    final bytes = await read(ModelAssets.model);
    final model = (create ?? LiteRtCycleModel.fromBytes)(bytes);
    return (model: model, metadata: meta);
  } on Object catch (e, st) {
    onError?.call(e, st);
    return null;
  }
}
