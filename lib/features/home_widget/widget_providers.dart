import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/features/cycle_engine/cycle_engine_providers.dart';
import 'package:tithi/features/cycle_engine/domain/prediction.dart';
import 'package:tithi/features/home_widget/data/home_widget_gateway.dart';
import 'package:tithi/features/home_widget/domain/widget_payload.dart';
import 'package:tithi/features/home_widget/widget_sync.dart';
import 'package:tithi/features/reminders/reminder_providers.dart';

/// Widget words in the app's language.
class L10nWidgetCopy implements WidgetCopy {
  const L10nWidgetCopy(this._l10n);

  final AppLocalizations _l10n;

  @override
  String get appName => _l10n.appTitle;
  @override
  String get fallbackBody => _l10n.widgetFallback;
  @override
  String cycleDay(int day) => _l10n.widgetCycleDay(day);
  @override
  String discreetDay(int day) => _l10n.widgetDiscreetDay(day);
  @override
  String phaseLine(CyclePhase phase, int daysUntilPeriod) =>
      _l10n.widgetPhaseLine(_l10n.phase(phase), daysUntilPeriod);
  @override
  String periodLine(int periodDay, {required bool expected}) =>
      expected ? _l10n.widgetPeriodExpected : _l10n.widgetPeriodLine(periodDay);
}

/// Replaced with a fake in tests.
final homeWidgetGatewayProvider = Provider<HomeWidgetGateway>(
  (ref) => const HomeWidgetPluginGateway(),
);

final widgetSyncProvider = Provider<WidgetSync>(
  (ref) => WidgetSync(ref.watch(homeWidgetGatewayProvider)),
);

/// What the widget should show, or null while loading.
final widgetPayloadProvider = Provider<WidgetPayload?>((ref) {
  final settings = ref.watch(settingsProvider).value;
  final snapshot = ref.watch(cycleSnapshotProvider);
  if (settings == null || snapshot is! AsyncData<CycleSnapshot>) return null;
  return WidgetPayload.build(
    snapshot: snapshot.value,
    discreet: settings.discreetMode,
    today: ref.watch(todayProvider),
    copy: L10nWidgetCopy(ref.watch(appL10nProvider)),
    palette: settings.theme,
  );
});
