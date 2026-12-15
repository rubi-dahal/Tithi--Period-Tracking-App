import 'dart:math' as math;

/// Small, dependency-free statistics used by the cycle engine.
abstract final class Stats {
  static double mean(List<num> xs) {
    if (xs.isEmpty) throw ArgumentError('mean of an empty list');
    var sum = 0.0;
    for (final x in xs) {
      sum += x;
    }
    return sum / xs.length;
  }

  /// Sample standard deviation (n − 1). Null for fewer than 2 values.
  static double? sampleStdDev(List<num> xs) {
    if (xs.length < 2) return null;
    final m = mean(xs);
    var ss = 0.0;
    for (final x in xs) {
      ss += (x - m) * (x - m);
    }
    return math.sqrt(ss / (xs.length - 1));
  }

  static double median(List<num> xs) {
    if (xs.isEmpty) throw ArgumentError('median of an empty list');
    final sorted = [...xs]..sort();
    final mid = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[mid].toDouble()
        : (sorted[mid - 1] + sorted[mid]) / 2;
  }

  /// Weighted mean where `xs[i]` has weight `weights[i]`.
  static double weightedMean(List<num> xs, List<num> weights) {
    if (xs.length != weights.length || xs.isEmpty) {
      throw ArgumentError('xs and weights must be non-empty and equal length');
    }
    var num = 0.0;
    var den = 0.0;
    for (var i = 0; i < xs.length; i++) {
      num += xs[i] * weights[i];
      den += weights[i];
    }
    if (den == 0) throw ArgumentError('weights sum to zero');
    return num / den;
  }

  /// Coefficient of variation (sd / mean); null for fewer than 2 values.
  static double? coefficientOfVariation(List<num> xs) {
    final sd = sampleStdDev(xs);
    if (sd == null) return null;
    final m = mean(xs);
    return m == 0 ? null : sd / m;
  }
}
