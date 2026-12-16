import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/repository_providers.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/calendar/presentation/calendar_screen.dart';
import 'package:tithi/features/daily_log/presentation/daily_log_screen.dart';
import 'package:tithi/features/daily_log/presentation/pain_map_screen.dart';
import 'package:tithi/features/data_export/presentation/backup_screen.dart';
import 'package:tithi/features/data_export/presentation/csv_export_screen.dart';
import 'package:tithi/features/data_export/presentation/partner_share_screen.dart';
import 'package:tithi/features/data_export/presentation/report_screen.dart';
import 'package:tithi/features/data_import/presentation/import_screen.dart';
import 'package:tithi/features/home/presentation/home_screen.dart';
import 'package:tithi/features/insights/presentation/insights_screen.dart';
import 'package:tithi/features/medications/presentation/medications_screen.dart';
import 'package:tithi/features/ml/domain/assistant.dart';
import 'package:tithi/features/ml/presentation/assistant_screen.dart';
import 'package:tithi/features/onboarding/presentation/onboarding_screen.dart';
import 'package:tithi/features/planner/presentation/planner_screen.dart';
import 'package:tithi/features/reminders/presentation/reminders_screen.dart';
import 'package:tithi/features/security/presentation/security_screen.dart';
import 'package:tithi/features/settings/presentation/settings_screen.dart';
import 'package:tithi/features/weight/presentation/weight_screen.dart';

abstract final class Routes {
  static const loading = '/loading';
  static const onboarding = '/onboarding';
  static const today = '/today';
  static const calendar = '/calendar';
  static const planner = '/planner';
  static const insights = '/insights';
  static const ask = '/insights/ask';
  static const settings = '/settings';
  static const medications = '/settings/medications';
  static const reminders = '/settings/reminders';
  static const report = '/settings/report';
  static const csvExport = '/settings/export';
  static const csvImport = '/settings/import';
  static const backup = '/settings/backup';
  static const partner = '/settings/partner';
  static const security = '/settings/security';
  static const privacy = '/settings/security/privacy';
  static const weight = '/weight';
  static String log(LocalDate d) => '/log/${d.toIso()}';
}

/// Decides where the user may be. Pure, so it is unit-tested.
String? redirectFor({required String location, required bool? onboardingDone}) {
  if (onboardingDone == null) {
    return location == Routes.loading ? null : Routes.loading;
  }
  if (!onboardingDone) {
    return location == Routes.onboarding ? null : Routes.onboarding;
  }
  if (location == Routes.onboarding || location == Routes.loading) {
    return Routes.today;
  }
  return null;
}

/// The day a `/log/<iso>` route may open: a valid date, not after [today].
/// Null sends the user back to Today.
LocalDate? loggableDate(String? iso, LocalDate today) {
  final date = _parseDate(iso);
  return date == null || date.isAfter(today) ? null : date;
}

LocalDate? _parseDate(String? iso) {
  if (iso == null) return null;
  try {
    return LocalDate.parse(iso);
  } on FormatException {
    return null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  bool? onboardingDone() => ref.read(settingsProvider).value?.onboardingDone;

  final router = GoRouter(
    initialLocation: Routes.loading,
    redirect: (context, state) => redirectFor(
      location: state.matchedLocation,
      onboardingDone: onboardingDone(),
    ),
    routes: [
      GoRoute(
        path: Routes.loading,
        builder: (context, state) => const _LoadingScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.today,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.calendar,
                builder: (context, state) => const CalendarScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.planner,
                builder: (context, state) => const PlannerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.insights,
                builder: (context, state) => const InsightsScreen(),
                routes: [
                  GoRoute(
                    path: 'ask',
                    builder: (context, state) => AssistantScreen(
                      initialIntent: AssistantIntent.values
                          .asNameMap()[state.uri.queryParameters['q']],
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(
                    path: 'medications',
                    builder: (context, state) => const MedicationsScreen(),
                  ),
                  GoRoute(
                    path: 'reminders',
                    builder: (context, state) => const RemindersScreen(),
                  ),
                  GoRoute(
                    path: 'report',
                    builder: (context, state) => const ReportScreen(),
                  ),
                  GoRoute(
                    path: 'export',
                    builder: (context, state) => const CsvExportScreen(),
                  ),
                  GoRoute(
                    path: 'import',
                    builder: (context, state) => const ImportScreen(),
                  ),
                  GoRoute(
                    path: 'backup',
                    builder: (context, state) => const BackupScreen(),
                  ),
                  GoRoute(
                    path: 'partner',
                    builder: (context, state) => const PartnerShareScreen(),
                  ),
                  GoRoute(
                    path: 'security',
                    builder: (context, state) => const SecurityScreen(),
                    routes: [
                      GoRoute(
                        path: 'privacy',
                        builder: (context, state) => const PrivacyScreen(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.weight,
        builder: (context, state) => const WeightScreen(),
      ),
      GoRoute(
        path: '/log/:date',
        redirect: (context, state) =>
            loggableDate(
                  state.pathParameters['date'],
                  ref.read(todayProvider),
                ) ==
                null
            ? Routes.today
            : null,
        builder: (context, state) =>
            DailyLogScreen(date: _parseDate(state.pathParameters['date'])!),
        routes: [
          GoRoute(
            path: 'pain',
            builder: (context, state) =>
                PainMapScreen(date: _parseDate(state.pathParameters['date'])!),
          ),
        ],
      ),
    ],
  );
  // Re-run the redirect whenever onboarding status becomes known or changes.
  ref
    ..listen(
      settingsProvider.select((s) => s.value?.onboardingDone),
      (_, _) => router.refresh(),
    )
    ..onDispose(router.dispose);
  return router;
});

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            key: const Key('navToday'),
            icon: const Icon(Icons.brightness_2_outlined),
            selectedIcon: const Icon(Icons.brightness_2),
            label: l10n.navToday,
          ),
          NavigationDestination(
            key: const Key('navCalendar'),
            icon: const Icon(Icons.calendar_month_outlined),
            selectedIcon: const Icon(Icons.calendar_month),
            label: l10n.navCalendar,
          ),
          NavigationDestination(
            key: const Key('navPlanner'),
            icon: const Icon(Icons.event_note_outlined),
            selectedIcon: const Icon(Icons.event_note),
            label: l10n.navPlanner,
          ),
          NavigationDestination(
            key: const Key('navInsights'),
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: l10n.navInsights,
          ),
          NavigationDestination(
            key: const Key('navSettings'),
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.navSettings,
          ),
        ],
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
