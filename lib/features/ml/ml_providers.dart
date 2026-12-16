import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/ml/data/litert_cycle_model.dart';
import 'package:tithi/features/ml/domain/ovulation_detector.dart';

/// The bundled personal model, or null while loading or when it cannot be
/// used. The cycle engine falls back to the baseline whenever this is null.
final cycleModelProvider = FutureProvider<LoadedModel?>(
  (ref) => loadCycleModel(
    (asset) async => (await rootBundle.load(asset)).buffer.asUint8List(),
    onError: (e, st) => debugPrint('Personal model not loaded: $e'),
  ),
);

/// How far back fertility signs are read: enough for the last 12 cycles.
const int ovulationLookbackDays = 12 * 45;

/// Ovulation days estimated from logged ovulation tests and temperatures.
/// Empty while loading, so predictions never wait for it.
final ovulationDatesProvider = Provider<List<LocalDate>>((ref) {
  final cycles = ref.watch(cyclesProvider).value;
  if (cycles == null || cycles.isEmpty) return const [];
  final today = ref.watch(todayProvider);
  final logs = ref
      .watch(
        dayLogsInRangeProvider((today.addDays(-ovulationLookbackDays), today)),
      )
      .value;
  if (logs == null) return const [];
  return OvulationDetector.detect(
    [for (final c in cycles) c.startDate],
    [
      for (final l in logs)
        if (l.ovulationTest != null || l.bbtCelsius != null) l,
    ],
  );
});
