import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/widgets/screen_title.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/medications/domain/medication_schedule.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/reminders/reminder_providers.dart';

/// Turn reminders on and off and choose when they come. Turning the first
/// one on asks for the notification permission.
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen>
    with WidgetsBindingObserver {
  bool? _permission;
  bool? _exact;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAccess();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // The user may change permissions in system settings and come back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkAccess();
  }

  Future<void> _checkAccess() async {
    final gateway = ref.read(notificationGatewayProvider);
    try {
      await gateway.initialize();
      final permission = await gateway.permissionGranted();
      final exact = await gateway.canScheduleExact();
      if (mounted) {
        setState(() {
          _permission = permission;
          _exact = exact;
        });
      }
    } on Object catch (e) {
      debugPrint('Tithi: could not check notification access: $e');
    }
  }

  Future<void> _save(ReminderSetting s) async {
    if (s.enabled && _permission != true) {
      final granted = await ref
          .read(notificationGatewayProvider)
          .requestPermission();
      if (mounted) setState(() => _permission = granted);
    }
    await ref.read(reminderRepositoryProvider).save(s);
  }

  Future<void> _sendTest() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final discreet = ref.read(settingsProvider).value?.discreetMode ?? false;
    final gateway = ref.read(notificationGatewayProvider);
    if (_permission != true) {
      final granted = await gateway.requestPermission();
      if (mounted) setState(() => _permission = granted);
      if (!granted) return;
    }
    await gateway.showNow(
      discreet ? l10n.notifDiscreetTitle : l10n.notifTestTitle,
      discreet ? l10n.notifDiscreetBody : l10n.notifTestBody,
    );
    messenger.showSnackBar(SnackBar(content: Text(l10n.reminderTestSent)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reminders = ref.watch(reminderSettingsProvider).value;
    final predicts = ref.watch(modeRulesProvider).predictsPeriods;
    final syncError = ref.watch(reminderSyncErrorProvider);
    final anyOn = reminders?.any((r) => r.enabled) ?? false;
    final medsOn =
        reminders?.any((r) => r.type == ReminderType.medication && r.enabled) ??
        false;

    return Scaffold(
      appBar: AppBar(title: ScreenTitle(l10n.remindersTitle)),
      body: reminders == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Text(l10n.remindersIntro),
                const SizedBox(height: 12),
                if (anyOn && _permission == false)
                  _Warning(
                    key: const Key('permissionWarning'),
                    text: l10n.reminderPermissionDenied,
                  ),
                if (syncError != null)
                  _Warning(
                    key: const Key('syncError'),
                    text: l10n.reminderSyncError,
                  ),
                if (!predicts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      l10n.reminderNotPredicting,
                      key: const Key('notPredicting'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                for (final r in reminders)
                  _ReminderCard(setting: r, onChanged: _save),
                if (medsOn && _exact == false)
                  Card(
                    key: const Key('exactCard'),
                    child: ListTile(
                      leading: const Icon(Icons.alarm),
                      title: Text(l10n.reminderExactTitle),
                      subtitle: Text(l10n.reminderExactBody),
                      trailing: TextButton(
                        key: const Key('allowExact'),
                        onPressed: () => ref
                            .read(notificationGatewayProvider)
                            .requestExactPermission(),
                        child: Text(l10n.reminderExactAllow),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const Key('sendTest'),
                  onPressed: _sendTest,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(l10n.reminderTest),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.battery_alert_outlined),
                    title: Text(l10n.reminderBatteryTitle),
                    subtitle: Text(l10n.reminderBatteryBody),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: ListTile(
        leading: Icon(Icons.warning_amber, color: scheme.onErrorContainer),
        title: Text(text, style: TextStyle(color: scheme.onErrorContainer)),
      ),
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({required this.setting, required this.onChanged});

  final ReminderSetting setting;
  final ValueChanged<ReminderSetting> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = setting;
    final name = s.type.name;
    final (title, hint, icon) = switch (s.type) {
      ReminderType.period => (
        l10n.reminderPeriod,
        l10n.reminderPeriodHint,
        Icons.water_drop_outlined,
      ),
      ReminderType.fertileWindow => (
        l10n.reminderFertile,
        l10n.reminderFertileHint,
        Icons.eco_outlined,
      ),
      ReminderType.medication => (
        l10n.reminderMedication,
        l10n.reminderMedicationHint,
        Icons.medication_outlined,
      ),
      ReminderType.productChange => (
        l10n.reminderProduct,
        l10n.reminderProductHint,
        Icons.schedule,
      ),
      ReminderType.latePeriod => (
        l10n.reminderLate,
        l10n.reminderLateHint,
        Icons.help_outline,
      ),
    };
    final ahead =
        s.type == ReminderType.period || s.type == ReminderType.fertileWindow;
    final timed = ahead || s.type == ReminderType.latePeriod;

    return Card(
      child: Column(
        children: [
          TithiSwitchTile(
            key: Key('reminder_$name'),
            secondary: Icon(icon),
            title: Text(title),
            subtitle: Text(hint),
            value: s.enabled,
            onChanged: (on) => onChanged(s.copyWith(enabled: on)),
          ),
          if (s.enabled && timed) ...[
            ListTile(
              key: Key('reminderTime_$name'),
              title: Text(l10n.reminderTime),
              trailing: Text(
                MaterialLocalizations.of(context).formatTimeOfDay(
                  TimeOfDay(hour: s.time.hour, minute: s.time.minute),
                ),
              ),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(
                    hour: s.time.hour,
                    minute: s.time.minute,
                  ),
                );
                if (picked != null) {
                  onChanged(
                    s.copyWith(
                      time: TimeOfDayValue(picked.hour, picked.minute),
                    ),
                  );
                }
              },
            ),
            if (ahead)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final d in const [0, 1, 2, 3, 5, 7])
                        ChoiceChip(
                          key: Key('lead_${name}_$d'),
                          label: Text(l10n.reminderDaysBefore(d)),
                          selected: s.leadDays == d,
                          onSelected: (_) => onChanged(s.copyWith(leadDays: d)),
                        ),
                    ],
                  ),
                ),
              ),
          ],
          if (s.enabled && s.type == ReminderType.productChange)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (
                      var h = ReminderSetting.minIntervalHours;
                      h <= ReminderSetting.maxIntervalHours;
                      h += 2
                    )
                      ChoiceChip(
                        key: Key('interval_$h'),
                        label: Text(l10n.reminderAfterHours(h)),
                        selected: s.intervalHours == h,
                        onSelected: (_) =>
                            onChanged(s.copyWith(intervalHours: h)),
                      ),
                  ],
                ),
              ),
            ),
          if (s.enabled && s.type == ReminderType.medication)
            ListTile(
              key: const Key('reminderOpenMedications'),
              title: Text(l10n.medsTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Routes.medications),
            ),
        ],
      ),
    );
  }
}
