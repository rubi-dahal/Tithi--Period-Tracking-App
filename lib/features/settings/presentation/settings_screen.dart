import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/widgets/name_field.dart';
import 'package:tithi/core/widgets/palette_picker.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/core/widgets/stepper_field.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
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
          Card(
            child: ListTile(
              key: const Key('editName'),
              leading: const Icon(Icons.person_outline),
              title: Text(l10n.settingsName),
              subtitle: Text(settings.userName ?? l10n.settingsNameNone),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _editName(context, ref, settings),
            ),
          ),
          _Header(l10n.settingsAppearance),
          Text(l10n.settingsPalette, style: text.titleSmall),
          const SizedBox(height: 4),
          Text(l10n.settingsPaletteHint, style: text.bodySmall),
          const SizedBox(height: 8),
          PalettePicker(
            selected: settings.theme,
            onSelected: (p) => save(settings.copyWith(theme: p)),
          ),
          const SizedBox(height: 16),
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
            child: Column(
              children: [
                TithiSwitchTile(
                  key: const Key('weightSwitch'),
                  secondary: const Icon(Icons.monitor_weight_outlined),
                  title: Text(l10n.settingsWeight),
                  subtitle: Text(l10n.settingsWeightHint),
                  value: settings.weightEnabled,
                  onChanged: (on) => save(settings.copyWith(weightEnabled: on)),
                ),
                if (settings.weightEnabled) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.settingsWeightUnit, style: text.titleSmall),
                        const SizedBox(height: 8),
                        SegmentedButton<WeightUnit>(
                          key: const Key('weightUnit'),
                          segments: [
                            ButtonSegment(
                              value: WeightUnit.kg,
                              label: Text(l10n.unitKg),
                            ),
                            ButtonSegment(
                              value: WeightUnit.lb,
                              label: Text(l10n.unitLb),
                            ),
                          ],
                          selected: {settings.weightUnit},
                          onSelectionChanged: (s) =>
                              save(settings.copyWith(weightUnit: s.first)),
                        ),
                      ],
                    ),
                  ),
                  ListTile(
                    key: const Key('openWeight'),
                    leading: const Icon(Icons.show_chart),
                    title: Text(l10n.settingsWeightOpen),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(Routes.weight),
                  ),
                ],
              ],
            ),
          ),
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
            child: TithiSwitchTile(
              key: const Key('hapticsSwitch'),
              secondary: const Icon(Icons.vibration),
              title: Text(l10n.settingsHaptics),
              subtitle: Text(l10n.settingsHapticsHint),
              value: settings.hapticsEnabled,
              onChanged: (on) => save(settings.copyWith(hapticsEnabled: on)),
            ),
          ),
          Card(
            child: TithiSwitchTile(
              key: const Key('discreetMode'),
              secondary: const Icon(Icons.visibility_off_outlined),
              title: Text(l10n.settingsDiscreet),
              subtitle: Text(l10n.settingsDiscreetHint),
              value: settings.discreetMode,
              onChanged: (on) => save(settings.copyWith(discreetMode: on)),
            ),
          ),
          Card(
            child: TithiSwitchTile(
              key: const Key('askTithiSwitch'),
              secondary: const Icon(Icons.chat_bubble_outline),
              title: Text(l10n.settingsAskTithi),
              subtitle: Text(l10n.settingsAskTithiHint),
              value: settings.aiAssistantEnabled,
              onChanged: (on) =>
                  save(settings.copyWith(aiAssistantEnabled: on)),
            ),
          ),
          if (settings.askTithiSuggestionsSeen)
            Card(
              child: ListTile(
                key: const Key('resetAskTips'),
                leading: const Icon(Icons.lightbulb_outline),
                title: Text(l10n.settingsAskTipsAgain),
                subtitle: Text(l10n.settingsAskTipsAgainHint),
                onTap: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await save(settings.copyWith(askTithiSuggestionsSeen: false));
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.settingsAskTipsAgainDone)),
                  );
                },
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
              'openImport',
              Icons.upload_file_outlined,
              l10n.settingsImport,
              l10n.settingsImportHint,
              Routes.csvImport,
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

Future<void> _editName(
  BuildContext context,
  WidgetRef ref,
  AppSettings settings,
) async {
  final result = await showDialog<_NameResult>(
    context: context,
    builder: (_) => _NameDialog(initial: settings.userName ?? ''),
  );
  if (result == null) return;
  final latest = await ref.read(settingsRepositoryProvider).get();
  await ref
      .read(settingsRepositoryProvider)
      .save(latest.copyWith(userName: result.name));
}

/// The dialog's answer: a name to keep, or null to remove it.
class _NameResult {
  const _NameResult(this.name);
  final String? name;
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() =>
      Navigator.of(context)
          .pop(_NameResult(AppSettings.cleanName(_controller.text)));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.settingsName),
      content: SingleChildScrollView(
        child: NameField(controller: _controller, onDone: _save),
      ),
      actions: [
        if (widget.initial.isNotEmpty)
          TextButton(
            key: const Key('removeName'),
            onPressed: () => Navigator.of(context).pop(const _NameResult(null)),
            child: Text(l10n.settingsNameRemove),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const Key('saveName'),
          onPressed: _save,
          child: Text(l10n.actionSave),
        ),
      ],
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
