part of 'capture_flow.dart';

extension _CaptureFlowSpeechMethods on _CaptureFlowState {
  void _prewarmSpeech() => _voiceController.prewarm();

  void _handleSpeechError(String errorMessage) {
    if (!mounted || _isDisposing) return;
    final noSpeechError = errorMessage == 'error_speech_timeout' ||
        errorMessage == 'error_no_match';
    showAppFeedbackSnackBar(
      context,
      noSpeechError
          ? context.l10n.captureVoiceNoSpeech
          : errorMessage == 'initialization_failed'
              ? context.l10n.captureVoiceInitFailed
              : context.l10n.captureVoiceRecognitionFailed,
    );
  }

  bool _handleSpeechText(String text, {required bool finalResult}) {
    if (!mounted || _isDisposing || !widget.isActive) return false;
    final trimmed = _boundedCaptureInput(text, notify: finalResult);
    if (trimmed.isEmpty) return false;
    _quickAddController.text = trimmed;
    _quickAddController.selection =
        TextSelection.collapsed(offset: trimmed.length);
    _refreshSmartDecision();
    return true;
  }
}
