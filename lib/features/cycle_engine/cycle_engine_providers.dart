import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/features/conditions/domain/mode_rules.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_engine.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

final cycleEngineProvider = Provider<CycleEngine>((ref) => const CycleEngine());

/// The limits for the user's life stage and condition modes (standard
/// limits while settings load).
final modeRulesProvider = Provider<ModeRules>((ref) {
  final s = ref.watch(settingsProvider).value;
  return s == null
      ? ModeRules.standard
      : ModeRules.forSettings(s.lifeStage, s.conditionModes);
});

/// The stage the engine should use. Menopause chosen as a condition mode
/// stops predictions just like the menopause life stage.
LifeStage engineStageFor(AppSettings s) =>
    s.conditionModes.contains(ConditionMode.menopause) &&
        (s.lifeStage == LifeStage.track ||
            s.lifeStage == LifeStage.perimenopause)
    ? LifeStage.menopause
    : s.lifeStage;

/// Today's cycle picture, recomputed whenever cycles, settings or the date
/// change. Loading until both cycles and settings are available.
final cycleSnapshotProvider = Provider<AsyncValue<CycleSnapshot>>((ref) {
  final cycles = ref.watch(cyclesProvider);
  final settings = ref.watch(settingsProvider);
  final today = ref.watch(todayProvider);
  final engine = ref.watch(cycleEngineProvider);
  final rules = ref.watch(modeRulesProvider);
  return switch ((cycles, settings)) {
    (AsyncData(value: final c), AsyncData(value: final s)) => AsyncData(
      engine.analyze(
        EngineInput(
          cycles: c,
          today: today,
          typicalCycleLength: s.averageCycleLength,
          typicalPeriodLength: s.averagePeriodLength,
          lifeStage: engineStageFor(s),
          lateGraceDays: rules.lateGraceDays,
        ),
      ),
    ),
    (AsyncError(:final error, :final stackTrace), _) ||
    (
      _,
      AsyncError(:final error, :final stackTrace),
    ) => AsyncError(error, stackTrace),
    _ => const AsyncLoading(),
  };
});
