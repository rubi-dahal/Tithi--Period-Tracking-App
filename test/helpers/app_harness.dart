import 'dart:io';

import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/app.dart';
import 'package:tithi/core/app_environment.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/database/database_providers.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/data_export/domain/backup_codec.dart';
import 'package:tithi/features/data_export/export_providers.dart';
import 'package:tithi/features/home_widget/widget_providers.dart';
import 'package:tithi/features/ml/data/litert_cycle_model.dart';
import 'package:tithi/features/ml/ml_providers.dart';
import 'package:tithi/features/reminders/reminder_providers.dart';
import 'package:tithi/features/security/app_lock.dart';
import 'package:tithi/features/security/data/lock_store.dart';
import 'package:tithi/features/security/data/secret_store.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import 'fake_platform.dart';

export 'fake_platform.dart';

/// "Now" for every widget test: Tuesday 15 December 2026, 10:00.
final testNow = DateTime(2026, 12, 15, 10);
final testToday = LocalDate(2026, 12, 15);

/// A typical phone screen in logical pixels (Pixel 7 class).
const phoneSize = Size(412, 915);

/// Sets the test surface to [logicalSize] at 2.625× density, undone after
/// the test.
void usePhoneScreen(WidgetTester tester, {Size logicalSize = phoneSize}) {
  tester.view
    ..devicePixelRatio = 2.625
    ..physicalSize = logicalSize * 2.625;
  addTearDown(tester.view.reset);
}

/// Pumps the whole app (router, theme, l10n) on [db] with a fixed clock, on
/// a phone-sized screen unless the test already chose one.
Future<void> pumpTithi(
  WidgetTester tester,
  AppDatabase db, {
  FakeNotificationGateway? notifications,
  FakeHomeWidgetGateway? widgets,
  LoadedModel? model,
  FakeFileGateway? files,
  FakePrivacyPlatform? privacy,
  FakeBiometricGateway? biometric,
  AppEnvironment? environment,
  Clock? clock,
  String? localeCode,
}) async {
  if (tester.view.devicePixelRatio != 2.625) usePhoneScreen(tester);
  if (localeCode != null) {
    await tester.runAsync(() async {
      final repo = DriftSettingsRepository(db);
      await repo.save((await repo.get()).copyWith(localeCode: localeCode));
    });
  }
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock ?? FixedClock(testNow)),
        appEnvironmentProvider.overrideWithValue(
          environment ?? testEnvironment(),
        ),
        privacyPlatformProvider.overrideWithValue(
          privacy ?? FakePrivacyPlatform(),
        ),
        biometricGatewayProvider.overrideWithValue(
          biometric ?? FakeBiometricGateway(available: false),
        ),
        // Light Argon2 settings on the test's own isolate.
        lockStoreProvider.overrideWith(
          (ref) => LockStore(
            ref.watch(secretStoreProvider),
            clock: ref.watch(clockProvider),
            kdf: const KdfParams(memoryKiB: 64, iterations: 1, parallelism: 1),
            isolate: false,
          ),
        ),
        notificationGatewayProvider.overrideWithValue(
          notifications ?? FakeNotificationGateway(),
        ),
        homeWidgetGatewayProvider.overrideWithValue(
          widgets ?? FakeHomeWidgetGateway(),
        ),
        // The baseline only, unless a test passes a model: the real TFLite
        // model is covered by test/features/ml.
        cycleModelProvider.overrideWith((ref) async => model),
        fileGatewayProvider.overrideWithValue(files ?? FakeFileGateway()),
        // Light Argon2 settings, on the test's own isolate: the real
        // settings are covered by test/features/data_export/backup_test.
        backupCodecProvider.overrideWithValue(
          BackupCodec(
            kdf: const KdfParams(memoryKiB: 64, iterations: 1, parallelism: 1),
            isolate: false,
          ),
        ),
      ],
      child: const TithiApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Temporary folders and in-memory secrets standing in for the phone's;
