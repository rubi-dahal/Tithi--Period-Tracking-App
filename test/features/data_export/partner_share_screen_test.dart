import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:tithi/app/router.dart';
import 'package:tithi/core/database/app_database.dart';
import 'package:tithi/core/l10n/l10n.dart';
import 'package:tithi/core/theme/tithi_theme.dart';
import 'package:tithi/core/widgets/tithi_switch_tile.dart';
import 'package:tithi/features/data_export/presentation/partner_share_screen.dart';
import 'package:tithi/features/settings/data/drift_settings_repository.dart';

import '../../helpers/app_harness.dart';
import '../../helpers/test_database.dart';

final l10n = lookupAppLocalizations(const Locale('en'));

Future<void> tapKey(WidgetTester tester, String key) async {
  await scrollTo(tester, find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

/// The card's lines, top to bottom.
List<String> cardLines(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(
    find.descendant(
      of: find.byKey(const Key('partnerPreview')),
      matching: find.byType(Text),
    ),
  ))
    t.data!,
];

void main() {
  late AppDatabase db;

  setUpAll(loadAppFonts);
  setUp(() => db = newTestDatabase());
  tearDown(() => closeTestDatabase(db));

  Future<void> settings(
    WidgetTester tester, {
    bool discreet = false,
    String? name,
  }) => tester.runAsync(() async {
    final repo = DriftSettingsRepository(db);
    await repo.save(
      (await repo.get()).copyWith(discreetMode: discreet, userName: name),
    );
  });

  Future<void> open(WidgetTester tester, {FakeFileGateway? files}) async {
    await pumpTithi(tester, db, files: files);
    goTo(tester, Routes.partner);
    await tester.pumpAndSettle();
  }

  bool switchOn(WidgetTester tester, String key) =>
      tester.widget<TithiSwitchTile>(find.byKey(Key(key))).value;

  testWidgets('nothing is picked by default, so nothing can be sent', (
    tester,
  ) async {
    await seed(tester, db, periodStarts: regularStarts());
    await settings(tester, name: 'Asha');
    await open(tester);

    for (final key in [
      'partner_nextPeriod',
      'partner_periodNow',
      'partner_phase',
      'partner_fertileWindow',
      'partner_mood',
      'partner_symptoms',
    ]) {
      await scrollTo(tester, find.byKey(Key(key)));
      expect(
        tester.widget<CheckboxListTile>(find.byKey(Key(key))).value,
        isFalse,
        reason: key,
      );
    }
    await scrollTo(tester, find.byKey(const Key('partnerSupport')));
    expect(switchOn(tester, 'partnerNeutral'), isFalse);
    expect(switchOn(tester, 'partnerName'), isFalse);
    expect(switchOn(tester, 'partnerSupport'), isFalse);
    await scrollTo(tester, find.byKey(const Key('partnerNothing')));
    expect(find.byKey(const Key('partnerPreview')), findsNothing);
    expect(find.byKey(const Key('partnerQr')), findsNothing);
    expect(find.byKey(const Key('partnerSend')), findsNothing);
    expect(find.byKey(const Key('partnerShareImage')), findsNothing);

    // The name or the support line alone is still nothing to send.
    await tapKey(tester, 'partnerName');
    await tapKey(tester, 'partnerSupport');
    expect(find.byKey(const Key('partnerNothing')), findsOneWidget);
  });

  testWidgets(
    'the card shows only the picked lines; text, QR and image match',
    (tester) async {
      await seed(tester, db, periodStarts: regularStarts());
      final files = FakeFileGateway();
      await open(tester, files: files);

      await tapKey(tester, 'partner_nextPeriod');
      await tapKey(tester, 'partner_phase');
      await scrollTo(tester, find.byKey(const Key('partnerPreview')));
      var lines = cardLines(tester);
      expect(lines, hasLength(3));
      expect(lines[0], startsWith('From Tithi, '));
      expect(lines[1], startsWith('Next period expected'));
      expect(lines[2], startsWith('Cycle phase'));
      expect(lines.join('\n'), isNot(contains('Fertile')));

      await tapKey(tester, 'partner_fertileWindow');
      await scrollTo(tester, find.byKey(const Key('partnerPreview')));
      lines = cardLines(tester);
      expect(lines, hasLength(4));
      expect(lines[3], contains('not a method of contraception'));

      final message = lines.join('\n');
      final qr = tester.widget<QrImageView>(find.byKey(const Key('partnerQr')));
      expect(qr, isNotNull);

      await tapKey(tester, 'partnerSend');
      expect(files.sharedTexts.single, message);

      await scrollTo(tester, find.byKey(const Key('partnerShareImage')));
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const Key('partnerShareImage')));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await settleReal(tester);
      final shared = files.sharedFiles.single;
      expect(shared.name, 'tithi-update.png');
      expect(shared.mimeType, 'image/png');
      // A PNG file, drawn at 3× the card's size.
      expect(shared.bytes.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
      final card = tester.getSize(find.byKey(const Key('partnerPreview')));
      final codec = (await tester.runAsync(
        () => ui.instantiateImageCodec(shared.bytes),
      ))!;
      final frame = (await tester.runAsync(codec.getNextFrame))!;
      expect(frame.image.width, (card.width * partnerImagePixelRatio).round());
      frame.image.dispose();
    },
  );

  testWidgets('discreet mode starts neutral wording; fertile is not offered', (
    tester,
  ) async {
    await seed(tester, db, periodStarts: regularStarts());
    await settings(tester, discreet: true);
    final files = FakeFileGateway();
    await open(tester, files: files);

    await scrollTo(tester, find.byKey(const Key('partnerNeutral')));
    expect(switchOn(tester, 'partnerNeutral'), isTrue);
    await scrollTo(tester, find.byKey(const Key('partner_fertileWindow')));
    final fertile = tester.widget<CheckboxListTile>(
      find.byKey(const Key('partner_fertileWindow')),
    );
    expect(fertile.onChanged, isNull);
    expect(fertile.value, isFalse);
    expect(find.text(l10n.partnerFertileNeutral), findsOneWidget);

    for (final key in [
      'partner_nextPeriod',
      'partner_periodNow',
      'partner_phase',
      'partner_symptoms',
    ]) {
      await tapKey(tester, key);
    }
    await scrollTo(tester, find.byKey(const Key('partnerPreview')));
    final text = cardLines(tester).join('\n');
    expect(text, startsWith('A quick update, '));
    expect(
      text,
      isNot(
        matches(
          RegExp(
            'period|fertile|ovulat|cycle|contracept|tithi',
            caseSensitive: false,
          ),
        ),
      ),
    );

    await scrollTo(tester, find.byKey(const Key('partnerShareImage')));
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('partnerShareImage')));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await settleReal(tester);
    expect(files.sharedFiles.single.name, 'update.png');

    // Turning neutral wording off brings the usual words and the fertile
    // window back.
    await tapKey(tester, 'partnerNeutral');
    await scrollTo(tester, find.byKey(const Key('partnerPreview')));
    expect(cardLines(tester).first, startsWith('From Tithi, '));
    await scrollTo(tester, find.byKey(const Key('partner_fertileWindow')));
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(const Key('partner_fertileWindow')),
          )
          .onChanged,
      isNotNull,
    );
  });

  testWidgets('the name is only included when chosen', (tester) async {
    await seed(tester, db, periodStarts: regularStarts());
    await open(tester);
    await scrollTo(tester, find.byKey(const Key('partnerName')));
    // No name saved: the switch is off and explains why.
    expect(
      tester
          .widget<TithiSwitchTile>(find.byKey(const Key('partnerName')))
          .onChanged,
      isNull,
    );
    expect(find.text(l10n.partnerNoName), findsOneWidget);

    await settings(tester, name: 'Asha');
    await tester.pumpAndSettle();
    expect(find.text(l10n.partnerIncludeNameHint('Asha')), findsOneWidget);
    await tapKey(tester, 'partner_phase');
    await scrollTo(tester, find.byKey(const Key('partnerPreview')));
    expect(cardLines(tester).join(), isNot(contains('Asha')));

    await tapKey(tester, 'partnerName');
    await scrollTo(tester, find.byKey(const Key('partnerPreview')));
    expect(cardLines(tester).first, startsWith('From Asha, via Tithi, '));
  });

  testWidgets('the "how to support" line is added when chosen', (tester) async {
    await seed(tester, db, periodStarts: regularStarts());
    final files = FakeFileGateway();
    await open(tester, files: files);
    await tapKey(tester, 'partner_mood');
    await scrollTo(tester, find.byKey(const Key('partnerPreview')));
    expect(find.byKey(const Key('partnerSupportLine')), findsNothing);

    await tapKey(tester, 'partnerSupport');
    await scrollTo(tester, find.byKey(const Key('partnerSupportLine')));
    expect(cardLines(tester).last, l10n.partnerSupport);
    await tapKey(tester, 'partnerSend');
    expect(files.sharedTexts.single, endsWith(l10n.partnerSupport));
  });

  testWidgets('a failing share sheet is reported', (tester) async {
    await seed(tester, db, periodStarts: regularStarts());
    await open(tester, files: FakeFileGateway(fail: true));
    await tapKey(tester, 'partner_phase');
    await tapKey(tester, 'partnerSend');
    expect(find.text(l10n.exportFailed), findsOneWidget);
  });

  group('the card in light and dark', () {
    Future<ui.Color> background(WidgetTester tester, ThemeData theme) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: RepaintBoundary(
                  key: key,
                  child: PartnerCard(
                    lines: [
                      'From Tithi, Dec 15:',
                      'Cycle phase: Luteal phase.',
                      l10n.partnerSupport,
                    ],
                    supportLine: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final pixel = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData();
        // A point inside the card, clear of the border and the text.
        final x = image.width ~/ 2;
        const y = 6;
        final i = (y * image.width + x) * 4;
        image.dispose();
        return ui.Color.fromARGB(
          data!.getUint8(i + 3),
          data.getUint8(i),
          data.getUint8(i + 1),
          data.getUint8(i + 2),
        );
      });
      return pixel!;
    }

    testWidgets('draws on the theme surface in both', (tester) async {
      final light = TithiTheme.light();
      final dark = TithiTheme.dark();
      final lightBg = await background(tester, light);
      final darkBg = await background(tester, dark);
      expect(
        lightBg.computeLuminance(),
        greaterThan(darkBg.computeLuminance()),
      );
      expect(lightBg, isSameColorAs(light.colorScheme.surfaceContainerLow));
      expect(darkBg, isSameColorAs(dark.colorScheme.surfaceContainerLow));
    });
  });
}
