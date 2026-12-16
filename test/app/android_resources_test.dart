import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every file-based Android resource that the manifest or another resource
/// points to (`@drawable/…`, `@mipmap/…`, `@layout/…`, `@xml/…`) must
/// exist in some qualifier folder; otherwise the release build fails at
/// resource linking, long after the tests have passed.
void main() {
  const res = 'android/app/src/main/res';

  Set<String> defined(String type) => {
    for (final dir in Directory(res).listSync().whereType<Directory>())
      if (dir.uri.pathSegments[dir.uri.pathSegments.length - 2] == type ||
          dir.uri.pathSegments[dir.uri.pathSegments.length - 2].startsWith(
            '$type-',
          ))
        for (final f in dir.listSync().whereType<File>())
          f.uri.pathSegments.last.split('.').first,
  };

  test('every referenced drawable, mipmap, layout and xml exists', () {
    final sources = [
      File('android/app/src/main/AndroidManifest.xml'),
      ...Directory(res)
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.xml')),
    ];
    final ref = RegExp(r'@(drawable|mipmap|layout|xml)/([A-Za-z0-9_]+)');
    final missing = <String>[];
    final cache = <String, Set<String>>{};
    for (final f in sources) {
      // tools:keep lists may use wildcards; those are not references.
      if (f.path.endsWith('keep.xml')) continue;
      final text = f.readAsStringSync().replaceAll(
        RegExp(r'<!--.*?-->', dotAll: true),
        '',
      );
      for (final m in ref.allMatches(text)) {
        final type = m.group(1)!;
        final name = m.group(2)!;
        if (!cache.putIfAbsent(type, () => defined(type)).contains(name)) {
          missing.add('${f.path}: @$type/$name');
        }
      }
    }
    expect(missing, isEmpty);
  });

  test('the launch theme has its window background', () {
    expect(defined('drawable'), contains('launch_background'));
  });
}
