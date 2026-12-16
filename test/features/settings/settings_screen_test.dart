import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> openSettings(WidgetTester tester) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    await tester.tap(find.byKey(const Key('navSettings')));
    await tester.pumpAndSettle();
  }

  Future<AppSettings> saved(WidgetTester tester) async =>
      (await tester.runAsync(() => DriftSettingsRepository(db).get()))!;

  testWidgets('switching to dark theme applies at once', (tester) async {
    await openSettings(tester);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect((await saved(tester)).themeMode, AppThemeMode.dark);
    final context = tester.element(find.text('Appearance'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('picking a palette saves it and recolours the app at once', (
    tester,
  ) async {
    await openSettings(tester);
    expect((await saved(tester)).theme, ThemeChoice.dustyRose);
    for (final choice in [
      ThemeChoice.plum,
      ThemeChoice.lavender,
      ThemeChoice.dustyRose,
    ]) {
      await tester.tap(find.byKey(Key('palette_${choice.name}')));
      await tester.pumpAndSettle();
      expect((await saved(tester)).theme, choice);
      final context = tester.element(find.text('Appearance'));
      expect(
        Theme.of(context).colorScheme.primary,
        TithiTokens.scheme(choice, Brightness.light).primary,
      );
      // Screen readers hear which palette is chosen.
      expect(
        tester.getSemantics(find.byKey(Key('palette_${choice.name}'))),
        isSemantics(isSelected: true, hasSelectedState: true),
      );
    }
  });

  testWidgets('cycle and period lengths step and save', (tester) async {
    await openSettings(tester);
    await tester.tap(find.byTooltip('Increase Typical cycle length'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Decrease Typical period length'));
    await tester.pumpAndSettle();
    final s = await saved(tester);
    expect(s.averageCycleLength, AppSettings.defaultCycleLength + 1);
    expect(s.averagePeriodLength, AppSettings.defaultPeriodLength - 1);
  });

  testWidgets('changing mode to pregnancy pauses predictions on Today', (
    tester,
  ) async {
    await openSettings(tester);
    await scrollTo(tester, find.byKey(const Key('stage_pregnancy')));
    await tester.tap(find.byKey(const Key('stage_pregnancy')));
    await tester.pumpAndSettle();
    expect((await saved(tester)).lifeStage, LifeStage.pregnancy);

    await tester.tap(find.byKey(const Key('navToday')));
    await tester.pumpAndSettle();
    expect(find.text('Predictions are paused'), findsOneWidget);
  });

  testWidgets('privacy and medical disclaimer are always visible', (
    tester,
  ) async {
    await openSettings(tester);
    await scrollTo(tester, find.text('Medical disclaimer'));
    expect(find.text('Privacy'), findsOneWidget);
    expect(
      find.textContaining('not a method of contraception'),
      findsOneWidget,
    );
  });

  testWidgets('condition modes toggle on and off and save', (tester) async {
    await openSettings(tester);
    await scrollTo(tester, find.byKey(const Key('condition_pcos')));
    await tester.tap(find.byKey(const Key('condition_pcos')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('condition_fibroids')));
    await tester.pumpAndSettle();
    expect((await saved(tester)).conditionModes, {
      ConditionMode.pcos,
      ConditionMode.fibroids,
    });
    await tester.tap(find.byKey(const Key('condition_pcos')));
    await tester.pumpAndSettle();
    expect((await saved(tester)).conditionModes, {ConditionMode.fibroids});
  });

  testWidgets('temperature unit saves', (tester) async {
    await openSettings(tester);
    await scrollTo(tester, find.byKey(const Key('temperatureUnit')));
    await tester.tap(find.text('°F'));
    await tester.pumpAndSettle();
    expect((await saved(tester)).temperatureUnit, TemperatureUnit.fahrenheit);
  });

  testWidgets('changing the mode records when it began; choosing the same '
      'mode again does not reset it', (tester) async {
    await openSettings(tester);
    await scrollTo(tester, find.byKey(const Key('stage_postpartum')));
    await tester.tap(find.byKey(const Key('stage_postpartum')));
    await tester.pumpAndSettle();
    var s = await saved(tester);
    expect(s.lifeStage, LifeStage.postpartum);
    expect(s.stageStartedOn, testToday);

    await tester.runAsync(
      () =>
          DriftSettingsRepository(db)
              .save(s.copyWith(stageStartedOn: testToday.addDays(-10))),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stage_postpartum')));
    await tester.pumpAndSettle();
    s = await saved(tester);
    expect(s.stageStartedOn, testToday.addDays(-10));
  });

  testWidgets('opens medications', (tester) async {
    await openSettings(tester);
    await scrollTo(tester, find.byKey(const Key('openMedications')));
    await tester.tap(find.byKey(const Key('openMedications')));
    await tester.pumpAndSettle();
    expect(currentLocation(tester), '/settings/medications');
  });
}
