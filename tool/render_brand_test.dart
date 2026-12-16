// Renders Tithi's PNG brand files from the same painter the app uses.
// Not part of the test suite; run it when the mark or palette changes:
//
//   flutter test tool/render_brand_test.dart
//
// Writes the 512 px Play Store icon and previews to docs/brand/, and the
// legacy launcher PNGs to android/app/src/main/res/mipmap-*/ (Android 8+
// uses the adaptive icon in mipmap-anydpi-v26 instead; these are fallbacks).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tithi/core/theme/tithi_tokens.dart';
import 'package:tithi/core/widgets/tithi_mark.dart';
import 'package:tithi/features/settings/domain/app_settings.dart';

Future<void> renderPng(
  String path,
  int size, {
  required TithiMarkPainter painter,
  Color? square,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final s = Size(size.toDouble(), size.toDouble());
  if (square != null) canvas.drawRect(Offset.zero & s, Paint()..color = square);
  painter.paint(canvas, s);
  final image = await recorder.endRecording().toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(data!.buffer.asUint8List());
}

void main() {
  test('render brand PNGs', () async {
    final a = TithiTokens.palettes(ThemeChoice.dustyRose).primary;
    final n = TithiTokens.palettes(ThemeChoice.dustyRose).neutral;
    final light = TithiMarkPainter(
      moon: a[30]!,
      bloom: a[60]!,
      background: a[95],
    );
    final dark = TithiMarkPainter(
      moon: a[90]!,
      bloom: a[60]!,
      background: a[20],
    );

    // Play Store: full-bleed square (Google Play applies its own mask).
    await renderPng(
      'docs/brand/play_store_512.png',
      512,
      painter: TithiMarkPainter(moon: a[30]!, bloom: a[60]!),
      square: a[95],
    );
    for (final (dpi, px) in [
      ('mdpi', 48),
      ('hdpi', 72),
      ('xhdpi', 96),
      ('xxhdpi', 144),
      ('xxxhdpi', 192),
    ]) {
      await renderPng(
        'android/app/src/main/res/mipmap-$dpi/ic_launcher.png',
        px,
        painter: light,
      );
    }
    // Previews for checking legibility at 48 px on light and dark launchers.
    await renderPng(
      'docs/brand/icon_48_light.png',
      48,
      painter: light,
      square: n[94],
    );
    await renderPng(
      'docs/brand/icon_48_dark.png',
      48,
      painter: dark,
      square: n[10],
    );
    await renderPng(
      'docs/brand/icon_192_light.png',
      192,
      painter: light,
      square: n[94],
    );
    await renderPng(
      'docs/brand/icon_192_dark.png',
      192,
      painter: dark,
      square: n[10],
    );
    await renderPng(
      'docs/brand/mark_512.png',
      512,
      painter: TithiMarkPainter(moon: a[30]!, bloom: a[60]!),
    );
  });
}
