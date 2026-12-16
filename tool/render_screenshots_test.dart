// Renders Play Store screenshots (1080 × 1920, 9:16) from the real app
// with sample data. Not part of the test suite; run it after UI changes:
//
//   flutter test tool/render_screenshots_test.dart
//
// Writes docs/store/screenshots/<n>_<screen>.png. The sample name "Asha"
// and every value are made up: eight fairly regular cycles, a few logs and
// symptoms, and one plan.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/core/time/local_date.dart';
import 'package:tithi/features/cycle_engine/data/drift_cycle_repository.dart';
import 'package:tithi/features/cycle_engine/domain/cycle.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/planner/data/drift_planner_repository.dart';
import 'package:tithi/features/planner/domain/plan_event.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

import '../test/helpers/app_harness.dart';
import '../test/helpers/test_database.dart';

const _out = 'docs/store/screenshots';

Future<void> _shoot(WidgetTester tester, String name) async {
  await tester.pumpAndSettle();
  final image = await captureImage(tester.binding.rootElement!);
  final bytes = await tester.runAsync(() async {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  image.dispose();
  File('$_out/$name.png')
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(bytes!);
}

/// The Material icon font from the Flutter SDK (tests draw icons as boxes
/// without it).
Future<void> _loadIcons() async {
  final sdk = File(Platform.resolvedExecutable).parent.parent.parent.parent;
  final font = File(
    '${sdk.path}/artifacts/material_fonts/materialicons-regular.otf',
  );
  final bytes = font.readAsBytesSync();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

/// Eight fairly regular cycles ending 9 days ago, flow on period days, a
/// few moods and symptoms (cramps on day 1, headaches before each period),
/// and one plan.
Future<void> _seedSample(AppDatabase db) async {
  final clock = FixedClock(testNow);
  final cycles = DriftCycleRepository(db);
  final days = DriftDayLogRepository(db, clock);
  final symptoms = DriftSymptomRepository(db);
  final types = await symptoms.getTypes();
  int typeId(String code) => types.firstWhere((t) => t.code == code).id;

  const lengths = [28, 29, 27, 28, 30, 28, 27];
  var start = testToday.addDays(-9);
  final starts = <LocalDate>[start];
  for (final l in lengths.reversed) {
    start = start.addDays(-l);
    starts.insert(0, start);
  }
  const flows = [
    FlowLevel.heavy,
    FlowLevel.heavy,
    FlowLevel.medium,
    FlowLevel.light,
    FlowLevel.spotting,
  ];
  for (final (i, s) in starts.indexed) {
    await cycles.add(Cycle(startDate: s, periodEndDate: s.addDays(4)));
    for (final (d, flow) in flows.indexed) {
      await days.save(
        DayLog(
          date: s.addDays(d),
          flow: flow,
          mood: d < 2 ? 2 : 3,
          energy: d < 2 ? 2 : 3,
        ),
      );
    }
    await symptoms.logSymptom(
      SymptomLog(
        date: s,
        symptomTypeId: typeId('cramps'),
        severity: SymptomSeverity.moderate,
      ),
    );
    if (i > 0) {
      await symptoms.logSymptom(
        SymptomLog(
          date: s.addDays(-2),
          symptomTypeId: typeId('headache'),
          severity: SymptomSeverity.mild,
        ),
      );
    }
    // A good-energy day mid-cycle.
    await days.save(DayLog(date: s.addDays(12), mood: 5, energy: 5));
  }
  await DriftPlannerRepository(db).save(
    PlanEvent(
      date: testToday.addDays(5),
      title: 'Half marathon',
      category: PlanCategory.workout,
      notes: 'Bring water',
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await _loadIcons();
  });

  for (final mode in [AppThemeMode.light, AppThemeMode.dark]) {
    testWidgets('screenshots, ${mode.name}', (tester) async {
      // 1080 × 1920 px (9:16); the harness keeps a 2.625 ratio as set.
      tester.view
        ..devicePixelRatio = 2.625
        ..physicalSize = const Size(1080, 1920);
      addTearDown(tester.view.reset);

      final AppDatabase db = newTestDatabase();
      addTearDown(() => closeTestDatabase(db));
      await tester.runAsync(() async {
        await _seedSample(db);
        final repo = DriftSettingsRepository(db);
        final s = await repo.get();
        await repo.save(
          s.copyWith(
            onboardingDone: true,
            userName: 'Asha',
            discreetMode: false,
            theme: ThemeChoice.dustyRose,
            themeMode: mode,
            localeCode: 'en',
            lifeStage: LifeStage.track,
            conditionModes: const {},
          ),
        );
      });
      await pumpTithi(tester, db);
      await settleReal(tester);

      final suffix = mode == AppThemeMode.dark ? '_dark' : '';
      await _shoot(tester, '1_today$suffix');
      for (final (n, route, name) in [
        (2, Routes.calendar, 'calendar'),
        (3, Routes.insights, 'insights'),
        (4, Routes.log(testToday), 'daily_log'),
        (5, Routes.planner, 'planner'),
        (6, Routes.privacy, 'privacy'),
      ]) {
        goTo(tester, route);
        await settleReal(tester);
        await _shoot(tester, '${n}_$name$suffix');
      }
    });
  }
}
