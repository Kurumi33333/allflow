import 'dart:async';

import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/services/speech/speech_service.dart' if (dart.library.js_interop) 'package:allflow/services/speech/speech_service_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum CaptureVoiceState { idle, starting, listening }

typedef CaptureSpeechTextHandler = bool Function(
  String text, {
  required bool finalResult,
});

class CaptureSpeechController {
  CaptureSpeechController({
    CaptureSpeechService? speech,
    required bool Function() isActive,
    required bool Function() isDisposing,
    required bool Function() isProcessing,
    required ValueChanged<CaptureVoiceState> onStateChanged,
    required CaptureSpeechTextHandler onText,
    required ValueChanged<String> onError,
  })  : _speech = speech ?? SpeechService.instance,
        _isActive = isActive,
        _isDisposing = isDisposing,
        _isProcessing = isProcessing,
        _onStateChanged = onStateChanged,
        _onText = onText,
        _onError = onError;

  final CaptureSpeechService _speech;
  final bool Function() _isActive;
  final bool Function() _isDisposing;
  final bool Function() _isProcessing;
  final ValueChanged<CaptureVoiceState> _onStateChanged;
  final CaptureSpeechTextHandler _onText;
  final ValueChanged<String> _onError;

  CaptureVoiceState _state = CaptureVoiceState.idle;
  bool _isDisposed = false;
  bool _isStarting = false;
  bool _sessionActive = false;
  bool _stopRequested = false;
  bool _acceptResults = true;
  bool _hadResult = false;
  Future<bool>? _warmUpFuture;
  Future<void>? _stopFuture;

  CaptureVoiceState get state => _state;

  bool get isActive =>
      _sessionActive ||
      _isStarting ||
      _state != CaptureVoiceState.idle ||
      _speech.isListening;

  void prewarm() {
    if (!_canRun || _warmUpFuture != null) return;
    late final Future<bool> warmUp;
    warmUp = _initializeSpeech(_speech).then((ok) {
      if (!ok && identical(_warmUpFuture, warmUp)) {
        _warmUpFuture = null;
      }
      return ok;
    });
    _warmUpFuture = warmUp;
  }

  Future<void> toggle() async {
    if (_stopFuture != null) {
      _stopRequested = true;
      _sessionActive = false;
      _acceptResults = false;
      await _stopFuture;
      if (!_isStarting) _stopRequested = false;
      return;
    }

    if (isActive) {
      _stopRequested = true;
      _sessionActive = false;
      _acceptResults = false;
      await _stopListening(cancelAfterStop: true);
      return;
    }

    await _startListening();
  }

  Future<void> stopListening({bool cancelAfterStop = false}) {
    _stopRequested = true;
    _sessionActive = false;
    _acceptResults = false;
    return _stopListening(cancelAfterStop: cancelAfterStop);
  }

  void requestStop(String operation) {
    _stopRequested = true;
    _sessionActive = false;
    _acceptResults = false;
    _report(_stopListening(cancelAfterStop: true), operation);
  }

  void handleAppLifecycleState(AppLifecycleState state) {
    if (!_canRun || _stopRequested) return;
    final isTemporarilyInactive = state == AppLifecycleState.inactive;
    final isBackgrounded = state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached;
    if (!isTemporarilyInactive && !isBackgrounded) return;

    if (isTemporarilyInactive && !_sessionActive && !_speech.isListening) {
      return;
    }
    if (!isActive) return;
    requestStop('stop listening when app is backgrounded failed');
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _stopRequested = true;
    _sessionActive = false;
    _acceptResults = false;
    _report(
      _stopListening(cancelAfterStop: true),
      'stop listening on dispose failed',
    );
  }

  bool get _canRun => !_isDisposed && !_isDisposing() && _isActive();

