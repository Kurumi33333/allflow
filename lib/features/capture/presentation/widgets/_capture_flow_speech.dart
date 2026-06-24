part of 'capture_flow.dart';

// ignore_for_file: invalid_use_of_protected_member
extension _CaptureFlowSpeechMethods on _CaptureFlowState {
  CaptureSpeechService get _speech => widget.speech ?? SpeechService.instance;

  Future<void> _stopListening() {
    final existing = _stopListeningFuture;
    if (existing != null) return existing;
    final future = _speech.stopListening();
    _stopListeningFuture = future.whenComplete(() {
      _setVoiceState(_CaptureVoiceState.idle);
      if (identical(_stopListeningFuture, future)) {
        _stopListeningFuture = null;
      }
    });
    return _stopListeningFuture!;
  }

  Future<void> _startVoiceCapture() async {
    if (!widget.isActive) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;
    if (_speechAvailable == false) return;
    if (_isStartingVoiceCapture) return;
    final service = _speech;
    if (service.isListening) return;
    _isStartingVoiceCapture = true;
    _setVoiceState(_CaptureVoiceState.starting);
    try {
      _acceptSpeechResults = false;
      final ok =
          _speechAvailable == true ? true : await _initializeSpeech(service);
      if (!mounted || _isDisposing) return;
      if (!ok) {
        _setVoiceState(_CaptureVoiceState.idle);
        setState(() => _speechAvailable = false);
        showAppFeedbackSnackBar(context, context.l10n.captureVoiceInitFailed);
        return;
      }
      if (_speechAvailable != true) {
        setState(() => _speechAvailable = true);
      }
      _acceptSpeechResults = true;
      final started = await _startSpeechListening(service);
      if (!mounted || _isDisposing) return;
      if (!started) {
        _acceptSpeechResults = false;
        _setVoiceState(_CaptureVoiceState.idle);
        setState(() => _speechAvailable = false);
        showAppFeedbackSnackBar(context, context.l10n.captureVoiceInitFailed);
        return;
      }
      if (_voiceState == _CaptureVoiceState.starting) {
        _setVoiceState(_CaptureVoiceState.listening);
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

  Future<void> _precheckSpeechAvailability() async {
    if (!mounted || _isDisposing || !widget.isActive) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;
    final ok = await _initializeSpeech(_speech);
    if (!mounted || _isDisposing || !widget.isActive) return;
    setState(() => _speechAvailable = ok);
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
          if (!mounted || _isDisposing) return;
          final stoppedUnexpectedly = !listening &&
              _acceptSpeechResults &&
              _voiceState != _CaptureVoiceState.idle;
          if (stoppedUnexpectedly) {
            _acceptSpeechResults = false;
            showAppFeedbackSnackBar(
              context,
              context.l10n.captureVoiceRecognitionFailed,
            );
          }
          _setVoiceState(listening
              ? _CaptureVoiceState.listening
              : _CaptureVoiceState.idle);
        },
        onError: () {
          if (!mounted || _isDisposing) return;
          _acceptSpeechResults = false;
          _setVoiceState(_CaptureVoiceState.idle);
          showAppFeedbackSnackBar(
            context,
            context.l10n.captureVoiceRecognitionFailed,
          );
        },
      );
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  void _handleSpeechText(String text, {required bool finalResult}) {
    if (!mounted || _isDisposing || !widget.isActive || !_acceptSpeechResults) {
      return;
    }
    final trimmed = _boundedCaptureInput(text, notify: finalResult);
    if (trimmed.isEmpty) return;
    _quickAddController.text = trimmed;
    _quickAddController.selection =
        TextSelection.collapsed(offset: trimmed.length);
    _refreshSmartDecision();
    if (!finalResult) return;
    _acceptSpeechResults = false;
    unawaited(_stopListening());
  }
}
