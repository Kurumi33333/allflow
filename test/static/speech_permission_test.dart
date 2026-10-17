import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android declares microphone permission for on-device recognition', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

    expect(manifest, contains('android.permission.RECORD_AUDIO'));
    // Recognition runs on-device (sherpa-onnx); no system RecognitionService.
    expect(manifest, isNot(contains('android.speech.RecognitionService')));
  });

  test('iOS declares microphone usage description for on-device recognition',
      () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();

    expect(plist, contains('NSMicrophoneUsageDescription'));
    expect(plist, isNot(contains('NSSpeechRecognitionUsageDescription')));
  });

  test('macOS declares speech and microphone usage descriptions', () {
    final plist = File('macos/Runner/Info.plist').readAsStringSync();

    expect(plist, contains('NSMicrophoneUsageDescription'));
    expect(plist, contains('NSSpeechRecognitionUsageDescription'));
  });
}
