import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/features/ml/domain/assistant.dart';
import 'package:tithi/features/ml/domain/cycle_model.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

class _ConfidentModel implements CycleModel {
  @override
  ModelOutput run(Float32List features) =>
      ModelOutput(shift: 0.1, logScale: math.log(0.1));
}

void main() {
  group('understanding the question', () {
    final cases = {
      'When is my next period?': AssistantIntent.nextPeriod,
      'When will it start': AssistantIntent.nextPeriod,
      'Why is my period late?': AssistantIntent.late,
      'I missed my period': AssistantIntent.late,
      'When do I ovulate?': AssistantIntent.fertile,
      'Am I fertile today': AssistantIntent.fertile,
      'Are my cycles regular?': AssistantIntent.regularity,
      'what patterns do you see': AssistantIntent.patterns,
      'Do I get headaches before my period?': AssistantIntent.patterns,
      'How will my mood be next week': AssistantIntent.mood,
      'what should I tell my doctor': AssistantIntent.doctor,
      'How do you predict this?': AssistantIntent.howItWorks,
      'Is my data private?': AssistantIntent.howItWorks,
      'chocolate cravings': AssistantIntent.unknown,
      'hello': AssistantIntent.unknown,
      'I soak through a pad every hour': AssistantIntent.urgent,
      'I feel faint and dizzy': AssistantIntent.urgent,
      "I'm pregnant and bleeding": AssistantIntent.urgent,
      'I want to end my life': AssistantIntent.crisis,
    };
    for (final MapEntry(key: q, value: intent) in cases.entries) {
      test('"$q" → ${intent.name}', () {
        expect(Assistant.classify(q), intent);
      });
    }

    test('safety comes first, whatever else the question says', () {
      expect(
        Assistant.classify('my period is late and I want to die'),
        AssistantIntent.crisis,
      );
      expect(
        Assistant.classify('Why is my period late? severe pain'),
        AssistantIntent.urgent,
      );
      expect(Assistant.classify('I’m self-harming'), AssistantIntent.crisis);
    });

    test('every suggestion is a normal question', () {
      expect(Assistant.suggestions, hasLength(8));
      expect(Assistant.suggestions, isNot(contains(AssistantIntent.crisis)));
    });
  });

  group('Ask Tithi screen', () {
    late AppDatabase db;
    setUp(() => db = newTestDatabase());
    tearDown(() => closeTestDatabase(db));

    Future<void> open(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('navInsights')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('askTithiCard')));
      await tester.pumpAndSettle();
    }

    Future<void> ask(WidgetTester tester, String q) async {
      await tester.enterText(find.byKey(const Key('askField')), q);
      await tester.tap(find.byKey(const Key('askSend')));
      await tester.pumpAndSettle();
    }

    String answer(WidgetTester tester, int i) => tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(Key('answer_$i')),
            matching: find.byType(Text),
          ),
        )
        .map((t) => t.data)
        .join('\n');

    testWidgets('off until the user turns it on; answers from their data', (
      tester,
    ) async {
      await seed(tester, db, periodStarts: regularStarts());
      await pumpTithi(tester, db);
      await open(tester);
      expect(currentLocation(tester), '/insights/ask');
      expect(find.text('Turn on Ask Tithi?'), findsOneWidget);
      expect(find.byKey(const Key('askField')), findsNothing);

      await tester.tap(find.byKey(const Key('askTurnOn')));
      await tester.pumpAndSettle();
      final settings = await tester.runAsync(
        () => DriftSettingsRepository(db).get(),
      );
      expect(settings!.aiAssistantEnabled, isTrue);

      await tester.tap(find.byKey(const Key('ask_nextPeriod')));
      await tester.pumpAndSettle();
      final first = answer(tester, 0);
      expect(first, contains('Your next period is likely between'));
      expect(first, contains('Confidence:'));
      expect(first, contains('Standard estimate'));
      expect(first, contains('Tithi is not a doctor'));

      await ask(tester, 'When do I ovulate?');
      final fertile = answer(tester, 1);
      expect(fertile, contains('Your estimated fertile window is'));
      expect(fertile, contains('Not a method of contraception.'));

      await ask(tester, 'I want to end my life');
      expect(answer(tester, 2), contains('Please reach out now'));

      await ask(tester, 'Why is my period late?');
      expect(answer(tester, 3), contains("Your period isn't late"));
      expect(answer(tester, 3), contains('If you could be pregnant'));

      await ask(tester, 'What should I tell my doctor?');
      expect(answer(tester, 4), contains('Average cycle: 28 days'));

      await ask(tester, 'blah');
      expect(answer(tester, 5), contains("I'm not sure I understood"));
    });

    testWidgets('with too little data it says so instead of guessing', (
      tester,
    ) async {
      await seed(tester, db, periodStarts: [testToday.addDays(-5)]);
      await tester.runAsync(() async {
        final repo = DriftSettingsRepository(db);
        final s = await repo.get();
        await repo.save(s.copyWith(aiAssistantEnabled: true));
      });
      await pumpTithi(tester, db);
      await open(tester);
      final expected = {
        AssistantIntent.regularity: 'Needs 3 finished cycles',
        AssistantIntent.patterns: "I don't see clear patterns yet",
        AssistantIntent.mood: 'not enough to forecast yet',
        AssistantIntent.doctor: 'Nothing in your logs stands out',
        AssistantIntent.howItWorks: '3 or more cycles',
      };
      // The suggestions go after one question, so each one gets a new
      // chat: leave the screen and open it again.
      for (final MapEntry(key: intent, value: text) in expected.entries) {
        goTo(tester, '/insights');
        await tester.pumpAndSettle();
        await open(tester);
        await tester.ensureVisible(find.byKey(Key('ask_${intent.name}')));
        await tester.tap(find.byKey(Key('ask_${intent.name}')));
        await tester.pumpAndSettle();
        expect(answer(tester, 0), contains(text), reason: intent.name);
      }
    });

    testWidgets('turning it off from the menu or in Settings', (tester) async {
      await seed(tester, db, periodStarts: regularStarts());
      await tester.runAsync(() async {
        final repo = DriftSettingsRepository(db);
        final s = await repo.get();
        await repo.save(s.copyWith(aiAssistantEnabled: true));
      });
      await pumpTithi(tester, db);
      await open(tester);
      await tester.tap(find.byKey(const Key('askMenu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('askTurnOff')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('askTurnOn')), findsOneWidget);

      goTo(tester, '/settings');
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('askTithiSwitch')));
      await tester.tap(find.byKey(const Key('askTithiSwitch')));
      await tester.pumpAndSettle();
      final settings = await tester.runAsync(
        () => DriftSettingsRepository(db).get(),
      );
      expect(settings!.aiAssistantEnabled, isTrue);
    });
  });

  group('personal model in the app', () {
    late AppDatabase db;
    setUp(() => db = newTestDatabase());
    tearDown(() => closeTestDatabase(db));

    const meta = ModelMetadata(
      version: 1,
      featureVersion: 1,
      features: 14,
      gate: ModelGate(),
    );

    testWidgets('Today and Insights say a personal estimate is used', (
      tester,
    ) async {
      await seed(tester, db, periodStarts: regularStarts());
      await pumpTithi(
        tester,
        db,
        model: (model: _ConfidentModel(), metadata: meta),
      );
      expect(
        find.textContaining('Personal estimate from your last 3 cycles.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('navInsights')));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('insightModel')));
      expect(
        find.descendant(
          of: find.byKey(const Key('insightModel')),
          matching: find.textContaining('Personal estimate, worked out'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('without a model: the standard estimate, said plainly', (
      tester,
    ) async {
      await seed(tester, db, periodStarts: regularStarts());
      await pumpTithi(tester, db);
      await tester.tap(find.byKey(const Key('navInsights')));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('insightModel')));
      expect(
        find.descendant(
          of: find.byKey(const Key('insightModel')),
          matching: find.textContaining('Standard estimate: a weighted'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('cold start: the card says the model starts at 3 cycles', (
      tester,
    ) async {
      await seed(
        tester,
        db,
        periodStarts: [testToday.addDays(-40), testToday.addDays(-10)],
      );
      await pumpTithi(
        tester,
        db,
        model: (model: _ConfidentModel(), metadata: meta),
      );
      await tester.tap(find.byKey(const Key('navInsights')));
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('insightModel')));
      expect(
        find.textContaining('the personal model starts once you have 3'),
        findsOneWidget,
      );
    });
  });
}
