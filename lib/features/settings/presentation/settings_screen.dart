import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/core/widgets/stepper_field.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

/// Appearance, cycle defaults, mode, medications, reminders, discreet mode,
/// privacy and disclaimer. Security, language and data deletion join in
/// Phase 9.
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
      appBar: AppBar(title: ScreenTitle(l10n.navSettings)),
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
              if (v != null && v != settings.lifeStage) {
                // Remember when the stage began: pregnancy and postpartum
                // weeks are counted from it.
                save(
                  settings.copyWith(
                    lifeStage: v,
                    stageStartedOn: ref.read(todayProvider),
                  ),
                );
              }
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
          const SizedBox(height: 16),
          Text(l10n.settingsConditions, style: text.titleSmall),
          const SizedBox(height: 4),
          Text(l10n.settingsConditionsHint, style: text.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in ConditionMode.values)
                FilterChip(
                  key: Key('condition_${c.name}'),
                  label: Text(l10n.condition(c)),
                  selected: settings.conditionModes.contains(c),
                  onSelected: (on) => save(
                    settings.copyWith(
                      conditionModes: on
                          ? {...settings.conditionModes, c}
                          : ({...settings.conditionModes}..remove(c)),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l10n.settingsTemperature, style: text.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<TemperatureUnit>(
            key: const Key('temperatureUnit'),
            segments: [
              ButtonSegment(
                value: TemperatureUnit.celsius,
                label: Text(l10n.unitCelsius),
              ),
              ButtonSegment(
                value: TemperatureUnit.fahrenheit,
                label: Text(l10n.unitFahrenheit),
              ),
            ],
            selected: {settings.temperatureUnit},
            onSelectionChanged: (s) =>
                save(settings.copyWith(temperatureUnit: s.first)),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              key: const Key('openMedications'),
              leading: const Icon(Icons.medication_outlined),
              title: Text(l10n.medsTitle),
              subtitle: Text(l10n.medsSettingsHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.medications),
            ),
          ),
          Card(
            child: ListTile(
              key: const Key('openReminders'),
              leading: const Icon(Icons.notifications_outlined),
              title: Text(l10n.remindersTitle),
              subtitle: Text(l10n.settingsRemindersHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.reminders),
            ),
          ),
          Card(
            child: SwitchListTile(
              key: const Key('discreetMode'),
              secondary: const Icon(Icons.visibility_off_outlined),
              title: Text(l10n.settingsDiscreet),
              subtitle: Text(l10n.settingsDiscreetHint),
              value: settings.discreetMode,
              onChanged: (on) => save(settings.copyWith(discreetMode: on)),
            ),
          ),
          Card(
            child: SwitchListTile(
              key: const Key('askTithiSwitch'),
              secondary: const Icon(Icons.chat_bubble_outline),
              title: Text(l10n.settingsAskTithi),
              subtitle: Text(l10n.settingsAskTithiHint),
              value: settings.aiAssistantEnabled,
              onChanged: (on) =>
                  save(settings.copyWith(aiAssistantEnabled: on)),
            ),
          ),
          Card(
            child: ListTile(
              key: const Key('openSecurity'),
              leading: const Icon(Icons.lock_outline),
              title: Text(l10n.settingsSecurity),
              subtitle: Text(l10n.settingsSecurityHint),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.security),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.settingsLanguage, style: text.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (code, label) in [
                (null, l10n.languageSystem),
                ('en', l10n.languageEnglish),
                ('ne', l10n.languageNepali),
              ])
                ChoiceChip(
                  key: Key('language_${code ?? 'system'}'),
                  label: Text(label),
                  selected: settings.localeCode == code,
                  onSelected: (_) => save(settings.copyWith(localeCode: code)),
                ),
            ],
          ),
          _Header(l10n.settingsYourData),
          for (final (key, icon, title, hint, route) in [
            (
              'openReport',
              Icons.description_outlined,
              l10n.settingsReport,
              l10n.settingsReportHint,
              Routes.report,
            ),
            (
              'openCsv',
              Icons.table_chart_outlined,
              l10n.settingsExport,
              l10n.settingsExportHint,
              Routes.csvExport,
            ),
            (
              'openBackup',
              Icons.enhanced_encryption_outlined,
              l10n.settingsBackup,
              l10n.settingsBackupHint,
              Routes.backup,
            ),
            (
              'openPartner',
              Icons.qr_code_2_outlined,
              l10n.settingsPartner,
              l10n.settingsPartnerHint,
              Routes.partner,
            ),
          ])
            Card(
              child: ListTile(
                key: Key(key),
                leading: Icon(icon),
                title: Text(title),
                subtitle: Text(hint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(route),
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
