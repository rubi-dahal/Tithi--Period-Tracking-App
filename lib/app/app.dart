import 'package:flutter/services.dart' show PredictiveBackEvent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/motion/motion.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/theme/tithi_theme.dart';
import 'package:tithi/features/home/domain/greeting.dart';
import 'package:tithi/features/home_widget/widget_providers.dart';
import 'package:tithi/features/reminders/reminder_providers.dart';
import 'package:tithi/features/security/app_lock.dart';
import 'package:tithi/features/security/presentation/lock_screen.dart';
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
      }, fireImmediately: true)
      // The recent-apps preview and the launcher icon follow the settings.
      // The lock forces the preview off.
      ..listenManual(
        settingsProvider.select(
          (s) => s.value == null
              ? null
              : (
                  hide:
                      s.value!.hideInRecents ||
                      s.value!.lockType != LockType.none,
                  icon: s.value!.discreetIcon,
                ),
        ),
        (previous, next) {
          if (next == null) return;
          final platform = ref.read(privacyPlatformProvider);
          if (previous?.hide != next.hide) {
            _quietly(() => platform.setHideInRecents(next.hide));
          }
          // The icon is only touched when it changes, never on start, so a
          // launcher is not asked to redraw for nothing.
          if (previous != null && previous.icon != next.icon) {
            _quietly(() => platform.setDiscreetIcon(next.icon));
          }
        },
        fireImmediately: true,
      );
  }

  static void _quietly(Future<void> Function() action) {
    action().catchError((Object e) {
      debugPrint('Tithi: privacy setting not applied: ${e.runtimeType}');
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // While locked, the back button and the back gesture do nothing: this
  // observer is registered before the router's, so it is asked first.
  @override
  Future<bool> didPopRoute() async =>
      ref.read(appLockProvider) != LockStatus.unlocked;

  @override
  bool handleStartBackGesture(PredictiveBackEvent backEvent) =>
      ref.read(appLockProvider) != LockStatus.unlocked;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lock = ref.read(appLockProvider.notifier);
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      lock.appLeft();
    }
    if (state != AppLifecycleState.resumed) return;
    lock.appReturned();
    // The date may have changed while the app was in the background.
    ref
      ..invalidate(todayProvider)
      ..invalidate(dayPartProvider)
      ..invalidate(powerSaveProvider)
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
    final palette = ref.watch(
      settingsProvider.select((s) => s.value?.theme ?? ThemeChoice.dustyRose),
    );
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: TithiTheme.light(palette),
      darkTheme: TithiTheme.dark(palette),
      themeMode: themeMode,
      locale: localeCode == null ? null : Locale(localeCode),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => MotionScope(child: LockGate(child: child!)),
    );
  }
}
