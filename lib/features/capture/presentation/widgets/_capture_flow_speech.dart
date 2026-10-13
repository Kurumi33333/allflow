part of 'capture_flow.dart';

// ignore_for_file: invalid_use_of_protected_member
extension _CaptureFlowSpeechMethods on _CaptureFlowState {
  CaptureSpeechService get _speech => widget.speech ?? SpeechService.instance;

  void _prewarmSpeech() {
    if (!mounted || _isDisposing || !widget.isActive) return;
    if (_speechWarmUpFuture != null) return;
    late final Future<bool> warmUp;
    warmUp = _initializeSpeech(_speech).then((ok) {
      if (!ok) {
        if (identical(_speechWarmUpFuture, warmUp)) {
          _speechWarmUpFuture = null;
        }
        return false;
      }
      return true;
    });
    _speechWarmUpFuture = warmUp;
  }

  Future<void> _stopListening({bool cancelAfterStop = false}) {
    final existing = _stopListeningFuture;
    if (existing != null) return existing;
    final operation = () async {
      await _speech.stopListening();
      if (cancelAfterStop) {
        await _speech.cancelListening();
      }
    }();
    late final Future<void> trackedFuture;
    trackedFuture = operation.whenComplete(() {
      _voiceSessionActive = false;
      if (!_isStartingVoiceCapture) {
        _voiceStopRequested = false;
      }
      _setVoiceState(CaptureVoiceState.idle);
      if (identical(_stopListeningFuture, trackedFuture)) {
        _stopListeningFuture = null;
      }
    });
    _stopListeningFuture = trackedFuture;
    return trackedFuture;
  }

  Future<void> _cancelLateVoiceStart() async {
    final pendingStop = _stopListeningFuture;
    if (pendingStop != null) await pendingStop;
    await _speech.stopListening();
    await _speech.cancelListening();
    _acceptSpeechResults = false;
    _voiceSessionActive = false;
    _setVoiceState(CaptureVoiceState.idle);
  }

  Future<void> _toggleVoiceCapture() async {
    if (_stopListeningFuture != null) {
      _voiceStopRequested = true;
      _voiceSessionActive = false;
      _acceptSpeechResults = false;
      await _stopListeningFuture;
      if (!_isStartingVoiceCapture) {
        _voiceStopRequested = false;
      }
      return;
    }
    final isActiveListening = _voiceSessionActive ||
        _isStartingVoiceCapture ||
        _voiceState != CaptureVoiceState.idle ||
        _speech.isListening;
    if (isActiveListening) {
      _voiceStopRequested = true;
      _voiceSessionActive = false;
      _acceptSpeechResults = false;
      await _stopListening(cancelAfterStop: true);
      return;
    }
    await _startVoiceCapture();
  }

  Future<void> _startVoiceCapture() async {
    if (!widget.isActive) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;
    if (_isStartingVoiceCapture) return;
    _isStartingVoiceCapture = true;
    _voiceStopRequested = false;
    try {
      final pendingStop = _stopListeningFuture;
      if (pendingStop != null) {
        await pendingStop;
        if (!mounted || _isDisposing || !widget.isActive) return;
      }
      final service = _speech;
      if (service.isListening) {
        await _stopListening(cancelAfterStop: true);
        if (!mounted || _isDisposing || !widget.isActive) return;
      }
      if (_voiceStopRequested) return;
      _setVoiceState(CaptureVoiceState.starting);
      _acceptSpeechResults = false;
      _speechHadResult = false;
      final ok = await _ensureSpeechReady(service);
      if (!mounted || _isDisposing) return;
      if (_voiceStopRequested) {
        await _stopListening(cancelAfterStop: true);
        return;
      }
      if (!ok) {
        _voiceSessionActive = false;
        _setVoiceState(CaptureVoiceState.idle);
        showAppFeedbackSnackBar(context, context.l10n.captureVoiceInitFailed);
        return;
      }
      _acceptSpeechResults = true;
      _voiceSessionActive = true;
      final started = await _startSpeechListening(service);
      if (_voiceStopRequested || _isDisposing || !mounted || !widget.isActive) {
        await _cancelLateVoiceStart();
        return;
      }
      if (!started) {
        _acceptSpeechResults = false;
        _voiceSessionActive = false;
        _setVoiceState(CaptureVoiceState.idle);
        showAppFeedbackSnackBar(context, context.l10n.captureVoiceInitFailed);
        return;
      }
      if (_voiceState == CaptureVoiceState.starting) {
        _setVoiceState(CaptureVoiceState.listening);
      }
    } finally {
      _isStartingVoiceCapture = false;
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

  Future<bool> _ensureSpeechReady(CaptureSpeechService service) async {
    final warmUp = _speechWarmUpFuture;
    if (warmUp != null) {
      final ok = await warmUp;
      if (!ok) {
        _speechWarmUpFuture = null;
        return _initializeSpeech(service);
      }
      return true;
    }
    return _initializeSpeech(service);
  }

  Future<bool> _startSpeechListening(CaptureSpeechService service) async {
    try {
      return await service.startListening(
        onPartial: (text) {
          _handleSpeechText(text, finalResult: false);
        },
        onResult: (text) {
          _handleSpeechText(text, finalResult: true);
        },
        onListeningChanged: (listening) {
          if (!mounted ||
              _isDisposing ||
              _voiceStopRequested ||
              !widget.isActive) {
            return;
          }
          final stoppedUnexpectedly = !listening &&
              _acceptSpeechResults &&
              _voiceState != CaptureVoiceState.idle;
          if (stoppedUnexpectedly) {
            _voiceSessionActive = false;
            _setVoiceState(CaptureVoiceState.idle);
          }
          _voiceSessionActive = listening;
          _setVoiceState(
              listening ? CaptureVoiceState.listening : CaptureVoiceState.idle);
        },
        onError: (errorMsg) {
          if (!mounted || _isDisposing) return;
          _handleSpeechError(errorMsg);
        },
      );
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  void _handleSpeechError(String errorMsg) {
    if (!_acceptSpeechResults) return;
    _acceptSpeechResults = false;
    _voiceSessionActive = false;
    _setVoiceState(CaptureVoiceState.idle);
    final noSpeechError =
        errorMsg == 'error_speech_timeout' || errorMsg == 'error_no_match';
    if (noSpeechError && _speechHadResult) return;
    final message = noSpeechError
        ? context.l10n.captureVoiceNoSpeech
        : context.l10n.captureVoiceRecognitionFailed;
    showAppFeedbackSnackBar(context, message);
  }

  void _handleSpeechText(String text, {required bool finalResult}) {
    if (!mounted || _isDisposing || !widget.isActive || !_acceptSpeechResults) {
      return;
    }
    final trimmed = _boundedCaptureInput(text, notify: finalResult);
    if (trimmed.isEmpty) return;
    _speechHadResult = true;
    _quickAddController.text = trimmed;
    _quickAddController.selection =
        TextSelection.collapsed(offset: trimmed.length);
    _refreshSmartDecision();
    if (!finalResult) return;
    _acceptSpeechResults = false;
    _voiceStopRequested = true;
    _fireAndReport(
        _stopListening(), 'stop listening after final speech failed');
  }
}
