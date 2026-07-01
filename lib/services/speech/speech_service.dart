import 'package:allflow/core/logging/app_log.dart';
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
    _log(
      'initialize requested platform=${_platformLabel()} '
      'initialized=$_initialized needsReset=$_needsReset',
    );
    if (_initialized) {
      try {
        final hasPermission = await _speech.hasPermission;
        _log('cached permission=$hasPermission');
        if (hasPermission) return true;
      } on PlatformException catch (error) {
        _log('cached permission platform error ${_platformError(error)}');
        _initialized = false;
      } on MissingPluginException catch (error) {
        _log('cached permission missing plugin $error');
        _initialized = false;
      }
      _needsReset = true;
    }
    if (_needsReset) {
      _log('reset recognizer instance');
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
      _log('initialize result=$_initialized');
    } on PlatformException catch (error) {
      _log('initialize platform error ${_platformError(error)}');
      _initialized = false;
    } on MissingPluginException catch (error) {
      _log('initialize missing plugin $error');
      _initialized = false;
    }
    _needsReset = !_initialized;
    _log('initialize done initialized=$_initialized needsReset=$_needsReset');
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
    _log(
      'start requested initialized=$_initialized '
      'isListening=${_speech.isListening}',
    );
    if (!_initialized) {
      final ok = await initialize();
      if (!ok) {
        _log('start blocked initialize=false');
        return false;
      }
    }

    try {
      final hasPermission = await _speech.hasPermission;
      _log('start permission=$hasPermission');
      if (!hasPermission) {
        _initialized = false;
        _needsReset = true;
        _log('start blocked permission=false');
        return false;
      }
      _log('listen invoke locale=zh_CN mode=dictation cancelOnError=true');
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
      _log('listen returned isListening=${_speech.isListening}');
    } on ListenFailedException catch (error) {
      _log('listen failed $error');
      return false;
    } on SpeechToTextNotInitializedException catch (error) {
      _log('listen not initialized $error');
      return false;
    } on PlatformException catch (error) {
      _log('listen platform error ${_platformError(error)}');
      return false;
    } on MissingPluginException catch (error) {
      _log('listen missing plugin $error');
      return false;
    }
    if (_speech.isListening) {
      _notifyListeningChanged(true);
    }
    _log('start result=true isListening=${_speech.isListening}');
    return true;
  }

  @override
  Future<void> stopListening() async {
    try {
      _log('stop');
      await _speech.stop();
    } on PlatformException catch (error) {
      _log('stop platform error ${_platformError(error)}');
      _initialized = false;
      _needsReset = true;
    } on MissingPluginException catch (error) {
      _log('stop missing plugin $error');
      _initialized = false;
      _needsReset = true;
    } finally {
      _notifyListeningChanged(false);
    }
  }

  @override
  Future<void> cancelListening() async {
    try {
      _log('cancel');
      await _speech.cancel();
    } on PlatformException catch (error) {
      _log('cancel platform error ${_platformError(error)}');
      _initialized = false;
      _needsReset = true;
    } on MissingPluginException catch (error) {
      _log('cancel missing plugin $error');
      _initialized = false;
      _needsReset = true;
    } finally {
      _notifyListeningChanged(false);
    }
  }

  @override
  bool get isListening => _speech.isListening;

  void _handleStatus(String status) {
    _log('status=$status');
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
    _log('error=${error.errorMsg} permanent=${error.permanent}');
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
    _log('dispose');
    _speech.stop();
    _speech.cancel();
  }

  String _platformLabel() => kIsWeb ? 'web' : defaultTargetPlatform.name;

  String _platformError(PlatformException error) {
    return 'code=${error.code} message=${error.message} details=${error.details}';
  }

  void _log(String message) {
    AppLog.info('speech', message);
  }
}