  Future<void> _startListening() async {
    if (!_canRun || _isProcessing() || _isStarting) return;
    _isStarting = true;
    _stopRequested = false;
    try {
      final pendingStop = _stopFuture;
      if (pendingStop != null) {
        await pendingStop;
        if (!_canRun) return;
      }

      if (_speech.isListening) {
        await _stopListening(cancelAfterStop: true);
        if (!_canRun) return;
      }
      if (_stopRequested) return;

      _setState(CaptureVoiceState.starting);
      _acceptResults = false;
      _hadResult = false;
      final ready = await _ensureSpeechReady();
      if (!_canRun) return;
      if (_stopRequested) {
        await _stopListening(cancelAfterStop: true);
        return;
      }
      if (!ready) {
        _sessionActive = false;
        _setState(CaptureVoiceState.idle);
        _onError('initialization_failed');
        return;
      }

      _acceptResults = true;
      _sessionActive = true;
      final started = await _startSpeechListening();
      if (_stopRequested || !_canRun) {
        await _cancelLateStart();
        return;
      }
      if (!started) {
        _acceptResults = false;
        _sessionActive = false;
        _setState(CaptureVoiceState.idle);
        _onError('initialization_failed');
        return;
      }
      if (_state == CaptureVoiceState.starting) {
        _setState(CaptureVoiceState.listening);
      }
    } finally {
      _isStarting = false;
    }
  }

  Future<bool> _initializeSpeech(CaptureSpeechService service) async {
    try {
      return await service.initialize();
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> _ensureSpeechReady() async {
    final warmUp = _warmUpFuture;
    if (warmUp == null) return _initializeSpeech(_speech);
    final ok = await warmUp;
    if (!ok) {
      _warmUpFuture = null;
      return _initializeSpeech(_speech);
    }
    return true;
  }

  Future<bool> _startSpeechListening() async {
    try {
      return await _speech.startListening(
        onPartial: (text) => _handleSpeechText(text, finalResult: false),
        onResult: (text) => _handleSpeechText(text, finalResult: true),
        onListeningChanged: (listening) {
          if (!_canRun || _stopRequested) return;
          final stoppedUnexpectedly =
              !listening && _acceptResults && _state != CaptureVoiceState.idle;
          if (stoppedUnexpectedly) {
            _sessionActive = false;
            _setState(CaptureVoiceState.idle);
          }
          _sessionActive = listening;
          _setState(
              listening ? CaptureVoiceState.listening : CaptureVoiceState.idle);
        },
        onError: _handleSpeechError,
      );
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  void _handleSpeechText(String text, {required bool finalResult}) {
    if (!_canRun || !_acceptResults) return;
    if (_onText(text, finalResult: finalResult)) _hadResult = true;
    if (!finalResult) return;
    _acceptResults = false;
    _stopRequested = true;
    _report(
      _stopListening(),
      'stop listening after final speech failed',
    );
  }

  void _handleSpeechError(String errorMessage) {
    if (!_canRun || !_acceptResults) return;
    _acceptResults = false;
    _sessionActive = false;
    _setState(CaptureVoiceState.idle);
    final noSpeechError = errorMessage == 'error_speech_timeout' ||
        errorMessage == 'error_no_match';
    if (noSpeechError && _hadResult) return;
    _onError(errorMessage);
  }

  Future<void> _stopListening({bool cancelAfterStop = false}) {
    final existing = _stopFuture;
    if (existing != null) return existing;
    final operation = () async {
      await _speech.stopListening();
      if (cancelAfterStop) await _speech.cancelListening();
    }();
    late final Future<void> trackedFuture;
    trackedFuture = operation.whenComplete(() {
      _sessionActive = false;
      if (!_isStarting) _stopRequested = false;
      _setState(CaptureVoiceState.idle);
      if (identical(_stopFuture, trackedFuture)) _stopFuture = null;
    });
    _stopFuture = trackedFuture;
    return trackedFuture;
  }

  Future<void> _cancelLateStart() async {
    final pendingStop = _stopFuture;
    if (pendingStop != null) await pendingStop;
    await _speech.stopListening();
    await _speech.cancelListening();
    _acceptResults = false;
    _sessionActive = false;
    _setState(CaptureVoiceState.idle);
  }

  void _setState(CaptureVoiceState state) {
    if (_state == state) return;
    _state = state;
    if (!_isDisposed && !_isDisposing()) _onStateChanged(state);
  }

  void _report(Future<void> future, String operation) {
    AppLog.fireAndReport(
      future,
      module: 'capture',
      operation: operation,
    );
  }
}
