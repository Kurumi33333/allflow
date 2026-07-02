import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('bottom sheets use smooth sheets through the shared app wrapper', () {
    final offenders = <String>[];
    for (final file in _dartFiles('lib')) {
      final path = file.path.replaceAll('\\', '/');
      final source = file.readAsStringSync();
      if (source.contains('showModalBottomSheet')) {
        offenders.add(path);
      }
    }

    expect(offenders, isEmpty);

    final wrapper = File('lib/shared/widgets/app_bottom_sheet_scaffold.dart')
        .readAsStringSync();
    expect(wrapper, contains('package:smooth_sheets/smooth_sheets.dart'));
    expect(wrapper, contains('ModalSheetRoute<T>'));
    expect(wrapper, contains('SheetViewport'));
    expect(wrapper, contains('Sheet('));
  });

  test('bottom sheet option rows avoid native ListTile', () {
    final sheetFiles = _dartFiles('lib')
        .where((file) => file.path.replaceAll('\\', '/').contains('sheet'))
        .toList();
    final offenders = <String>[];
    for (final file in sheetFiles) {
      final source = file.readAsStringSync();
      if (source.contains('ListTile(')) {
        offenders.add(file.path.replaceAll('\\', '/'));
      }
    }

    expect(offenders, isEmpty);
  });

  test('bottom sheets keep outside-tap dismissal enabled', () {
    final wrapper = File('lib/shared/widgets/app_bottom_sheet_scaffold.dart')
        .readAsStringSync();
    final offenders = <String>[];

    expect(wrapper, contains('bool isDismissible = true'));
    expect(wrapper, contains('barrierDismissible: isDismissible'));
    expect(wrapper, contains('swipeDismissible: enableDrag'));

    for (final file in _dartFiles('lib')) {
      final source = file.readAsStringSync();
      if (source.contains('isDismissible: false')) {
        offenders.add(file.path.replaceAll('\\', '/'));
      }
    }

    expect(offenders, isEmpty);
  });
}

List<File> _dartFiles(String root) {
  return Directory(root)
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList(growable: false);
}
