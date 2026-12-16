import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/app.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
import 'package:tithi/features/calendar/presentation/calendar_screen.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';
import 'package:tithi/features/security/app_lock.dart';
import 'package:tithi/features/security/data/lock_store.dart';
import 'package:tithi/features/security/data/secret_store.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

final l10n = lookupAppLocalizations(const Locale('en'));

const pin = '2468';

LockStore lightStore(SecretStore secrets, MutableClock clock) => LockStore(
  secrets,
  clock: clock,
  kdf: const KdfParams(memoryKiB: 64, iterations: 1, parallelism: 1),
  isolate: false,
);

/// The lock screen (or a PIN page) is the only thing a finder can see.
final lockScreen = find.byKey(const Key('lockScreen'));
final appShown = find.byKey(const Key('navSettings'));

Future<void> enterPin(WidgetTester tester, String digits) async {
  for (final d in digits.split('')) {
    await tester.tap(find.byKey(Key('pin_$d')));
    await tester.pump();
  }
  await tester.tap(find.byKey(const Key('pinSubmit')));
  await settleReal(tester);
}

/// Sends a lifecycle change the way the engine does: Flutter then walks
/// through the states in between (resumed → inactive → hidden → paused).
Future<void> lifecycle(WidgetTester tester, AppLifecycleState state) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/lifecycle',
    const StringCodec().encodeMessage(state.toString()),
    (_) {},
  );
  await tester.pumpAndSettle();
}

/// The system back button.
Future<void> pressBack(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute')),
    (_) {},
  );
  await tester.pumpAndSettle();
}

LockStatus lockStatus(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(TithiApp, skipOffstage: false)),
).read(appLockProvider);

