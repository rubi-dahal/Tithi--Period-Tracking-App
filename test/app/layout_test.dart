import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/data_export/data/file_gateway.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';
import 'package:tithi/features/planner/data/drift_planner_repository.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/reminders/data/drift_reminder_repository.dart';
import 'package:tithi/features/reminders/domain/reminder.dart';
import 'package:tithi/features/security/data/lock_store.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/weight/data/drift_weight_repository.dart';
import 'package:tithi/features/weight/domain/weight.dart';

import '../helpers/app_harness.dart';
import '../helpers/test_database.dart';

/// Every screen must lay out without overflow on a small phone (360 dp
/// wide) at normal and at 200% text size, in English and in Nepali.
/// Overflows are reported by Flutter as errors, which fail the test; text
/// cut short ("…") is checked on every scroll position.
void main() {
  late AppDatabase db;

  setUpAll(loadAppFonts);
  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  /// Fails if any text on screen was cut short by its line limit.
  void expectNoClippedText(WidgetTester tester) {
    final clipped = [
      for (final p in tester.allRenderObjects.whereType<RenderParagraph>())
        if (p.attached && !p.debugNeedsLayout && p.didExceedMaxLines)
          p.text.toPlainText(),
    ];
    expect(clipped, isEmpty, reason: 'text cut short');
  }

  /// Scrolls the visible list to its end, so all children are laid out.
  Future<void> scrollThrough(WidgetTester tester) async {
    double? last;
    for (var i = 0; i < 40; i++) {
      expectNoClippedText(tester);
      final lists = find
          .byType(Scrollable)
          .hitTestable()
          .evaluate()
          .where(
            (e) => (e.widget as Scrollable).axisDirection == AxisDirection.down,
          )
          .toList();
      if (lists.isEmpty) return;
      final list = lists.first;
      await tester.drag(
        find.byElementPredicate((e) => e == list),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      final pixels = (list as StatefulElement).state is ScrollableState
          ? (list.state as ScrollableState).position.pixels
          : null;
      if (pixels == null || pixels == last) return;
      last = pixels;
    }
  }

  for (final (localeCode, scale) in [
    ('en', 1.0),
    ('en', 2.0),
    ('ne', 1.0),
    ('ne', 2.0),
  ]) {
    final l10n = lookupAppLocalizations(Locale(localeCode));
    group('$localeCode, 360 dp wide, text ×$scale', () {
      Future<void> setUpScreen(WidgetTester tester) async {
        usePhoneScreen(tester, logicalSize: const Size(360, 640));
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }

      testWidgets('onboarding, all five pages', (tester) async {
        await setUpScreen(tester);
        await pumpTithi(tester, db, localeCode: localeCode);
        await scrollThrough(tester);
        await tester.ensureVisible(find.byKey(const Key('onboardingStart')));
        await tester.tap(find.byKey(const Key('onboardingStart')));
        await tester.pumpAndSettle();
        for (var page = 1; page < 5; page++) {
          await scrollThrough(tester);
          if (page < 4) {
            await tester.tap(find.byKey(const Key('onboardingNext')));
            await tester.pumpAndSettle();
          }
        }
        expect(find.byKey(const Key('onboardingFinish')), findsOneWidget);
      });

      testWidgets('Today with predictions, greeting a long name', (
        tester,
      ) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await tester.runAsync(() async {
          final repo = DriftSettingsRepository(db);
          await repo.save(
            (await repo.get()).copyWith(
              userName: localeCode == 'ne'
                  ? 'आशा कुमारी श्रेष्ठ राई आशा कुमारी श्रेष्ठ'
                  : 'Alexandra Bhattarai-Shrestha Rai Kumari',
            ),
          );
        });
        await pumpTithi(tester, db, localeCode: localeCode);
        // The greeting at the top, before scrolling.
        expectNoClippedText(tester);
        // At 200% the long greeting can push the card below the first screen.
        await scrollTo(tester, find.byKey(const Key('todayCard')));
        expect(find.byKey(const Key('todayCard')), findsOneWidget);
        await scrollThrough(tester);
      });

      testWidgets('Today, late', (tester) async {
        await setUpScreen(tester);
        await seed(
          tester,
          db,
          periodStarts: [
            for (var i = 3; i >= 0; i--) testToday.addDays(-40 - 28 * i),
          ],
        );
        await pumpTithi(tester, db, localeCode: localeCode);
        await scrollThrough(tester);
      });

      testWidgets('calendar', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await pumpTithi(tester, db, localeCode: localeCode);
        await tester.tap(find.byKey(const Key('navCalendar')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
      });

      testWidgets('calendar day menu and the period editor', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await pumpTithi(tester, db, localeCode: localeCode);
        await tester.tap(find.byKey(const Key('navCalendar')));
        await tester.pumpAndSettle();
        await scrollTo(tester, find.byKey(const Key('day_2026-12-07')));
        await tester.tap(find.byKey(const Key('day_2026-12-07')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('dayActionEditPeriod')), findsOneWidget);
        expectNoClippedText(tester);
        await tester.tap(find.byKey(const Key('dayActionEditPeriod')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        // A long, overlapping period shows both notes.
        await tester.tap(find.byKey(const Key('periodOngoing')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        expect(find.byKey(const Key('periodLongWarning')), findsOneWidget);
        await tester.tap(find.byType(CloseButton));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.byKey(const Key('addPeriod')),
          -300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(const Key('addPeriod')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        expect(find.byKey(const Key('periodSave')), findsOneWidget);
      });

      testWidgets('daily log and pain map', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db);
        await pumpTithi(tester, db, localeCode: localeCode);
        goTo(tester, '/log/${testToday.toIso()}');
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('flow_heavy')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);

        goTo(tester, '/log/${testToday.toIso()}/pain');
        await tester.pumpAndSettle();
        await scrollTo(tester, find.byKey(const Key('region_pelvis')));
        await tester.tap(find.byKey(const Key('region_pelvis')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('painSlider')), findsOneWidget);
        await scrollThrough(tester);
      });

      testWidgets('daily log with every section open', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db);
        await pumpTithi(tester, db, localeCode: localeCode);
        goTo(tester, '/log/${testToday.toIso()}');
        await tester.pumpAndSettle();
        await scrollTo(tester, find.byKey(const Key('product_pad')));
        await tester.tap(find.byKey(const Key('product_pad')));
        await tester.pumpAndSettle();
        await scrollTo(tester, find.byKey(const Key('moreDetails')));
        await tester.tap(find.byKey(const Key('moreDetails')));
        await tester.pumpAndSettle();
        await scrollTo(tester, find.byKey(const Key('sleepMore')));
        await tester.tap(find.byKey(const Key('sleepMore')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        await scrollTo(tester, find.byKey(const Key('addSymptom')));
        await tester.tap(find.byKey(const Key('addSymptom')));
        await tester.pumpAndSettle();
        expect(find.text(l10n.symptomAddTitle), findsOneWidget);
      });

      testWidgets('medications list and editor', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db);
        await pumpTithi(tester, db, localeCode: localeCode);
        goTo(tester, '/settings/medications');
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('addMedication')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('medicationName')),
          'A medication with a rather long name',
        );
        await scrollTo(tester, find.byKey(const Key('schedule_cyclic')));
        await tester.tap(find.byKey(const Key('schedule_cyclic')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        await scrollTo(tester, find.byKey(const Key('saveMedication')));
        await tester.tap(find.byKey(const Key('saveMedication')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        expect(find.textContaining('rather long name'), findsWidgets);
      });

      testWidgets('Today with notes and the pregnancy card', (tester) async {
        await setUpScreen(tester);
        await seed(
          tester,
          db,
          stage: LifeStage.pregnancy,
          stageStartedOn: testToday.addDays(-40),
          periodStarts: [testToday.addDays(-70)],
        );
        await pumpTithi(tester, db, localeCode: localeCode);
        await scrollThrough(tester);
        expect(find.byKey(const Key('pregnancyCard')), findsOneWidget);
      });

      testWidgets('planner with plans, and the plan editor', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await tester.runAsync(() async {
          final repo = DriftPlannerRepository(db);
          for (final (i, c) in PlanCategory.values.indexed) {
            await repo.save(
              PlanEvent(
                date: testToday.addDays(i * 3),
                title: 'A plan with a fairly long title number $i',
                category: c,
                notes: 'Some notes that go on for a while',
              ),
            );
          }
        });
        await pumpTithi(tester, db, localeCode: localeCode);
        await tester.tap(find.byKey(const Key('navPlanner')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        await tester.tap(find.byKey(const Key('addPlan')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        expect(find.byKey(const Key('savePlan')), findsOneWidget);
      });

      testWidgets('insights with data', (tester) async {
        await setUpScreen(tester);
        await seed(
          tester,
          db,
          periodStarts: [
            for (var i = 5; i >= 0; i--) testToday.addDays(-10 - 28 * i),
          ],
        );
        await pumpTithi(tester, db, localeCode: localeCode);
        await tester.tap(find.byKey(const Key('navInsights')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        await scrollTo(tester, find.byKey(const Key('insightCycles')));
        expect(find.byKey(const Key('insightCycles')), findsOneWidget);
      });

      testWidgets('weight screen with data, goal, and its dialogs', (
        tester,
      ) async {
        await setUpScreen(tester);
        final starts = [
          for (var i = 4; i >= 0; i--) testToday.addDays(-10 - 28 * i),
        ];
        await seed(tester, db, periodStarts: starts);
        await tester.runAsync(() async {
          final settings = DriftSettingsRepository(db);
          await settings.save(
            (await settings.get()).copyWith(
              weightEnabled: true,
              weightUnit: WeightUnit.lb,
              goalWeightKg: 58,
            ),
          );
          final weights = DriftWeightRepository(db);
          for (var d = 120; d >= 0; d -= 4) {
            await weights.save(
              WeightEntry(
                date: testToday.addDays(-d),
                kg: 62 + (d % 28 > 20 ? 0.9 : 0) - d / 100,
              ),
            );
          }
        });
        await pumpTithi(tester, db, localeCode: localeCode);
        goTo(tester, '/weight');
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        await scrollTo(tester, find.byKey(const Key('weightPattern')));
        expect(find.byKey(const Key('weightPattern')), findsOneWidget);

        await scrollTo(tester, find.byKey(const Key('weightGoalEdit')));
        await tester.tap(find.byKey(const Key('weightGoalEdit')));
        await tester.pumpAndSettle();
        await tester.enterText(find.byKey(const Key('goalField')), '5');
        await tester.pump();
        expectNoClippedText(tester);
        await tester.tap(find.text(l10n.actionCancel));
        await tester.pumpAndSettle();

        await scrollTo(tester, find.byKey(const Key('addWeight')));
        await tester.tap(find.byKey(const Key('addWeight')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('weightReplaceNote')), findsOneWidget);
        await tester.enterText(find.byKey(const Key('weightField')), '5');
        await tester.pump();
        expectNoClippedText(tester);
        await tester.tap(find.text(l10n.actionCancel));
        await tester.pumpAndSettle();

        goTo(tester, '/settings');
        await tester.pumpAndSettle();
        await scrollTo(tester, find.byKey(const Key('weightUnit')));
        expectNoClippedText(tester);
        goTo(tester, '/log/${testToday.toIso()}');
        await tester.pumpAndSettle();
        await scrollTo(tester, find.byKey(const Key('logOpenWeight')));
        expectNoClippedText(tester);
      });

      testWidgets('reminders, all on', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await tester.runAsync(() async {
          final repo = DriftReminderRepository(db);
          for (final t in ReminderType.values) {
            await repo.save(
              ReminderSetting.defaults(t).copyWith(enabled: true),
            );
          }
        });
        await pumpTithi(
          tester,
          db,
          localeCode: localeCode,
          notifications: FakeNotificationGateway(granted: false, exact: false),
        );
        goTo(tester, '/settings/reminders');
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        await scrollTo(tester, find.byKey(const Key('sendTest')));
        expect(find.byKey(const Key('sendTest')), findsOneWidget);
      });

      testWidgets('Ask Tithi with answers', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await tester.runAsync(() async {
          final repo = DriftSettingsRepository(db);
          final s = await repo.get();
          await repo.save(s.copyWith(aiAssistantEnabled: true));
        });
        await pumpTithi(tester, db, localeCode: localeCode);
        goTo(tester, '/insights/ask');
        await tester.pumpAndSettle();
        // An empty chat with every suggestion.
        await scrollThrough(tester);
        // One suggestion (the rest then go), then typed questions.
        await scrollTo(tester, find.byKey(const Key('ask_nextPeriod')));
        await tester.tap(find.byKey(const Key('ask_nextPeriod')));
        await tester.pumpAndSettle();
        for (final q in [
          'Why is my period late?',
          'What should I tell my doctor?',
          'I feel faint',
        ]) {
          await tester.enterText(find.byKey(const Key('askField')), q);
          await tester.tap(find.byKey(const Key('askSend')));
          await tester.pumpAndSettle();
        }
        await scrollThrough(tester);
        expect(find.byKey(const Key('askField')), findsOneWidget);
      });

      testWidgets('Ask Tithi opt-in', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await pumpTithi(tester, db, localeCode: localeCode);
        goTo(tester, '/insights/ask');
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        expect(find.byKey(const Key('askTurnOn')), findsOneWidget);
      });

      testWidgets('settings', (tester) async {
        await setUpScreen(tester);
        await seed(tester, db);
        await pumpTithi(tester, db, localeCode: localeCode);
        await tester.tap(find.byKey(const Key('navSettings')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        expect(find.text(l10n.settingsDisclaimerTitle), findsOneWidget);
      });

      testWidgets('privacy and security, privacy page, delete dialog', (
        tester,
      ) async {
        await setUpScreen(tester);
        await seed(tester, db);
        await tester.runAsync(() async {
          final repo = DriftSettingsRepository(db);
          await repo.save((await repo.get()).copyWith(lockType: LockType.pin));
        });
        await pumpTithi(tester, db, localeCode: localeCode);
        // No PIN is stored, so the app opens; the screen shows "lock on".
        goTo(tester, Routes.security);
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        await tester.tap(find.byKey(const Key('deleteAll')));
        await tester.pumpAndSettle();
        expectNoClippedText(tester);
        expect(find.byKey(const Key('deleteEverything')), findsOneWidget);
        // At large text sizes the dialog body scrolls.
        await tester.ensureVisible(find.byKey(const Key('deleteUnderstand')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('deleteUnderstand')));
        await tester.pumpAndSettle();
        expectNoClippedText(tester);
        Navigator.of(tester.element(find.byKey(const Key('deleteDialog'))))
            .pop();
        await tester.pumpAndSettle();
        goTo(tester, Routes.privacy);
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        expect(find.text(l10n.settingsDisclaimerTitle), findsOneWidget);
      });

      testWidgets('lock screen with a message, and choosing a PIN', (
        tester,
      ) async {
        await setUpScreen(tester);
        await seed(tester, db);
        final env = testEnvironment();
        await tester.runAsync(() async {
          final repo = DriftSettingsRepository(db);
          await repo.save((await repo.get()).copyWith(lockType: LockType.pin));
          await LockStore(
            env.memory,
            clock: FixedClock(testNow),
            kdf: const KdfParams(memoryKiB: 64, iterations: 1, parallelism: 1),
            isolate: false,
          ).setPin('2468');
        });
        await pumpTithi(tester, db, localeCode: localeCode, environment: env);
        await settleReal(tester);
        expect(find.byKey(const Key('lockScreen')), findsOneWidget);
        for (final d in ['1', '1', '1', '1']) {
          await tester.tap(find.byKey(Key('pin_$d')));
          await tester.pump();
        }
        await tester.tap(find.byKey(const Key('pinSubmit')));
        await settleReal(tester);
        expect(find.byKey(const Key('pinMessage')), findsOneWidget);
        await scrollThrough(tester);
        await tester.tap(find.byKey(const Key('lockForgot')));
        await tester.pumpAndSettle();
        expectNoClippedText(tester);
      });

      testWidgets('report, spreadsheet, backup and partner screens', (
        tester,
      ) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await pumpTithi(tester, db, localeCode: localeCode);
        for (final route in [
          Routes.report,
          Routes.csvExport,
          Routes.backup,
          Routes.partner,
        ]) {
          goTo(tester, route);
          await tester.pumpAndSettle();
          await scrollThrough(tester);
        }
        expect(find.byKey(const Key('partnerNothing')), findsOneWidget);
      });

      testWidgets('import: start, columns, dates, preview and done', (
        tester,
      ) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        final files = FakeFileGateway()
          ..toOpen = PickedFile(
            'period-history-exported-from-another-app-2026.csv',
            Uint8List.fromList(
              utf8.encode(
                'Start date,End date\n03/04/2026,07/04/2026\n'
                '02/05/2026,06/05/2026\nsoon,\n',
              ),
            ),
          );
        await pumpTithi(tester, db, localeCode: localeCode, files: files);
        goTo(tester, Routes.csvImport);
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        await tester.tap(find.byKey(const Key('importPick')));
        await settleReal(tester);
        await scrollThrough(tester);
        await scrollTo(tester, find.byKey(const Key('importDayFirst')));
        await tester.tap(find.byKey(const Key('importDayFirst')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        await scrollTo(tester, find.byKey(const Key('importPreview')));
        await tester.tap(find.byKey(const Key('importPreview')));
        await settleReal(tester);
        await scrollThrough(tester);
        expect(find.byKey(const Key('importSkipped')), findsOneWidget);
        await scrollTo(tester, find.byKey(const Key('importConfirm')));
        await tester.tap(find.byKey(const Key('importConfirm')));
        await settleReal(tester);
        await scrollThrough(tester);
        expect(find.byKey(const Key('importDone')), findsOneWidget);
      });

      testWidgets('partner share with every field, the name and support', (
        tester,
      ) async {
        await setUpScreen(tester);
        await seed(tester, db, periodStarts: regularStarts());
        await tester.runAsync(() async {
          final settings = DriftSettingsRepository(db);
          await settings.save(
            (await settings.get()).copyWith(userName: 'Anjali Shrestha'),
          );
        });
        await pumpTithi(tester, db, localeCode: localeCode);
        goTo(tester, Routes.partner);
        await tester.pumpAndSettle();
        for (final key in [
          'partner_nextPeriod',
          'partner_periodNow',
          'partner_phase',
          'partner_fertileWindow',
          'partner_mood',
          'partner_symptoms',
          'partnerName',
          'partnerSupport',
        ]) {
          await scrollTo(tester, find.byKey(Key(key)));
          await tester.tap(find.byKey(Key(key)));
          await tester.pumpAndSettle();
        }
        await scrollTo(tester, find.byKey(const Key('partnerSupportLine')));
        expect(find.byKey(const Key('partnerSupportLine')), findsOneWidget);
        await tester.drag(
          find.byType(Scrollable).hitTestable().first,
          const Offset(0, 5000),
        );
        await tester.pumpAndSettle();
        await scrollThrough(tester);
        // Neutral wording too.
        await scrollTo(tester, find.byKey(const Key('partnerNeutral')));
        await tester.tap(find.byKey(const Key('partnerNeutral')));
        await tester.pumpAndSettle();
        await scrollThrough(tester);
      });
    });
  }
}
