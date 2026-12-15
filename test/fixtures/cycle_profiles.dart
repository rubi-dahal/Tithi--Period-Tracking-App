import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';

/// Builds period starts from a first start date and a list of cycle lengths.
/// `lengths.length + 1` cycles are returned (the last one is the current).
List<Cycle> cyclesFrom(
  LocalDate firstStart,
  List<int> lengths, {
  int periodLength = 5,
}) {
  final cycles = <Cycle>[];
  var start = firstStart;
  for (var i = 0; i <= lengths.length; i++) {
    cycles.add(
      Cycle(
        id: i + 1,
        startDate: start,
        periodEndDate: start.addDays(periodLength - 1),
      ),
    );
    if (i < lengths.length) start = start.addDays(lengths[i]);
  }
  return cycles;
}

/// Named profiles used to test fairness across cycle types, not only the
/// textbook 28-day cycle. Lengths are oldest first.
abstract final class CycleProfiles {
  static const regular28 = [28, 28, 28, 28, 28, 28];
  static const regularNoisy = [27, 29, 28, 28, 27, 29, 28];
  static const short = [22, 23, 21, 22, 24, 22];
  static const long = [37, 38, 36, 39, 37, 38];
  static const irregular = [26, 34, 29, 41, 25, 31];
  static const pcosLike = [35, 52, 41, 60, 38, 75];
  static const perimenopausal = [26, 24, 23, 45, 22, 60, 21];

  static const all = <String, List<int>>{
    'regular28': regular28,
    'regularNoisy': regularNoisy,
    'short': short,
    'long': long,
    'irregular': irregular,
    'pcosLike': pcosLike,
    'perimenopausal': perimenopausal,
  };
}
