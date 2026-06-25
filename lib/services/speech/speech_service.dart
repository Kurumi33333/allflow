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
    ValueChanged<String>? onError,
  });

  Future<void> stopListening();

  Future<void> cancelListening();

  bool get isListening;
}

class SpeechService implements CaptureSpeechService {
  SpeechService._();
  static final SpeechService instance = SpeechService._();

  SpeechToText _speech = SpeechToText();
  bool _initialized = false;
  bool _needsReset = false;
  ValueChanged<bool>? _onListeningChanged;
  ValueChanged<String>? _onError;

  @override
  Future<bool> initialize() async {
    if (_initialized) {
      try {
        if (await _speech.hasPermission) return true;
      } on PlatformException {
        _initialized = false;
      } on MissingPluginException {
        _initialized = false;
      }
      _needsReset = true;
    }
    if (_needsReset) {
      _speech = SpeechToText();
      _needsReset = false;
    }
    try {
      _initialized = await _speech.initialize(
        onStatus: _handleStatus,
        onError: _handleError,
        debugLogging: kDebugMode,
        options: [SpeechToText.androidNoBluetooth],
      );
    } on PlatformException {
      _initialized = false;
    } on MissingPluginException {
      _initialized = false;
    }
    _needsReset = !_initialized;
    return _initialized;
  }

  @override
  Future<bool> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
    ValueChanged<bool>? onListeningChanged,
    ValueChanged<String>? onError,
  }) async {
    _onListeningChanged = onListeningChanged;
    _onError = onError;
    if (!_initialized) {
      final ok = await initialize();
      if (!ok) return false;
    }

    try {
      if (!await _speech.hasPermission) {
        _initialized = false;
        _needsReset = true;
        return false;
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
    } on ListenFailedException {
      return false;
    } on SpeechToTextNotInitializedException {
      return false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
    if (_speech.isListening) {
      _notifyListeningChanged(true);
    }
    return true;
  }

  @override
  Future<void> stopListening() async {
    try {
      debugPrint('[speech] stop');
      await _speech.stop();
    } on PlatformException {
      _initialized = false;
      _needsReset = true;
    } on MissingPluginException {
      _initialized = false;
      _needsReset = true;
    } finally {
      _notifyListeningChanged(false);
    }
  }

  @override
  Future<void> cancelListening() async {
    try {
      debugPrint('[speech] cancel');
      await _speech.cancel();
    } on PlatformException {
      _initialized = false;
      _needsReset = true;
    } on MissingPluginException {
      _initialized = false;
      _needsReset = true;
    } finally {
      _notifyListeningChanged(false);
    }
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
    if (error.errorMsg == 'error_permission' ||
        error.errorMsg == 'error_client') {
      _initialized = false;
      _needsReset = true;
    }
    _onError?.call(error.errorMsg);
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
