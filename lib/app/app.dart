import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_theme.dart';
import 'package:tithi/features/home_widget/widget_providers.dart';
import 'package:tithi/features/reminders/reminder_providers.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

class TithiApp extends ConsumerStatefulWidget {
  const TithiApp({super.key});

  @override
  ConsumerState<TithiApp> createState() => _TithiAppState();
}

/// Besides the UI, keeps two things outside the app in step with the data:
/// scheduled reminders and the home-screen widget. Both are recomputed when
/// their inputs change and checked again whenever the app returns to the
/// foreground (a new day, a new time zone, or a widget just placed).
class _TithiAppState extends ConsumerState<TithiApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref
      ..listenManual(reminderPlanProvider, (_, plan) {
        if (plan != null) ref.read(reminderSyncProvider).apply(plan);
      }, fireImmediately: true)
      ..listenManual(widgetPayloadProvider, (_, payload) {
        if (payload != null) {
          ref
              .read(widgetSyncProvider)
              .apply(payload, today: ref.read(todayProvider));
        }
      }, fireImmediately: true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    // The date may have changed while the app was in the background.
    ref
      ..invalidate(todayProvider)
      ..invalidate(reminderPlanProvider);
    final plan = ref.read(reminderPlanProvider);
    if (plan != null) ref.read(reminderSyncProvider).refresh(plan);
    final payload = ref.read(widgetPayloadProvider);
    if (payload != null) {
      ref
          .read(widgetSyncProvider)
          .apply(payload, today: ref.read(todayProvider), recheck: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(
      settingsProvider.select(
        (s) => switch (s.value?.themeMode) {
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.dark => ThemeMode.dark,
          _ => ThemeMode.system,
        },
      ),
    );
    final localeCode = ref.watch(
      settingsProvider.select((s) => s.value?.localeCode),
    );
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: TithiTheme.light(),
      darkTheme: TithiTheme.dark(),
      themeMode: themeMode,
      locale: localeCode == null ? null : Locale(localeCode),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
