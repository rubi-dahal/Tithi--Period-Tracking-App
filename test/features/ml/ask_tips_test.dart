import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/ml/domain/assistant.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

/// The suggested questions belong to a chat: they show while it is empty,
/// all go after the first question, and come back with a new chat (the
/// screen opened again, or the app restarted).
void main() {
  late AppDatabase db;
  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> setup(WidgetTester tester) async {
    await seed(tester, db, periodStarts: regularStarts());
    await tester.runAsync(() async {
      final repo = DriftSettingsRepository(db);
      await repo.save((await repo.get()).copyWith(aiAssistantEnabled: true));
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

  final chips = find.byKey(const Key('askSuggestions'));

  testWidgets('an empty chat shows every suggestion', (tester) async {
    await setup(tester);
    await pumpTithi(tester, db);
    await open(tester);
    expect(find.text('Try asking'), findsOneWidget);
    for (final intent in Assistant.suggestions) {
      expect(find.byKey(Key('ask_${intent.name}')), findsOneWidget);
    }
  });

  testWidgets('tapping one: answered, and all suggestions go', (tester) async {
    await setup(tester);
    await pumpTithi(tester, db);
    await open(tester);
    await tester.tap(find.byKey(const Key('ask_nextPeriod')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('answer_0')), findsOneWidget);
    expect(chips, findsNothing);
    expect(find.text('Try asking'), findsNothing);
  });

  testWidgets('typing a question: all suggestions go', (tester) async {
    await setup(tester);
    await pumpTithi(tester, db);
    await open(tester);
    await tester.enterText(find.byKey(const Key('askField')), 'hello');
    await tester.tap(find.byKey(const Key('askSend')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('answer_0')), findsOneWidget);
    expect(chips, findsNothing);
  });

  testWidgets('switching tabs keeps the chat, so they stay gone', (
    tester,
  ) async {
    await setup(tester);
    await pumpTithi(tester, db);
    await open(tester);
    await tester.tap(find.byKey(const Key('ask_fertile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('navToday')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('navInsights')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('answer_0')), findsOneWidget);
    expect(chips, findsNothing);
  });

  testWidgets('leaving clears the chat: next time they are back', (
    tester,
  ) async {
    await setup(tester);
    await pumpTithi(tester, db);
    await open(tester);
    await tester.tap(find.byKey(const Key('ask_nextPeriod')));
    await tester.pumpAndSettle();
    expect(chips, findsNothing);

    await leave(tester);
    await open(tester);
    expect(find.byKey(const Key('answer_0')), findsNothing);
    expect(chips, findsOneWidget);
  });

  testWidgets('a restart starts a new chat with the suggestions', (
    tester,
  ) async {
    await setup(tester);
    await pumpTithi(tester, db);
    await open(tester);
    await tester.tap(find.byKey(const Key('ask_nextPeriod')));
    await tester.pumpAndSettle();
    expect(chips, findsNothing);

    // Closed from recent apps without leaving the screen, then reopened.
    await tester.pumpWidget(const SizedBox());
    await pumpTithi(tester, db);
    await open(tester);
    expect(chips, findsOneWidget);
  });

  testWidgets('opened with a question (from the Today card): no suggestions', (
    tester,
  ) async {
    await setup(tester);
    await pumpTithi(tester, db);
    goTo(tester, '/insights/ask?q=late');
    await settleReal(tester);
    expect(find.byKey(const Key('answer_0')), findsOneWidget);
    expect(chips, findsNothing);
  });

  testWidgets('Settings has no "show tips again" item any more', (
    tester,
  ) async {
    await setup(tester);
    await pumpTithi(tester, db);
    goTo(tester, '/settings');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('resetAskTips')), findsNothing);
    expect(find.textContaining('tips again'), findsNothing);
  });
}
