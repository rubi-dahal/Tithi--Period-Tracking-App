import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/app.dart';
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
}) async {
  if (tester.view.devicePixelRatio != 2.625) usePhoneScreen(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(FixedClock(testNow)),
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