/// [restarts] counts calls to restart the app.
class TestEnvironment extends AppEnvironment {
  TestEnvironment._(Directory data, Directory cache, this.memory, this._count)
    : super(
        dataDirectory: data,
        cacheDirectory: () async => cache,
        secrets: memory,
        restart: () async => _count.value++,
      );

  final MemorySecretStore memory;
  final _Counter _count;

  int get restarts => _count.value;
}

class _Counter {
  int value = 0;
}

TestEnvironment testEnvironment() {
  final data = Directory.systemTemp.createTempSync('tithi_data');
  final cache = Directory.systemTemp.createTempSync('tithi_cache');
  addTearDown(() {
    for (final d in [data, cache]) {
      if (d.existsSync()) d.deleteSync(recursive: true);
    }
  });
  return TestEnvironment._(data, cache, MemorySecretStore(), _Counter());
}

/// Loads the app's own fonts (Inter, Fraunces, Noto Sans Devanagari), so
/// text is measured as on a phone rather than in the test font, which draws
/// every character as a full square.
Future<void> loadAppFonts() async {
  for (final (family, file) in [
    ('Inter', 'Inter-Variable.ttf'),
    ('Fraunces', 'Fraunces-Variable.ttf'),
    ('NotoSansDevanagari', 'NotoSansDevanagari-Variable.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

/// Lets work outside the fake-async zone (file reads, isolates) finish,
/// then settles the UI.
Future<void> settleReal(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
  }
}

/// Marks onboarding done and stores [periodStarts] as periods of
/// [periodLength] days. Runs outside the fake-async zone.
Future<void> seed(
  WidgetTester tester,
  AppDatabase db, {
  bool onboarded = true,
  LifeStage stage = LifeStage.track,
  Set<ConditionMode> conditions = const {},
  LocalDate? stageStartedOn,
  List<LocalDate> periodStarts = const [],
  int periodLength = 5,
}) async {
  await tester.runAsync(() async {
    final settings = DriftSettingsRepository(db);
    await settings.save(
      (await settings.get()).copyWith(
        onboardingDone: onboarded,
        lifeStage: stage,
        conditionModes: conditions,
        stageStartedOn: stageStartedOn,
      ),
    );
    final cycles = DriftCycleRepository(db);
    for (final s in periodStarts) {
      await cycles.add(
        Cycle(startDate: s, periodEndDate: s.addDays(periodLength - 1)),
      );
    }
  });
}

/// Four regular 28-day cycles; the last one started 10 days ago.
List<LocalDate> regularStarts() => [
  for (var i = 3; i >= 0; i--) testToday.addDays(-10 - 28 * i),
];

/// Navigates with the app's own router.
void goTo(WidgetTester tester, String location) {
  final context = tester.element(find.byType(Navigator).first);
  GoRouter.of(context).go(location);
}

/// The router location, for asserting where a tap led.
String currentLocation(WidgetTester tester) {
  final context = tester.element(find.byType(Navigator).first);
  // The top route, including pushed ones (the base URI ignores pushes).
  return GoRouter.of(context).state.matchedLocation;
}

/// Brings [finder] on screen in the list currently shown (not one kept
/// alive in another tab), searching down and then up. Lists build lazily,
/// so the target may not exist until it has been scrolled near.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final list = find
        .byElementPredicate(
          (e) =>
              e.widget is Scrollable &&
              (e.widget as Scrollable).axisDirection == AxisDirection.down &&
              (ModalRoute.of(e)?.isCurrent ?? true),
        )
        .hitTestable()
        .first;
    for (final dy in const [-200.0, 200.0]) {
      for (var i = 0; i < 80 && finder.evaluate().isEmpty; i++) {
        await tester.drag(list, Offset(0, dy));
        await tester.pump();
      }
      if (finder.evaluate().isNotEmpty) break;
    }
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}