/// Lets the wipe run outside the fake-async zone until the app restarts
/// (the progress dialog spins forever, so the UI cannot settle).
Future<void> waitForRestart(WidgetTester tester, TestEnvironment env) async {
  for (var i = 0; i < 30 && env.restarts == 0; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The app's router, found even while the app is hidden behind the lock.
GoRouter appRouter(WidgetTester tester) => GoRouter.of(
  tester.element(find.byType(Navigator, skipOffstage: false).first),
);

void main() {
  late AppDatabase db;
  late TestEnvironment env;
  late MutableClock clock;

  setUp(() {
    db = newTestDatabase();
    clock = MutableClock(testNow);
  });
  tearDown(() => closeTestDatabase(db));

  /// An onboarded app with history; with [lock] set, a PIN is stored and
  /// the lock is on.
  Future<void> start(
    WidgetTester tester, {
    LockType lock = LockType.pin,
    int autoLock = 0,
    FakeBiometricGateway? biometric,
    FakePrivacyPlatform? privacy,
  }) async {
    env = testEnvironment();
    await seed(tester, db, periodStarts: regularStarts());
    await tester.runAsync(() async {
      if (lock != LockType.none) {
        await lightStore(env.memory, clock).setPin(pin);
      }
      final repo = DriftSettingsRepository(db);
      await repo.save(
        (await repo.get()).copyWith(lockType: lock, autoLockSeconds: autoLock),
      );
    });
    await pumpTithi(
      tester,
      db,
      environment: env,
      clock: clock,
      biometric: biometric,
      privacy: privacy,
    );
    await settleReal(tester);
  }

  group('locked app', () {
    testWidgets('starts locked: nothing of the app can be seen or reached', (
      tester,
    ) async {
      await start(tester);
      expect(lockScreen, findsOneWidget);
      expect(appShown, findsNothing);
      // Hidden from TalkBack too.
      final semantics = tester.ensureSemantics();
      expect(find.bySemanticsLabel(RegExp('Cycle day')), findsNothing);
      semantics.dispose();
      expect(find.byKey(const Key('lockForgot')), findsOneWidget);
    });

    testWidgets('a wrong PIN is refused, the right one opens the app', (
      tester,
    ) async {
      await start(tester);
      await enterPin(tester, '1111');
      expect(find.text(l10n.pinWrong), findsOneWidget);
      await enterPin(tester, '2222');
      expect(find.text(l10n.pinWrongLeft(3)), findsOneWidget);
      expect(appShown, findsNothing);

      // Too short: the submit key stays off.
      for (final d in ['2', '4', '6']) {
        await tester.tap(find.byKey(Key('pin_$d')));
      }
      await tester.pump();
      final submit = tester.widget<TextButton>(
        find.descendant(
          of: find.byKey(const Key('pinSubmit')),
          matching: find.byType(TextButton),
        ),
      );
      expect(submit.onPressed, isNull);
      await tester.tap(find.byKey(const Key('pinBackspace')));
      await tester.tap(find.byKey(const Key('pinBackspace')));
      await tester.tap(find.byKey(const Key('pinBackspace')));
      await tester.pump();

      await enterPin(tester, pin);
      expect(lockScreen, findsNothing);
      expect(appShown, findsOneWidget);
    });

    testWidgets('five wrong tries make the next one wait', (tester) async {
      await start(tester);
      for (var i = 0; i < 5; i++) {
        await enterPin(tester, '0000');
      }
      expect(
        tester.widget<Text>(find.byKey(const Key('pinMessage'))).data,
        contains('Too many tries'),
      );
      // Even the right PIN is not checked until the wait is over.
      await enterPin(tester, pin);
      expect(lockScreen, findsOneWidget);
      clock.advance(const Duration(seconds: 31));
      await enterPin(tester, pin);
      expect(appShown, findsOneWidget);
    });

    testWidgets('the back button cannot get past the lock', (tester) async {
      await start(tester);
      await pressBack(tester);
      await pressBack(tester);
      expect(lockScreen, findsOneWidget);
      expect(appShown, findsNothing);

      // On a page deeper in the app: back while locked does not move it.
      await enterPin(tester, pin);
      appRouter(tester).go(Routes.security);
      await tester.pumpAndSettle();
      await lifecycle(tester, AppLifecycleState.paused);
      await lifecycle(tester, AppLifecycleState.resumed);
      expect(lockScreen, findsOneWidget);
      await pressBack(tester);
      expect(lockScreen, findsOneWidget);
      await enterPin(tester, pin);
      expect(
        appRouter(tester).state.matchedLocation,
        Routes.security,
        reason: 'back was swallowed by the lock, not passed to the app',
      );
    });

    testWidgets('a notification tap or link opens the page under the lock', (
      tester,
    ) async {
      await start(tester);
      appRouter(tester).go(Routes.calendar);
      await tester.pumpAndSettle();
      expect(lockScreen, findsOneWidget);
      expect(find.byType(CalendarScreen), findsNothing);
      await enterPin(tester, pin);
      expect(appRouter(tester).state.matchedLocation, Routes.calendar);
    });
  });

  group('auto-lock', () {
    testWidgets('"immediately" locks as soon as the app leaves the screen '
        '(home button or task switcher)', (tester) async {
      await start(tester);
      await enterPin(tester, pin);
      // The task switcher only makes the app inactive: still unlocked.
      await lifecycle(tester, AppLifecycleState.inactive);
      await lifecycle(tester, AppLifecycleState.resumed);
      expect(appShown, findsOneWidget);
      // Swiping to another app hides it.
      await lifecycle(tester, AppLifecycleState.hidden);
      // No frames are drawn in the background: ask the lock itself.
      expect(lockStatus(tester), LockStatus.locked);
      await lifecycle(tester, AppLifecycleState.resumed);
      expect(lockScreen, findsOneWidget);
    });

    testWidgets('after a minute away, not before', (tester) async {
      await start(tester, autoLock: 60);
      await enterPin(tester, pin);

      await lifecycle(tester, AppLifecycleState.paused);
      clock.advance(const Duration(seconds: 59));
      await lifecycle(tester, AppLifecycleState.resumed);
      expect(appShown, findsOneWidget);

      await lifecycle(tester, AppLifecycleState.paused);
      expect(lockStatus(tester), LockStatus.unlocked);
      clock.advance(const Duration(seconds: 60));
      await lifecycle(tester, AppLifecycleState.resumed);
      expect(lockScreen, findsOneWidget);
    });

    testWidgets('lock off: leaving and coming back never locks', (
      tester,
    ) async {
      await start(tester, lock: LockType.none);
      expect(appShown, findsOneWidget);
      await lifecycle(tester, AppLifecycleState.paused);
      clock.advance(const Duration(hours: 3));
      await lifecycle(tester, AppLifecycleState.resumed);
      expect(appShown, findsOneWidget);
    });
  });

  group('fingerprint', () {
    testWidgets('asked for at once; a match opens the app', (tester) async {
      final bio = FakeBiometricGateway();
      await start(tester, lock: LockType.biometric, biometric: bio);
      expect(bio.prompts, 1);
      expect(appShown, findsOneWidget);
    });

    testWidgets('no match: the PIN still works, and the fingerprint can be '
        'tried again', (tester) async {
      final bio = FakeBiometricGateway(succeed: false);
      await start(tester, lock: LockType.biometric, biometric: bio);
      expect(lockScreen, findsOneWidget);
      await tester.tap(find.byKey(const Key('lockBiometric')));
      await settleReal(tester);
      expect(bio.prompts, 2);
      expect(lockScreen, findsOneWidget);
      bio.succeed = true;
      await tester.tap(find.byKey(const Key('lockBiometric')));
      await settleReal(tester);
      expect(appShown, findsOneWidget);
    });

    testWidgets('the prompt itself does not count as leaving the app', (
      tester,
    ) async {
      // Lock "immediately", then switch from PIN to fingerprint: the
      // system prompt sends the app to the background and back.
      final bio = FakeBiometricGateway();
      await start(tester, biometric: bio);
      await enterPin(tester, pin);
      appRouter(tester).go(Routes.security);
      await settleReal(tester);
      bio.onPrompt = () {
        for (final s in [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(s);
        }
      };
      await tester.tap(find.byKey(const Key('lock_biometric')));
      await tester.pumpAndSettle();
      await enterPin(tester, pin);
      expect(bio.prompts, 1);
      expect(lockScreen, findsNothing);
      final settings = await tester.runAsync(
        () => DriftSettingsRepository(db).get(),
      );
      expect(settings!.lockType, LockType.biometric);
    });
  });

  group('Privacy and security screen', () {
    Future<void> openSecurity(WidgetTester tester) async {
      appRouter(tester).go(Routes.security);
      await tester.pumpAndSettle();
    }

    testWidgets('turning the PIN lock on, changing it, and off again', (
      tester,
    ) async {
      final privacy = FakePrivacyPlatform();
      await start(tester, lock: LockType.none, privacy: privacy);
      await openSecurity(tester);

      await tester.tap(find.byKey(const Key('lock_pin')));
      await tester.pumpAndSettle();
      await enterPin(tester, '1234');
      await enterPin(tester, '4321');
      expect(find.text(l10n.pinMismatch), findsOneWidget);
      await enterPin(tester, '1234');
      await enterPin(tester, '1234');
      expect(find.text(l10n.lockOnDone), findsOneWidget);

      var settings = await tester.runAsync(
        () => DriftSettingsRepository(db).get(),
      );
      expect(settings!.lockType, LockType.pin);
      expect(env.memory.values[LockStore.pinKey], isNot(contains('1234')));
      // Hidden in recent apps while the lock is on, whatever the switch.
      expect(privacy.hideInRecents, isTrue);
      final recents = tester.widget<TithiSwitchTile>(
        find.byKey(const Key('hideInRecents')),
      );
      expect(recents.value, isTrue);
      expect(recents.onChanged, isNull);

      // Auto-lock choice.
      await tester.tap(find.byKey(const Key('autoLock_300')));
      await settleReal(tester);
      settings = await tester.runAsync(() => DriftSettingsRepository(db).get());
      expect(settings!.autoLockSeconds, 300);

      // Change the PIN: the old one first.
      await tester.pump(const Duration(seconds: 6));
      await tester.tap(find.byKey(const Key('lockChangePin')));
      await tester.pumpAndSettle();
      await enterPin(tester, '9999');
      expect(find.text(l10n.pinWrong), findsOneWidget);
      await enterPin(tester, '1234');
      await enterPin(tester, '55667788');
      await enterPin(tester, '55667788');
      final check = await tester.runAsync(
        () => lightStore(env.memory, clock).check('55667788'),
      );
      expect(check, isA<PinCorrect>());

      // Off again needs the (new) PIN, and removes it.
      await tester.pump(const Duration(seconds: 6));
      await tester.tap(find.byKey(const Key('lock_none')));
      await tester.pumpAndSettle();
      await enterPin(tester, '55667788');
      settings = await tester.runAsync(() => DriftSettingsRepository(db).get());
      expect(settings!.lockType, LockType.none);
      expect(env.memory.values.containsKey(LockStore.pinKey), isFalse);
    });

    testWidgets('backing out of choosing a PIN leaves the lock off', (
      tester,
    ) async {
      await start(tester, lock: LockType.none);
      await openSecurity(tester);
      await tester.tap(find.byKey(const Key('lock_pin')));
      await tester.pumpAndSettle();
      await pressBack(tester);
      final settings = await tester.runAsync(
        () => DriftSettingsRepository(db).get(),
      );
      expect(settings!.lockType, LockType.none);
      expect(env.memory.values, isEmpty);
    });

    testWidgets('fingerprint: offered only when the phone has one', (
      tester,
    ) async {
      final bio = FakeBiometricGateway(available: false);
      await start(tester, lock: LockType.none, biometric: bio);
      await openSecurity(tester);
      await settleReal(tester);
      expect(
        tester
            .widget<RadioListTile<LockType>>(
              find.byKey(const Key('lock_biometric')),
            )
            .enabled,
        isFalse,
      );
      expect(find.text(l10n.lockBiometricUnavailable), findsOneWidget);
    });

    testWidgets('fingerprint lock: PIN first, then a fingerprint check', (
      tester,
    ) async {
      final bio = FakeBiometricGateway();
      await start(tester, lock: LockType.none, biometric: bio);
      await openSecurity(tester);
      await settleReal(tester);
      await tester.tap(find.byKey(const Key('lock_biometric')));
      await tester.pumpAndSettle();
      await enterPin(tester, '1357');
      await enterPin(tester, '1357');
      expect(bio.prompts, 1);
      final settings = await tester.runAsync(
        () => DriftSettingsRepository(db).get(),
      );
      expect(settings!.lockType, LockType.biometric);
    });

    testWidgets('hide in recent apps and the discreet icon reach Android', (
      tester,
    ) async {
      final privacy = FakePrivacyPlatform();
      await start(tester, lock: LockType.none, privacy: privacy);
      expect(privacy.hideInRecents, isTrue, reason: 'on by default');
      expect(privacy.discreetIcon, isNull, reason: 'not touched on start');
      await openSecurity(tester);

      await tester.tap(find.byKey(const Key('hideInRecents')));
      await settleReal(tester);
      expect(privacy.hideInRecents, isFalse);

      await tester.tap(find.byKey(const Key('discreetIcon')));
      await settleReal(tester);
      expect(privacy.discreetIcon, isTrue);
      await tester.tap(find.byKey(const Key('discreetIcon')));
      await settleReal(tester);
      expect(privacy.discreetIcon, isFalse);
    });

    testWidgets('the privacy page and its disclaimer', (tester) async {
      await start(tester, lock: LockType.none);
      await openSecurity(tester);
      await tester.tap(find.byKey(const Key('openPrivacy')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.privacyNeverTitle), findsOneWidget);
      await scrollTo(tester, find.text(l10n.settingsDisclaimerTitle));
      expect(find.text(l10n.settingsDisclaimerTitle), findsOneWidget);
    });
  });

  group('delete all data', () {
    testWidgets('needs the "I understand" box, then wipes and restarts', (
      tester,
    ) async {
      final privacy = FakePrivacyPlatform();
      await start(tester, lock: LockType.none, privacy: privacy);
      await tester.runAsync(
        () => env.memory.write('tithi.db_key.v1', 'k' * 64),
      );
      appRouter(tester).go(Routes.security);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('deleteAll')));
      await tester.tap(find.byKey(const Key('deleteAll')));
      await tester.pumpAndSettle();

      final delete = find.byKey(const Key('deleteEverything'));
      expect(tester.widget<FilledButton>(delete).onPressed, isNull);
      await tester.tap(find.byKey(const Key('deleteUnderstand')));
      await tester.pumpAndSettle();
      await tester.tap(delete);
      await tester.pump();
      expect(find.byKey(const Key('deleteWorking')), findsOneWidget);
      await waitForRestart(tester, env);

      expect(env.restarts, 1);
      expect(env.memory.values, isEmpty);
      expect(env.dataDirectory.listSync(), isEmpty);
      expect(privacy.hideInRecents, isTrue);
      expect(privacy.discreetIcon, isFalse);
    });

    testWidgets('cancel deletes nothing; "back up first" opens the backup', (
      tester,
    ) async {
      await start(tester, lock: LockType.none);
      appRouter(tester).go(Routes.security);
      await tester.pumpAndSettle();
      await scrollTo(tester, find.byKey(const Key('deleteAll')));
      await tester.tap(find.byKey(const Key('deleteAll')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.actionCancel));
      await tester.pumpAndSettle();
      expect(env.restarts, 0);

      await tester.tap(find.byKey(const Key('deleteAll')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('deleteBackupFirst')));
      await tester.pumpAndSettle();
      expect(appRouter(tester).state.matchedLocation, Routes.backup);
      expect(env.restarts, 0);
    });

    testWidgets('forgot PIN: the only way out is deleting everything', (
      tester,
    ) async {
      await start(tester);
      await tester.tap(find.byKey(const Key('lockForgot')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lockForgotDelete')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('deleteBackupFirst')), findsNothing);
      await tester.tap(find.byKey(const Key('deleteUnderstand')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('deleteEverything')));
      await tester.pump();
      await waitForRestart(tester, env);
      expect(env.restarts, 1);
      expect(env.memory.values, isEmpty);
      // Still locked until the app restarts on a fresh start.
      expect(appShown, findsNothing);
    });
  });
}
