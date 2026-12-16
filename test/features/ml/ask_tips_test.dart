import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/data_export/data/database_dump.dart';
import 'package:tithi/features/ml/domain/assistant.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

/// The suggested questions in Ask Tithi show on the first visit only.
void main() {
  group('Ask Tithi suggestions', () {
    late AppDatabase db;
    setUp(() => db = newTestDatabase());
    tearDown(() => closeTestDatabase(db));

    Future<void> setup(
      WidgetTester tester, {
      bool enabled = true,
      bool seen = false,
    }) async {
      await seed(tester, db, periodStarts: regularStarts());
      await tester.runAsync(() async {
        final repo = DriftSettingsRepository(db);
        await repo.save(
          (await repo.get()).copyWith(
            aiAssistantEnabled: enabled,
            askTithiSuggestionsSeen: seen,
          ),
        );
      });
    }

    Future<void> open(WidgetTester tester) async {
      goTo(tester, '/insights/ask');
      await tester.pumpAndSettle();
    }

    Future<void> leave(WidgetTester tester) async {
      goTo(tester, '/insights');
      await tester.pumpAndSettle();
    }

    Future<AppSettings> settings(WidgetTester tester) async =>
        (await tester.runAsync(() => DriftSettingsRepository(db).get()))!;

    /// Lets the screen's own save reach the database.
    Future<AppSettings> settingsOnceSeen(WidgetTester tester) async {
      for (var i = 0; i < 50; i++) {
        final s = await settings(tester);
        if (s.askTithiSuggestionsSeen) return s;
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      fail('the suggestions were never marked as seen');
    }

    final chips = find.byKey(const Key('askSuggestions'));

    testWidgets('show on the first open, then never after leaving or a '
        'restart', (tester) async {
      await setup(tester);
      await pumpTithi(tester, db);
      await open(tester);
      expect(chips, findsOneWidget);
      expect(find.text('Try asking'), findsOneWidget);

      await leave(tester);
      expect((await settingsOnceSeen(tester)).askTithiSuggestionsSeen, isTrue);
      await open(tester);
      expect(chips, findsNothing);
      expect(find.byKey(const Key('askField')), findsOneWidget);

      // A restart starts a new, empty chat: still no suggestions.
      await tester.pumpWidget(const SizedBox());
      await pumpTithi(tester, db);
      await open(tester);
      expect(chips, findsNothing);
    });

    testWidgets('seen as soon as shown: they stay for this visit, and a '
        'restart without leaving (closed from recent apps) hides them', (
      tester,
    ) async {
      await setup(tester);
      await pumpTithi(tester, db);
      await open(tester);
      expect((await settingsOnceSeen(tester)).askTithiSuggestionsSeen, isTrue);
      expect(chips, findsOneWidget);
      await tester.tap(find.byKey(const Key('ask_nextPeriod')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('answer_0')), findsOneWidget);
      // The asked one goes; the others stay for this visit.
      expect(find.byKey(const Key('ask_nextPeriod')), findsNothing);
      expect(chips, findsOneWidget);

      // Switching tabs keeps the screen (and this visit) alive.
      await tester.tap(find.byKey(const Key('navToday')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('navInsights')));
      await tester.pumpAndSettle();
      expect(chips, findsOneWidget);

      // The app is closed without leaving the screen, then opened again.
      await tester.pumpWidget(const SizedBox());
      await pumpTithi(tester, db);
      await open(tester);
      expect(chips, findsNothing);
    });

    testWidgets('opening while Ask Tithi is off does not use them up', (
      tester,
    ) async {
      await setup(tester, enabled: false);
      await pumpTithi(tester, db);
      await open(tester);
      expect(find.byKey(const Key('askTurnOn')), findsOneWidget);
      await leave(tester);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      expect((await settings(tester)).askTithiSuggestionsSeen, isFalse);

      await open(tester);
      await tester.tap(find.byKey(const Key('askTurnOn')));
      await tester.pumpAndSettle();
      expect(chips, findsOneWidget);
    });

    testWidgets('Settings can show them again, once', (tester) async {
      await setup(tester, seen: true);
      await pumpTithi(tester, db);
      await open(tester);
      expect(chips, findsNothing);

      goTo(tester, '/settings');
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('resetAskTips')));
      await tester.tap(find.byKey(const Key('resetAskTips')));
      await tester.pumpAndSettle();
      expect(
        find.text('Tips will show the next time you open Ask Tithi.'),
        findsOneWidget,
      );
      expect((await settings(tester)).askTithiSuggestionsSeen, isFalse);
      // Nothing to reset any more, so the item goes away.
      expect(find.byKey(const Key('resetAskTips')), findsNothing);

      await open(tester);
      expect(chips, findsOneWidget);
    });

    testWidgets('each suggestion goes once asked (tapped or typed); when '
        'all are asked, the section goes', (tester) async {
      await setup(tester);
      await pumpTithi(tester, db);
      await open(tester);
      expect(find.byKey(const Key('ask_fertile')), findsOneWidget);

      // Typing the same question removes its chip too.
      await tester.enterText(
        find.byKey(const Key('askField')),
        'When do I ovulate?',
      );
      await tester.tap(find.byKey(const Key('askSend')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('ask_fertile')), findsNothing);
      expect(find.byKey(const Key('ask_nextPeriod')), findsOneWidget);

      for (final intent in Assistant.suggestions) {
        final chip = find.byKey(Key('ask_${intent.name}'));
        if (chip.evaluate().isEmpty) continue;
        await tester.ensureVisible(chip);
        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(chip, findsNothing, reason: intent.name);
      }
      expect(chips, findsNothing);
      expect(find.text('Try asking'), findsNothing);
    });
  });

  group('restoring a backup', () {
    Future<void> setSeen(AppDatabase db, {required bool seen}) async {
      final repo = DriftSettingsRepository(db);
      await repo.save(
        (await repo.get()).copyWith(askTithiSuggestionsSeen: seen),
      );
    }

    Future<bool> seen(AppDatabase db) async =>
        (await DriftSettingsRepository(db).get()).askTithiSuggestionsSeen;

    test('an older backup never brings the suggestions back', () async {
      final old = AppDatabase(NativeDatabase.memory());
      addTearDown(old.close);
      await setSeen(old, seen: false);
      final backup = await DatabaseDump(old)
          .export(createdAt: DateTime(2026, 12, 1));

      final phone = AppDatabase(NativeDatabase.memory());
      addTearDown(phone.close);
      await setSeen(phone, seen: true);
      await DatabaseDump(phone).restore(backup);
      expect(await seen(phone), isTrue);
    });

    test('a backup made after seeing them keeps them seen', () async {
      final old = AppDatabase(NativeDatabase.memory());
      addTearDown(old.close);
      await setSeen(old, seen: true);
      final backup = await DatabaseDump(old)
          .export(createdAt: DateTime(2026, 12, 1));

      final phone = AppDatabase(NativeDatabase.memory());
      addTearDown(phone.close);
      await DatabaseDump(phone).restore(backup);
      expect(await seen(phone), isTrue);
    });

    test('the name comes back with the backup', () async {
      final old = AppDatabase(NativeDatabase.memory());
      addTearDown(old.close);
      final repo = DriftSettingsRepository(old);
      await repo.save((await repo.get()).copyWith(userName: 'Asha'));
      final backup = await DatabaseDump(old)
          .export(createdAt: DateTime(2026, 12, 1));

      final phone = AppDatabase(NativeDatabase.memory());
      addTearDown(phone.close);
      await DatabaseDump(phone).restore(backup);
      expect((await DriftSettingsRepository(phone).get()).userName, 'Asha');
    });
  });
}
