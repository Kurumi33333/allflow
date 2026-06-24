import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract interface class CaptureSpeechService {
  Future<bool> initialize();

  Future<bool> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
    ValueChanged<bool>? onListeningChanged,
    VoidCallback? onError,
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
  ValueChanged<bool>? _onListeningChanged;
  VoidCallback? _onError;

  @override
  Future<bool> initialize() async {
    if (_initialized) return true;
    if (_initializationFailed) return false;
    try {
      _initialized = await _speech.initialize(
        onStatus: _handleStatus,
        onError: _handleError,
        debugLogging: kDebugMode,
      );
    } on PlatformException {
      _initialized = false;
    } on MissingPluginException {
      _initialized = false;
    }
    _initializationFailed = !_initialized;
    return _initialized;
  }

  @override
  Future<bool> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
    ValueChanged<bool>? onListeningChanged,
    VoidCallback? onError,
  }) async {
    _onListeningChanged = onListeningChanged;
    _onError = onError;
    if (!_initialized) {
      final ok = await initialize();
      if (!ok) return false;
    }

    try {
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
    } on ListenFailedException {
      return false;
    } on SpeechToTextNotInitializedException {
      return false;
    }
    if (_speech.isListening) {
      _notifyListeningChanged(true);
    }
    return true;
  }

  @override
  Future<void> stopListening() async {
    await _speech.stop();
    _notifyListeningChanged(false);
  }

  @override
  bool get isListening => _speech.isListening;

  void _handleStatus(String status) {
    debugPrint('[speech] status=$status');
    if (status == SpeechToText.listeningStatus) {
      _notifyListeningChanged(true);
      return;
    }
    if (status == SpeechToText.doneStatus ||
        status == SpeechToText.notListeningStatus) {
      _notifyListeningChanged(false);
    }
  }

  void _handleError(SpeechRecognitionError error) {
    debugPrint(
      '[speech] error=${error.errorMsg} permanent=${error.permanent}',
    );
    _onError?.call();
    _notifyListeningChanged(false);
  }

  void _notifyListeningChanged(bool listening) {
    _onListeningChanged?.call(listening);
  }

  void dispose() {
    _speech.stop();
    _speech.cancel();
  }
}
