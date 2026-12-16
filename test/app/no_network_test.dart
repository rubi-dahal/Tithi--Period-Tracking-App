import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Static checks that the app cannot send data anywhere (Phase 6 gate:
/// "no data leaves the device"). The release build is also inspected on the
/// built APK; see docs/PHASE_6_REPORT.md.
void main() {
  test('the release manifest does not ask for internet access', () {
    final main = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(main, isNot(contains('android.permission.INTERNET')));
    expect(main, isNot(contains('ACCESS_NETWORK_STATE')));
    // Only debug and profile builds (for the Flutter tools) may have it.
    for (final dir in Directory('android/app/src').listSync()) {
      final name = dir.uri.pathSegments.where((s) => s.isNotEmpty).last;
      final manifest = File('${dir.path}/AndroidManifest.xml');
      if (!manifest.existsSync() || name == 'debug' || name == 'profile') {
        continue;
      }
      expect(
        manifest.readAsStringSync(),
        isNot(contains('android.permission.INTERNET')),
        reason: manifest.path,
      );
    }
  });

  test('no networking code in the app', () {
    final banned = RegExp(
      r'HttpClient|WebSocket|Socket\.connect|RawSocket|'
      r'''package:(http|dio|web_socket_channel|firebase_\w+|'''
      r'''google_mobile_ads|sentry\w*)/''',
    );
    final offenders = <String>[];
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final lines = f.readAsLinesSync();
      for (final (i, line) in lines.indexed) {
        if (banned.hasMatch(line)) offenders.add('${f.path}:${i + 1}: $line');
      }
    }
    expect(offenders, isEmpty);
  });

  test('no networking, analytics or ads packages are dependencies', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final deps = RegExp(
      r'^dependencies:\n((?:[ \t]+.*\n|\n)*)',
      multiLine: true,
    ).firstMatch(pubspec)!.group(1)!;
    for (final name in [
      'http',
      'dio',
      'firebase_core',
      'firebase_analytics',
      'google_mobile_ads',
      'sentry_flutter',
      'amplitude_flutter',
      'mixpanel_flutter',
    ]) {
      expect(
        RegExp('^\\s+$name:', multiLine: true).hasMatch(deps),
        isFalse,
        reason: name,
      );
    }
  });
}
