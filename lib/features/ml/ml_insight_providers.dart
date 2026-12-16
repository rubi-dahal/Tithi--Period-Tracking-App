import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/insights_providers.dart';
import 'package:tithi/features/ml/domain/anomaly_detector.dart';
import 'package:tithi/features/ml/domain/assistant.dart';
import 'package:tithi/features/ml/domain/correlation_engine.dart';
import 'package:tithi/features/ml/domain/mood_forecast.dart';

/// Layer C: the latest cycle or period compared with the user's own range.
/// Null while loading.
final anomaliesProvider = Provider<InsightResult<List<Anomaly>>?>((ref) {
  final today = ref.watch(todayProvider);
  final range = (today.addDays(-insightLookbackDays * 2), today);
  final cycles = ref.watch(cyclesProvider).value;
  final snapshot = ref.watch(cycleSnapshotProvider).value;
  final logs = ref.watch(dayLogsInRangeProvider(range)).value;
  if (cycles == null || snapshot == null || logs == null) return null;
  return AnomalyDetector.detect(
    samples: snapshot.samples,
    cycles: cycles,
    dayLogs: logs,
  );
});

/// Layer D: when symptoms start before the period. Null while loading.
final symptomLeadsProvider = Provider<InsightResult<List<SymptomLead>>?>((ref) {
  final today = ref.watch(todayProvider);
  final range = (today.addDays(-insightLookbackDays), today);
  final cycles = ref.watch(cyclesProvider).value;
  final logs = ref.watch(dayLogsInRangeProvider(range)).value;
  final symptoms = ref.watch(symptomLogsInRangeProvider(range)).value;
  final types = ref.watch(symptomTypesProvider).value;
  if (cycles == null || logs == null || symptoms == null || types == null) {
    return null;
  }
  return CorrelationEngine.symptomLeads(
    cycles: cycles,
    dayLogs: logs,
    symptomLogs: symptoms,
    types: types,
  );
});

/// Layer D: links between sleep, stress, mood and energy. Null while
/// loading.
final factorLinksProvider = Provider<InsightResult<List<FactorLink>>?>((ref) {
  final today = ref.watch(todayProvider);
  final logs = ref
      .watch(
        dayLogsInRangeProvider((today.addDays(-insightLookbackDays), today)),
      )
      .value;
  return logs == null ? null : CorrelationEngine.factorLinks(logs);
});

/// Layer E: mood or energy for the next 2 weeks. Null while loading.
final moodForecastProvider =
    Provider.family<InsightResult<MoodForecast>?, ForecastMetric>((
      ref,
      metric,
    ) {
      final today = ref.watch(todayProvider);
      final range = (today.addDays(-insightLookbackDays), today);
      final settings = ref.watch(settingsProvider).value;
      final cycles = ref.watch(cyclesProvider).value;
      final snapshot = ref.watch(cycleSnapshotProvider).value;
      final logs = ref.watch(dayLogsInRangeProvider(range)).value;
      if (settings == null ||
          cycles == null ||
          snapshot == null ||
          logs == null) {
        return null;
      }
      return MoodForecaster.forecast(
        metric: metric,
        cycles: cycles,
        dayLogs: logs,
        snapshot: snapshot,
        typicalPeriodLength: settings.averagePeriodLength,
      );
    });

/// Everything Ask Tithi may use. Null while the cycle picture loads.
final assistantContextProvider = Provider<AssistantContext?>((ref) {
  final snapshot = ref.watch(cycleSnapshotProvider).value;
  if (snapshot == null) return null;
  return AssistantContext(
    snapshot: snapshot,
    patterns: ref.watch(patternReportProvider),
    anomalies: ref.watch(anomaliesProvider),
    leads: ref.watch(symptomLeadsProvider),
    links: ref.watch(factorLinksProvider),
    moodForecast: ref.watch(moodForecastProvider(ForecastMetric.mood)),
    energyForecast: ref.watch(moodForecastProvider(ForecastMetric.energy)),
    pms: ref.watch(pmsReportProvider),
  );
});
