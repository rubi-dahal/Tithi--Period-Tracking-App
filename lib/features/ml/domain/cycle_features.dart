import 'dart:typed_data';

import 'package:tithi/features/cycle_engine/domain/stats.dart';

/// The Layer B feature vector. Mirrors `ml/tithi_ml/features.py` exactly.
/// `test/fixtures/ml_parity.json` checks both give the same numbers.
///
/// | Index | Feature |
/// |---|---|
/// | 0 | (baseline length − 28) / 10 |
/// | 1–6 | last 6 cycle lengths minus the baseline, / 10 (most recent at 6; 0 if missing) |
/// | 7 | number of cycles, up to 12, / 12 |
/// | 8 | standard deviation of the last 6 / 10 |
/// | 9 | trend of the last 6 (days per cycle) / 5 |
/// | 10 | 1 if an ovulation signal was logged this cycle |
/// | 11 | (signal day + luteal length − 1 − baseline) / 10 |
/// | 12 | 1 if the user's own luteal length is known (2+ past signals) |
/// | 13 | (luteal length − 14) / 5 |
abstract final class CycleFeatures {
  static const int version = 1;
  static const int count = 14;
  static const double scaleDays = 10;
  static const int history = 6;
  static const int defaultLuteal = 14;
  static const int minLuteal = 10;
  static const int maxLuteal = 17;
  static const int plausibleLutealMin = 7;
  static const int plausibleLutealMax = 20;

  /// Median of the last 6 plausible luteal lengths when there are 2 or
  /// more; otherwise 14 and `known: false`.
  static ({int days, bool known}) lutealEstimate(List<int> lutealHistory) {
    final usable = [
      for (final x in lutealHistory)
        if (x >= plausibleLutealMin && x <= plausibleLutealMax) x,
    ];
    final recent = usable.length <= history
        ? usable
        : usable.sublist(usable.length - history);
    if (recent.length < 2) return (days: defaultLuteal, known: false);
    final est = (Stats.median(recent) + 0.5).floor();
    return (days: est.clamp(minLuteal, maxLuteal), known: true);
  }

  /// Least-squares slope of [ys] against 0, 1, 2, …; 0 for fewer than 3.
  static double slope(List<int> ys) {
    final m = ys.length;
    if (m < 3) return 0;
    final xm = (m - 1) / 2;
    var ym = 0.0;
    for (final y in ys) {
      ym += y;
    }
    ym /= m;
    var num = 0.0;
    var den = 0.0;
    for (var i = 0; i < m; i++) {
      num += (i - xm) * (ys[i] - ym);
      den += (i - xm) * (i - xm);
    }
    return num / den;
  }

  static Float32List build({
    required List<int> lengths,
    required int baseline,
    required int? signalDay,
    required List<int> lutealHistory,
  }) {
    final f = Float64List(count);
    f[0] = (baseline - 28) / scaleDays;
    final recent = lengths.length <= history
        ? lengths
        : lengths.sublist(lengths.length - history);
    for (var i = 0; i < recent.length; i++) {
      f[history - i] = (recent[recent.length - 1 - i] - baseline) / scaleDays;
    }
    f[7] = (lengths.length < 12 ? lengths.length : 12) / 12;
    f[8] = (Stats.sampleStdDev(recent) ?? 0) / scaleDays;
    f[9] = slope(recent) / 5;
    final luteal = lutealEstimate(lutealHistory);
    if (signalDay != null) {
      f[10] = 1;
      f[11] = (signalDay + luteal.days - 1 - baseline) / scaleDays;
    }
    if (luteal.known) {
      f[12] = 1;
      f[13] = (luteal.days - defaultLuteal) / 5;
    }
    return Float32List.fromList(f);
  }
}
