import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Android declares speech recognition permissions and queries', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

    expect(manifest, contains('android.permission.RECORD_AUDIO'));
    expect(manifest, contains('android.speech.RecognitionService'));
  });

  test('iOS declares speech and microphone usage descriptions', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();

    expect(plist, contains('NSMicrophoneUsageDescription'));
    expect(plist, contains('NSSpeechRecognitionUsageDescription'));
  });

  test('macOS declares speech and microphone usage descriptions', () {
    final plist = File('macos/Runner/Info.plist').readAsStringSync();

    expect(plist, contains('NSMicrophoneUsageDescription'));
    expect(plist, contains('NSSpeechRecognitionUsageDescription'));
  });
}
