import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android includes Chinese ML Kit text recognition dependency', () {
    final buildGradle = File('android/app/build.gradle.kts').readAsStringSync();

    expect(
      buildGradle,
      contains('com.google.mlkit:text-recognition-chinese:16.0.1'),
    );
  });
}
