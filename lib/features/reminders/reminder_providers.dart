import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/domain/late_period.dart';
import 'package:tithi/features/reminders/data/notification_gateway.dart';
import 'package:tithi/features/reminders/domain/reminder_planner.dart';
import 'package:tithi/features/reminders/reminder_sync.dart';

/// Notification words in the app's language.
class L10nReminderCopy implements ReminderCopy {
  const L10nReminderCopy(this._l10n);

  final AppLocalizations _l10n;

  @override
  String get discreetTitle => _l10n.notifDiscreetTitle;
  @override
  String get discreetBody => _l10n.notifDiscreetBody;
  @override
  String get periodTitle => _l10n.notifPeriodTitle;
  @override
  String periodBody(int daysAhead) => _l10n.notifPeriodBody(daysAhead);
  @override
  String get fertileTitle => _l10n.notifFertileTitle;
  @override
  String fertileBody(int daysAhead) => _l10n.notifFertileBody(daysAhead);
  @override
  String medicationTitle(String name) => _l10n.notifMedicationTitle(name);
  @override
  String get medicationBody => _l10n.notifMedicationBody;
  @override
  String get productTitle => _l10n.notifProductTitle;
  @override
  String productBody(int hours) => _l10n.notifProductBody(hours);
  @override
  String get lateTitle => _l10n.notifLateTitle;
  @override
  String get lateBody => _l10n.notifLateBody;
}

/// The app's language outside the widget tree.
final appL10nProvider = Provider<AppLocalizations>(
  (ref) => appLocalizationsFor(
    ref.watch(settingsProvider.select((s) => s.value?.localeCode)),
  ),
);

/// Replaced with a fake in tests.
final notificationGatewayProvider = Provider<NotificationGateway>((ref) {
  final l10n = ref.watch(appL10nProvider);
  return LocalNotificationsGateway(
    channelName: l10n.notifChannelName,
    channelDescription: l10n.notifChannelDescription,
  );
});

/// The last scheduling error, or null when the last attempt worked.
class ReminderSyncError extends Notifier<Object?> {
  @override
  Object? build() => null;

  void report(Object? error) => state = error;
}

final reminderSyncErrorProvider = NotifierProvider<ReminderSyncError, Object?>(
  ReminderSyncError.new,
);

final reminderSyncProvider = Provider<ReminderSync>(
  (ref) => ReminderSync(
    ref.watch(notificationGatewayProvider),
    onError: (e) => ref.read(reminderSyncErrorProvider.notifier).report(e),
  ),
);

/// Every reminder for the coming weeks, or null while anything it needs is
/// still loading (so a half-loaded plan never cancels real reminders).
final reminderPlanProvider = Provider<List<PlannedNotification>?>((ref) {
  final reminders = ref.watch(reminderSettingsProvider).value;
  final settings = ref.watch(settingsProvider).value;
  final snapshot = ref.watch(cycleSnapshotProvider).value;
  final medications = ref.watch(activeMedicationsProvider).value;
  final doses = ref.watch(dosesTodayProvider).value;
  final lastChange = ref.watch(lastProductChangeProvider);
  if (reminders == null ||
      settings == null ||
      snapshot == null ||
      medications == null ||
      doses == null ||
      lastChange is! AsyncData<DateTime?>) {
    return null;
  }
  return ReminderPlanner.plan(
    ReminderPlanInput(
      now: ref.watch(clockProvider).now(),
      settings: reminders,
      discreet: settings.discreetMode,
      snapshot: snapshot,
      medications: medications,
      dosesToday: doses,
      lastProductChange: lastChange.value,
      lateAskFrom: LatePeriod.firstAskDay(
        snapshot,
        graceDays: ref.watch(modeRulesProvider).lateGraceDays,
        snoozedUntil: settings.lateSnoozedUntil,
        hormonal: LatePeriod.onHormonalContraception(medications),
      ),
    ),
    L10nReminderCopy(ref.watch(appL10nProvider)),
  );
});
