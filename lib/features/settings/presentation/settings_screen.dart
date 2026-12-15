import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/widgets/stepper_field.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// Appearance, cycle defaults, mode, privacy and disclaimer. Security,
/// discreet mode, language and data deletion join in Phase 9.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider).value;
    if (settings == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    Future<void> save(AppSettings s) =>
        ref.read(settingsRepositoryProvider).save(s);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navSettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Header(l10n.settingsAppearance),
          Text(l10n.settingsTheme, style: text.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<AppThemeMode>(
            key: const Key('themeMode'),
            segments: [
              ButtonSegment(
                value: AppThemeMode.system,
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment(
                value: AppThemeMode.light,
                label: Text(l10n.themeLight),
              ),
              ButtonSegment(
                value: AppThemeMode.dark,
                label: Text(l10n.themeDark),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) =>
                save(settings.copyWith(themeMode: s.first)),
          ),
          _Header(l10n.settingsCycle),
          DayStepper(
            label: l10n.settingsTypicalCycle,
            value: settings.averageCycleLength,
            min: AppSettings.minCycleLength,
            max: AppSettings.maxCycleLength,
            onChanged: (v) => save(settings.copyWith(averageCycleLength: v)),
          ),
          const SizedBox(height: 16),
          DayStepper(
            label: l10n.settingsTypicalPeriod,
            value: settings.averagePeriodLength,
            min: AppSettings.minPeriodLength,
            max: AppSettings.maxPeriodLength,
            onChanged: (v) => save(settings.copyWith(averagePeriodLength: v)),
          ),
          const SizedBox(height: 16),
          Text(l10n.settingsLifeStage, style: text.titleSmall),
          RadioGroup<LifeStage>(
            groupValue: settings.lifeStage,
            onChanged: (v) {
              if (v != null) save(settings.copyWith(lifeStage: v));
            },
            child: Column(
              children: [
                for (final s in LifeStage.values)
                  RadioListTile<LifeStage>(
                    key: Key('stage_${s.name}'),
                    value: s,
                    title: Text(l10n.lifeStage(s)),
                  ),
              ],
            ),
          ),
          _Header(l10n.settingsAbout),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(l10n.settingsPrivacy),
              subtitle: Text(l10n.settingsPrivacyBody),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.health_and_safety_outlined),
              title: Text(l10n.settingsDisclaimerTitle),
              subtitle: Text(l10n.settingsDisclaimerBody),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 24, 0, 8),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}
