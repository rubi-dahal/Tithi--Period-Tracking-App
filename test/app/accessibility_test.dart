import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';
import 'package:tithi/features/security/data/lock_store.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../helpers/app_harness.dart';
import '../helpers/test_database.dart';

/// Flutter's accessibility guidelines, on every main screen, in every theme
/// in light and dark:
///
/// - text contrast of at least 4.5:1 (3:1 for large text), WCAG AA;
/// - every tappable thing has a TalkBack label;
/// - every tap target is at least 48×48 dp (Android's guideline).
void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  /// The screens of the app, reached the way a user would.
  final screens = <String, String>{
    'Today': Routes.today,
    'Calendar': Routes.calendar,
    'Daily log': Routes.log(testToday),
    'Planner': Routes.planner,
    'Insights': Routes.insights,
    'Settings': Routes.settings,
    'Reminders': Routes.reminders,
    'Medications': Routes.medications,
    'Doctor report': Routes.report,
    'Spreadsheet export': Routes.csvExport,
    'Backup': Routes.backup,
    'Partner share': Routes.partner,
    'Privacy and security': Routes.security,
    'Privacy': Routes.privacy,
  };

  Future<void> checkGuidelines(WidgetTester tester, String where) async {
    final semantics = tester.ensureSemantics();
    for (final (name, guideline) in [
      ('contrast', textContrastGuideline),
      ('labels', labeledTapTargetGuideline),
      ('tap targets', androidTapTargetGuideline),
    ]) {
      await expectLater(
        tester,
        meetsGuideline(guideline),
        reason: '$where: $name',
      );
    }
    semantics.dispose();
  }

  testWidgets('the checks do catch problems', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Column(
            children: [
              const Text('pale', style: TextStyle(color: Color(0xFFCCCCCC))),
              SizedBox(
                width: 30,
                height: 30,
                child: GestureDetector(onTap: () {}),
              ),
            ],
          ),
        ),
      ),
    );
    final contrast = await textContrastGuideline.evaluate(tester);
    expect(contrast.passed, isFalse);
    final labels = await labeledTapTargetGuideline.evaluate(tester);
    expect(labels.passed, isFalse);
    final size = await androidTapTargetGuideline.evaluate(tester);
    expect(size.passed, isFalse);
    semantics.dispose();
  });

  for (final theme in ThemeChoice.values) {
    for (final mode in [AppThemeMode.light, AppThemeMode.dark]) {
      final label = '${theme.name}, ${mode.name}';

      Future<void> prepare(WidgetTester tester, {bool lock = false}) async {
        await seed(tester, db, periodStarts: regularStarts());
        final env = testEnvironment();
        await tester.runAsync(() async {
          final repo = DriftSettingsRepository(db);
          await repo.save(
            (await repo.get()).copyWith(
              theme: theme,
              themeMode: mode,
              lockType: lock ? LockType.pin : LockType.none,
            ),
          );
          if (lock) {
            await LockStore(
              env.memory,
              clock: FixedClock(testNow),
              kdf: const KdfParams(
                memoryKiB: 64,
                iterations: 1,
                parallelism: 1,
              ),
              isolate: false,
            ).setPin('2468');
          }
        });
        await pumpTithi(tester, db, environment: env);
        await settleReal(tester);
      }

      testWidgets('$label: every main screen', (tester) async {
        await prepare(tester);
        for (final MapEntry(key: name, value: route) in screens.entries) {
          goTo(tester, route);
          await settleReal(tester);
          expect(currentLocation(tester), route, reason: name);
          await checkGuidelines(tester, name);
        }
      });

      testWidgets('$label: the lock screen', (tester) async {
        await prepare(tester, lock: true);
        expect(find.byKey(const Key('lockScreen')), findsOneWidget);
        await checkGuidelines(tester, 'lock screen');
      });

      testWidgets('$label: onboarding', (tester) async {
        await tester.runAsync(() async {
          final repo = DriftSettingsRepository(db);
          await repo.save(
            (await repo.get()).copyWith(theme: theme, themeMode: mode),
          );
        });
        await pumpTithi(tester, db);
        await checkGuidelines(tester, 'welcome');
        await tester.tap(find.byKey(const Key('onboardingStart')));
        await tester.pumpAndSettle();
        await checkGuidelines(tester, 'onboarding page 1');
      });
    }
  }
}
