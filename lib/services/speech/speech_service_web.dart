import 'package:flutter/foundation.dart';

/// Browser preview intentionally disables native Sherpa ONNX and microphone I/O.
/// Keep the same public speech contract used by original capture widgets.
abstract interface class CaptureSpeechService {
  Future<bool> initialize();
  Future<bool> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
    ValueChanged<bool>? onListeningChanged,
    ValueChanged<String>? onError,
  });
  Future<void> stopListening();
  Future<void> cancelListening();
  bool get isListening;
}

class SpeechService implements CaptureSpeechService {
  SpeechService._();
  static final SpeechService instance = SpeechService._();

  @override
  bool get isListening => false;

  @override
  Future<bool> initialize() async => false;

  @override
  Future<bool> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
    ValueChanged<bool>? onListeningChanged,
    ValueChanged<String>? onError,
  }) async {
    onError?.call('web_preview_speech_unavailable');
    return false;
  }

  @override
  Future<void> stopListening() async {}

  @override
  Future<void> cancelListening() async {}
}
