import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/motion/motion.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  group('Haptics', () {
    test('taps only when enabled', () async {
      var count = 0;
      Future<void> perform() async => count++;
      await Haptics(enabled: false, perform: perform).tap();
      expect(count, 0);
      await Haptics(enabled: true, perform: perform).tap();
      expect(count, 1);
    });

    test('a phone without a vibration motor is not an error', () async {
      await Haptics(
        enabled: true,
        perform: () async => throw PlatformException(code: 'none'),
      ).tap();
    });
  });

  group('page transitions', () {
    Widget child() => const SizedBox(key: Key('page'));

    Future<Widget> transition(
      WidgetTester tester, {
      required bool reduced,
    }) async {
      late Widget built;
      final route = MaterialPageRoute<void>(builder: (_) => child());
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Builder(
            builder: (context) {
              built = const MotionAwarePageTransitionsBuilder()
                  .buildTransitions(
                    route,
                    context,
                    kAlwaysCompleteAnimation,
                    kAlwaysDismissedAnimation,
                    child(),
                  );
              return const SizedBox();
            },
          ),
        ),
      );
      return built;
    }

    testWidgets('animate briefly normally', (tester) async {
      expect(
        const MotionAwarePageTransitionsBuilder().transitionDuration,
        TithiTokens.motionMedium,
      );
      final built = await transition(tester, reduced: false);
      expect(built.key, isNot(const Key('page')));
    });

    testWidgets('are instant when motion is reduced', (tester) async {
      final built = await transition(tester, reduced: true);
      expect(built.key, const Key('page'));
    });
  });

  group('in the app', () {
    late AppDatabase db;

    setUp(() => db = newTestDatabase());
    tearDown(() => closeTestDatabase(db));

    bool reducedInApp(WidgetTester tester) =>
        reduceMotion(tester.element(find.byKey(const Key('todayCard'))));

    testWidgets('motion is full by default', (tester) async {
      await seed(tester, db, periodStarts: regularStarts());
      await pumpTithi(tester, db);
      expect(reducedInApp(tester), isFalse);
    });

    testWidgets('battery saver reduces motion', (tester) async {
      await seed(tester, db, periodStarts: regularStarts());
      await pumpTithi(
        tester,
        db,
        privacy: FakePrivacyPlatform(powerSave: true),
      );
      expect(reducedInApp(tester), isTrue);
    });

    testWidgets('"Remove animations" in Android reduces motion', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await seed(tester, db, periodStarts: regularStarts());
      await pumpTithi(tester, db);
      expect(reducedInApp(tester), isTrue);
    });

    testWidgets('the Settings switch turns haptics off', (tester) async {
      await seed(tester, db);
      await pumpTithi(tester, db);
      final vibrations = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            vibrations.add(call.arguments);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      goTo(tester, '/settings');
      await tester.pumpAndSettle();

      Future<void> toggle(String key) async {
        await scrollTo(tester, find.byKey(Key(key)));
        await tester.ensureVisible(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(Key(key)));
        await settleReal(tester);
      }

      // On by default: a switch gives a light tap.
      await toggle('discreetMode');
      expect(vibrations, isNotEmpty);

      await toggle('hapticsSwitch');
      final settings = await tester.runAsync(
        () => DriftSettingsRepository(db).get(),
      );
      expect(settings!.hapticsEnabled, isFalse);

      vibrations.clear();
      await toggle('discreetMode');
      expect(vibrations, isEmpty);
    });
  });
}
