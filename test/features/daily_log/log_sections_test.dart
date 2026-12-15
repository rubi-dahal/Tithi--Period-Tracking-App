import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/time/clock.dart';
import 'package:tithi/features/daily_log/data/drift_day_log_repository.dart';
import 'package:tithi/features/daily_log/domain/day_log.dart';
import 'package:tithi/features/daily_log/presentation/log_sections.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';
import 'package:tithi/features/tracking/data/drift_product_repository.dart';
import 'package:tithi/features/tracking/data/drift_symptom_repository.dart';
import 'package:tithi/features/tracking/domain/product.dart';
import 'package:tithi/features/tracking/domain/symptom.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  final day = testToday.addDays(-1);

  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> openLog(WidgetTester tester) async {
    await seed(tester, db);
    await pumpTithi(tester, db);
    goTo(tester, '/log/${day.toIso()}');
    await tester.pumpAndSettle();
  }

  Future<DayLog?> savedLog(WidgetTester tester) => tester.runAsync<DayLog?>(
    () => DriftDayLogRepository(db, FixedClock(testNow)).getDay(day),
  );

  Future<void> tapKey(WidgetTester tester, String key) async {
    await scrollTo(tester, find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> openMore(WidgetTester tester) async {
    await tapKey(tester, 'moreDetails');
  }

  group('symptoms', () {
    testWidgets('are grouped by category, mood included', (tester) async {
      await openLog(tester);
      await scrollTo(tester, find.text('Mood and mind'));
      expect(find.text('Mood and mind'), findsOneWidget);
      await scrollTo(tester, find.byKey(const Key('symptom_irritability')));
      expect(find.text('Irritability'), findsOneWidget);
    });

    testWidgets('screen readers hear the severity in words', (tester) async {
      await openLog(tester);
      await tapKey(tester, 'symptom_cramps');
      await tapKey(tester, 'symptom_cramps');
      expect(find.byTooltip('Cramps, moderate'), findsOneWidget);
    });

    testWidgets('add your own: saved, shown under "Your own", logged mild', (
      tester,
    ) async {
      await openLog(tester);
      await tapKey(tester, 'addSymptom');
      expect(find.text('Add a symptom'), findsOneWidget);

      // An empty name is refused.
      await tester.tap(find.byKey(const Key('symptomSave')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a name'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('symptomName')), 'Jaw pain');
      await tester.tap(find.byKey(const Key('symptomSave')));
      await tester.pumpAndSettle();

      final repo = DriftSymptomRepository(db);
      final custom = (await tester.runAsync(repo.getTypes))!
          .singleWhere((t) => t.isCustom);
      expect(custom.label, 'Jaw pain');
      final logs = (await tester.runAsync(() => repo.getRange(day, day)))!;
      expect(logs.single.symptomTypeId, custom.id);
      expect(logs.single.severity, SymptomSeverity.mild);
      await scrollTo(tester, find.byKey(Key('symptom_${custom.code}')));
      expect(find.text('Jaw pain ·'), findsOneWidget);
    });

    testWidgets('cancel adds nothing', (tester) async {
      await openLog(tester);
      await tapKey(tester, 'addSymptom');
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      final types = (await tester.runAsync(
        DriftSymptomRepository(db).getTypes,
      ))!;
      expect(types.where((t) => t.isCustom), isEmpty);
    });
  });

  group('products', () {
    Future<List<ProductLog>> saved(WidgetTester tester) async => (await tester
        .runAsync(() => DriftProductRepository(db).getRange(day, day)))!;

    testWidgets('each tap adds one; × clears', (tester) async {
      await openLog(tester);
      await tapKey(tester, 'product_pad');
      await tapKey(tester, 'product_pad');
      await tapKey(tester, 'product_tampon');
      var logs = await saved(tester);
      expect(
        {for (final l in logs) l.product: l.count},
        {PeriodProduct.pad: 2, PeriodProduct.tampon: 1},
      );
      expect(find.text('Pads · 2'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('product_pad')),
          matching: find.byTooltip('Delete'),
        ),
      );
      await tester.pumpAndSettle();
      logs = await saved(tester);
      expect(logs.map((l) => l.product), [PeriodProduct.tampon]);
    });
  });

  group('more details', () {
    testWidgets('is folded away until opened', (tester) async {
      await openLog(tester);
      expect(find.byKey(const Key('stress_3')), findsNothing);
      await openMore(tester);
      await scrollTo(tester, find.byKey(const Key('stress_3')));
      expect(find.byKey(const Key('stress_3')), findsOneWidget);
    });

    testWidgets('sleep, stress, sex drive, discharge, ovulation test save', (
      tester,
    ) async {
      await openLog(tester);
      await openMore(tester);
      await tapKey(tester, 'sleepMore'); // starts at 8
      await tapKey(tester, 'sleepLess'); // 7.5
      await tapKey(tester, 'sleepQuality_4');
      await tapKey(tester, 'stress_2');
      await tapKey(tester, 'libido_5');
      await tapKey(tester, 'discharge_eggWhite');
      await tapKey(tester, 'ovulation_peak');
      final log = (await savedLog(tester))!;
      expect(log.sleepHours, 7.5);
      expect(log.sleepQuality, 4);
      expect(log.stress, 2);
      expect(log.libido, 5);
      expect(log.discharge, DischargeType.eggWhite);
      expect(log.ovulationTest, OvulationTestResult.peak);
      expect(find.text('7.5 h'), findsOneWidget);
    });

    testWidgets('opens by itself when something in it is logged', (
      tester,
    ) async {
      await tester.runAsync(
        () => DriftDayLogRepository(
          db,
          FixedClock(testNow),
        ).save(DayLog(date: day, stress: 3)),
      );
      await openLog(tester);
      await scrollTo(tester, find.byKey(const Key('stress_3')));
      expect(
        tester.widget<ChoiceChip>(find.byKey(const Key('stress_3'))).selected,
        isTrue,
      );
    });

    testWidgets('temperature in °C saves; out of range shows an error and '
        'is not saved', (tester) async {
      await openLog(tester);
      await openMore(tester);
      await scrollTo(tester, find.byKey(const Key('bbt')));
      await tester.enterText(find.byKey(const Key('bbt')), '36.55');
      await tester.pumpAndSettle();
      expect((await savedLog(tester))!.bbtCelsius, 36.55);

      await tester.enterText(find.byKey(const Key('bbt')), '50');
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a temperature from 34.0 to 43.0'),
        findsOneWidget,
      );
      expect((await savedLog(tester))!.bbtCelsius, 36.55);

      await tester.enterText(find.byKey(const Key('bbt')), '');
      await tester.pumpAndSettle();
      expect((await savedLog(tester))?.bbtCelsius, isNull);
    });

    testWidgets('temperature in °F is stored in °C', (tester) async {
      await tester.runAsync(() async {
        final s = DriftSettingsRepository(db);
        await s.save(
          (await s.get()).copyWith(temperatureUnit: TemperatureUnit.fahrenheit),
        );
      });
      await openLog(tester);
      await openMore(tester);
      await scrollTo(tester, find.byKey(const Key('bbt')));
      expect(find.text('°F'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('bbt')), '97.7');
      await tester.pumpAndSettle();
      expect((await savedLog(tester))!.bbtCelsius, 36.5);
    });
  });

  test('BBT conversions round-trip', () {
    for (final c in [34.0, 36.5, 37.2, 43.0]) {
      final f = BbtField.toUnit(c, TemperatureUnit.fahrenheit);
      expect(
        BbtField.round2(BbtField.toCelsius(f, TemperatureUnit.fahrenheit)),
        c,
      );
    }
    expect(BbtField.toUnit(37, TemperatureUnit.celsius), 37);
  });
}
