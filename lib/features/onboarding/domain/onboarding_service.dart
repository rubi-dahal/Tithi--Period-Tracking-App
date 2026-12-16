import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/cycle_engine/domain/cycle_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/settings/domain/settings_repository.dart';

/// Answers from the (skippable) onboarding screens.
class OnboardingAnswers {
  const OnboardingAnswers({
    this.lastPeriodStart,
    this.cycleLength = AppSettings.defaultCycleLength,
    this.periodLength = AppSettings.defaultPeriodLength,
    this.lifeStage = LifeStage.track,
    this.name,
  });

  /// What the user likes to be called; null or blank when skipped.
  final String? name;

  /// Null when skipped or "I don't remember".
  final LocalDate? lastPeriodStart;
  final int cycleLength;
  final int periodLength;
  final LifeStage lifeStage;
}

class OnboardingService {
  OnboardingService({required this._settings, required this._cycles});

  final SettingsRepository _settings;
  final CycleRepository _cycles;

  /// Saves the answers and marks onboarding done. A last-period date in the
  /// future is ignored. If the period would still be going on today, its
  /// end is left open.
  Future<void> complete(
    OnboardingAnswers answers, {
    required LocalDate today,
  }) async {
    final current = await _settings.get();
    await _settings.save(
      current.copyWith(
        onboardingDone: true,
        averageCycleLength: answers.cycleLength.clamp(
          AppSettings.minCycleLength,
          AppSettings.maxCycleLength,
        ),
        averagePeriodLength: answers.periodLength.clamp(
          AppSettings.minPeriodLength,
          AppSettings.maxPeriodLength,
        ),
        lifeStage: answers.lifeStage,
        stageStartedOn: today,
        userName: answers.name == null
            ? null
            : AppSettings.cleanName(answers.name!),
      ),
    );
    final start = answers.lastPeriodStart;
    if (start == null || start.isAfter(today)) return;
    final existing = await _cycles.getAll();
    if (existing.any((c) => c.startDate == start)) return;
    final end = start.addDays(answers.periodLength - 1);
    await _cycles.add(
      Cycle(startDate: start, periodEndDate: end.isAfter(today) ? null : end),
    );
  }

  /// "Skip setup": defaults, nothing logged.
  Future<void> skip() async {
    final current = await _settings.get();
    await _settings.save(current.copyWith(onboardingDone: true));
  }
}
