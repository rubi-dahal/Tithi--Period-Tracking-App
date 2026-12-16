import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Colours come only from the theme (lib/core/theme). Anywhere else, a
/// literal colour would break the palettes, dark mode and contrast checks.
void main() {
  final literal = RegExp(
    r'Color\(0x|Colors\.|Color\.fromARGB|Color\.fromRGBO|PdfColor\(|PdfColors\.',
  );

  test('no colour literals outside lib/core/theme', () {
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final path = f.path.replaceAll(r'\', '/');
      if (path.startsWith('lib/core/theme/')) continue;
      if (path.endsWith('.g.dart') || path.startsWith('lib/l10n/gen/')) {
        continue;
      }
      final lines = f.readAsLinesSync();
      for (final (i, line) in lines.indexed) {
        final code = line.split('//').first;
        if (literal.hasMatch(code)) offenders.add('$path:${i + 1}: $line');
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('Android colours are generated, not typed by hand', () {
    const res = 'android/app/src/main/res';
    final colorNames = <String, Set<String>>{};
    for (final dir in ['values', 'values-night']) {
      final names = <String>{};
      for (final f in Directory('$res/$dir').listSync()) {
        if (f is File && f.path.endsWith('.xml')) {
          names.addAll(
            RegExp(r'<color name="([a-z0-9_]+)"')
                .allMatches(f.readAsStringSync())
                .map((m) => m.group(1)!),
          );
        }
      }
      colorNames[dir] = names;
    }
    // Every colour exists for light and dark.
    final generated = RegExp(r'<color name="([a-z0-9_]+)"')
        .allMatches(File('$res/values/tithi_colors.xml').readAsStringSync())
        .map((m) => m.group(1)!)
        .toSet();
    final generatedNight = RegExp(r'<color name="([a-z0-9_]+)"')
        .allMatches(
          File('$res/values-night/tithi_colors.xml').readAsStringSync(),
        )
        .map((m) => m.group(1)!)
        .toSet();
    expect(generatedNight, generated);

    // Every @color/ a resource or the manifest uses is defined.
    final used = <String>{};
    final files = [
      ...Directory(res).listSync(recursive: true).whereType<File>(),
      File('android/app/src/main/AndroidManifest.xml'),
    ];
    for (final f in files) {
      if (!f.path.endsWith('.xml')) continue;
      used.addAll(
        RegExp(r'@color/([a-z0-9_]+)')
            .allMatches(f.readAsStringSync())
            .map((m) => m.group(1)!),
      );
    }
    expect(used, isNotEmpty);
    for (final name in used) {
      expect(colorNames['values'], contains(name), reason: '@color/$name');
    }
  });

  test('every @drawable/ a resource uses exists', () {
    const res = 'android/app/src/main/res';
    final drawables = <String>{};
    for (final d in Directory(res).listSync().whereType<Directory>()) {
      final name = d.path.replaceAll(r'\', '/').split('/').last;
      if (!name.startsWith('drawable') && !name.startsWith('mipmap')) {
        continue;
      }
      for (final f in d.listSync().whereType<File>()) {
        drawables.add(
          f.path.replaceAll(r'\', '/').split('/').last.split('.').first,
        );
      }
    }
    for (final f in Directory(
      res,
    ).listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.xml')) continue;
      final xml = f.readAsStringSync().replaceAll(
        RegExp(r'<!--.*?-->', dotAll: true),
        '',
      );
      for (final m in RegExp(
        r'@(?:drawable|mipmap)/([a-z0-9_]+)(\*?)',
      ).allMatches(xml)) {
        if (m.group(2)!.isNotEmpty) continue; // a keep.xml wildcard
        expect(drawables, contains(m.group(1)), reason: '${f.path}: ${m[0]}');
      }
    }
  });

  test('no older launch background overrides the generated splash', () {
    // drawable-v21 would win over drawable/ on every supported Android.
    expect(
      Directory('android/app/src/main/res').listSync().where(
        (d) =>
            d is Directory &&
            File('${d.path}/launch_background.xml').existsSync(),
      ),
      hasLength(1),
    );
  });

  test(
    'the adaptive icon has background, foreground and a monochrome layer',
    () {
      final xml = File(
        'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml',
      ).readAsStringSync();
      expect(xml, contains('<background'));
      expect(xml, contains('<foreground'));
      expect(xml, contains('<monochrome'));
      for (final density in ['mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi']) {
        expect(
          File('android/app/src/main/res/mipmap-$density/ic_launcher.png')
              .existsSync(),
          isTrue,
          reason: density,
        );
      }
    },
  );

  test('each palette has its widget layout', () {
    for (final name in [
      'tithi_widget',
      'tithi_widget_plum',
      'tithi_widget_lavender',
    ]) {
      expect(
        File('android/app/src/main/res/layout/$name.xml').existsSync(),
        isTrue,
        reason: name,
      );
    }
  });
}
