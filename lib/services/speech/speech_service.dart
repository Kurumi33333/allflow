import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:flutter/services.dart';

abstract interface class CaptureSpeechService {
  Future<bool> initialize();

  Future<void> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
  });

  Future<void> stopListening();

  bool get isListening;
}

class SpeechService implements CaptureSpeechService {
  SpeechService._();
  static final SpeechService instance = SpeechService._();

  final SpeechToText _speech = SpeechToText();
  bool _initialized = false;
  bool _initializationFailed = false;

  @override
  Future<bool> initialize() async {
    if (_initialized) return true;
    if (_initializationFailed) return false;
    try {
      _initialized = await _speech.initialize();
    } on PlatformException {
      _initialized = false;
    } on MissingPluginException {
      _initialized = false;
    }
    _initializationFailed = !_initialized;
    return _initialized;
  }

  @override
  Future<void> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
  }) async {
    if (!_initialized) {
      final ok = await initialize();
      if (!ok) return;
    }

    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
        } else if (onPartial != null) {
          onPartial(result.recognizedWords);
        }
      },
      listenOptions: SpeechListenOptions(
        localeId: 'zh_CN',
        listenMode: ListenMode.dictation,
        cancelOnError: true,
      ),
    );
  }

  @override
  Future<void> stopListening() async {
    await _speech.stop();
  }

  @override
  bool get isListening => _speech.isListening;

  void dispose() {
    _speech.stop();
    _speech.cancel();
  }
}
