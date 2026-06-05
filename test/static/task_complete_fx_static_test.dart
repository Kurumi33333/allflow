import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('task complete feedback overlay is removed', () {
    expect(
      File('lib/shared/widgets/animations/app_task_complete_fx.dart')
          .existsSync(),
      isFalse,
    );

    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final sourceFile in sources) {
      final source = sourceFile.readAsStringSync();
      expect(source, isNot(contains('AppTaskCompleteFx')));
      expect(source, isNot(contains('app_task_complete_fx.dart')));
    }
  });
}
