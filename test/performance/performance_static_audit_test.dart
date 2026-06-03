import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('performance static audit', () {
    test(
        'keeps nested GridView/ListView behind shared wrappers or explicit padding',
        () {
      final dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));

      final rawScrollableFiles = <String>[];
      for (final file in dartFiles) {
        if (file.path.endsWith('app_page_scaffold.dart')) {
          continue;
        }
        final source = file.readAsStringSync();
        if (!source.contains('ListView(') && !source.contains('GridView(')) {
          continue;
        }
        if (source.contains('AppEmbeddedGridView') ||
            source.contains('padding: EdgeInsets') ||
            source.contains('padding: const EdgeInsets')) {
          continue;
        }
        rawScrollableFiles.add(file.path);
      }

      expect(rawScrollableFiles, isEmpty);
    });

    test('tracks known expensive visual primitives', () {
      final dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      final hits = <String>[];
      for (final file in dartFiles) {
        final source = file.readAsStringSync();
        if (source.contains('BackdropFilter') ||
            source.contains('ImageFilter.blur') ||
            source.contains('BoxShadow')) {
          hits.add(file.path);
        }
      }

      expect(hits, isNotEmpty);
      expect(hits.length, lessThan(20));
    });
  });
}
