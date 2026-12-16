import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/app/app.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/theme/tithi_theme.dart';
import 'package:tithi/core/widgets/tithi_mark.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

import '../helpers/app_harness.dart';
import '../helpers/test_database.dart';

/// Pictures of the brand and the calendar. If a change is intended, look at
/// the new pictures and run `flutter test --update-goldens test/goldens`.
///
/// The calendar pictures contain text, and each operating system draws the
/// edges of letters a little differently, so they are compared pixel for
/// pixel only on Windows, where they are made. Elsewhere (CI runs on Linux)
/// the same screens are still built and painted, so a crash or an overflow
/// still fails. The mark has no text and is compared everywhere.
void main() {
  Future<void> expectTextGolden(Finder finder, String file) async {
    expect(finder, findsOneWidget);
    if (Platform.isWindows) {
      await expectLater(finder, matchesGoldenFile(file));
    }
  }

  late AppDatabase db;

  setUpAll(loadAppFonts);
  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  for (final brightness in Brightness.values) {
    testWidgets('the mark at 48 px, ${brightness.name}', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: brightness == Brightness.light
              ? TithiTheme.light()
              : TithiTheme.dark(),
          home: Builder(
            builder: (context) => ColoredBox(
              color: Theme.of(context).colorScheme.surface,
              child: const Center(
                child: RepaintBoundary(
                  key: Key('mark'),
                  child: TithiMark(size: 48),
                ),
              ),
            ),
          ),
        ),
      );
      await expectLater(
        find.byKey(const Key('mark')),
        matchesGoldenFile('mark_48_${brightness.name}.png'),
      );
    });
  }

  Future<void> calendar(
    WidgetTester tester, {
    ThemeChoice palette = ThemeChoice.dustyRose,
    AppThemeMode mode = AppThemeMode.light,
    Widget Function(Widget app)? wrap,
  }) async {
    await seed(tester, db, periodStarts: regularStarts());
    await tester.runAsync(() async {
      final repo = DriftSettingsRepository(db);
      await repo.save(
        (await repo.get()).copyWith(theme: palette, themeMode: mode),
      );
    });
    await pumpTithi(tester, db, wrap: wrap);
    goTo(tester, Routes.calendar);
    await tester.pumpAndSettle();
  }

  for (final palette in ThemeChoice.values) {
    for (final mode in [AppThemeMode.light, AppThemeMode.dark]) {
      testWidgets('calendar, ${palette.name}, ${mode.name}', (tester) async {
        await calendar(tester, palette: palette, mode: mode);
        await expectTextGolden(
          find.byType(TithiApp),
          'calendar_${palette.name}_${mode.name}.png',
        );
      });
    }
  }

  testWidgets('calendar in grayscale: period, predicted and fertile days '
      'still read apart by shape', (tester) async {
    // Rec. 709 luma: what someone who sees no colour gets.
    const gray = ColorFilter.matrix([
      0.2126, 0.7152, 0.0722, 0, 0, //
      0.2126, 0.7152, 0.0722, 0, 0, //
      0.2126, 0.7152, 0.0722, 0, 0, //
      0, 0, 0, 1, 0, //
    ]);
    await calendar(
      tester,
      wrap: (app) => RepaintBoundary(
        key: const Key('grayscale'),
        child: ColorFiltered(colorFilter: gray, child: app),
      ),
    );
    await expectTextGolden(
      find.byKey(const Key('grayscale')),
      'calendar_grayscale.png',
    );
  });
}
