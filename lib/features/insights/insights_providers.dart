import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/features/conditions/domain/mode_advisor.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/insights/domain/pattern_detector.dart';
import 'package:tithi/features/insights/domain/pms_analyzer.dart';

/// How far back insights look. PMS needs several cycles; notes need
/// [ModeAdvisor.lookbackDays].
const int insightLookbackDays = 400;

/// Gentle notes for Today, from the mode rules and recent logs. Empty while
/// anything is still loading.
final modeNoticesProvider = Provider<List<ModeNotice>>((ref) {
  final today = ref.watch(todayProvider);
  final range = (today.addDays(-ModeAdvisor.lookbackDays), today);
  final settings = ref.watch(settingsProvider).value;
  final cycles = ref.watch(cyclesProvider).value;
  final logs = ref.watch(dayLogsInRangeProvider(range)).value;
  final symptoms = ref.watch(symptomLogsInRangeProvider(range)).value;
  final types = ref.watch(symptomTypesProvider).value;
  final pain = ref.watch(painInRangeProvider(range)).value;
  final products = ref.watch(productsInRangeProvider(range)).value;
  if (settings == null ||
      cycles == null ||
      logs == null ||
      symptoms == null ||
      types == null ||
      pain == null ||
      products == null) {
    return const [];
  }
  return ModeAdvisor.evaluate(
    AdvisorInput(
      today: today,
      rules: ref.watch(modeRulesProvider),
      lifeStage: settings.lifeStage,
      stageStartedOn: settings.stageStartedOn,
      cycles: cycles,
      dayLogs: logs,
      symptomLogs: symptoms,
      symptomTypes: types,
      painLogs: pain,
      productLogs: products,
    ),
  );
});

/// The PMS / PMDD pattern check over the last [insightLookbackDays] days;
/// null while loading.
final pmsReportProvider = Provider<PmsReport?>((ref) {
  final today = ref.watch(todayProvider);
  final range = (today.addDays(-insightLookbackDays), today);
  final cycles = ref.watch(cyclesProvider).value;
  final logs = ref.watch(dayLogsInRangeProvider(range)).value;
  final symptoms = ref.watch(symptomLogsInRangeProvider(range)).value;
  final types = ref.watch(symptomTypesProvider).value;
  if (cycles == null || logs == null || symptoms == null || types == null) {
    return null;
  }
  return PmsAnalyzer.analyze(
    cycles: cycles,
    dayLogs: logs,
    symptomLogs: symptoms,
    symptomTypes: types,
  );
});

/// Cycle statistics, symptom timing and mood and energy by phase over the
/// last [insightLookbackDays] days; null while loading.
final patternReportProvider = Provider<PatternReport?>((ref) {
  final today = ref.watch(todayProvider);
  final range = (today.addDays(-insightLookbackDays), today);
  final settings = ref.watch(settingsProvider).value;
  final cycles = ref.watch(cyclesProvider).value;
  final snapshot = ref.watch(cycleSnapshotProvider).value;
  final logs = ref.watch(dayLogsInRangeProvider(range)).value;
  final symptoms = ref.watch(symptomLogsInRangeProvider(range)).value;
  final types = ref.watch(symptomTypesProvider).value;
  if (settings == null ||
      cycles == null ||
      snapshot == null ||
      logs == null ||
      symptoms == null ||
      types == null) {
    return null;
  }
  return PatternDetector.analyze(
    cycles: cycles,
    samples: snapshot.samples,
    dayLogs: logs,
    symptomLogs: symptoms,
    symptomTypes: types,
    typicalPeriodLength: settings.averagePeriodLength,
  );
});
