part of 'capture_flow.dart';

/// Image capture and OCR methods for [_CaptureFlowState].
extension _CaptureFlowImageMethods on _CaptureFlowState {
  Future<void> _captureImageFromCamera() async {
    if (!widget.imagePicker.supportsCamera()) {
      showAppFeedbackSnackBar(context, context.l10n.captureCameraUnsupported);
      return;
    }
    await _captureImage(widget.imagePicker.pickFromCamera);
  }

  Future<void> _captureImageFromGallery() async {
    if (!widget.imagePicker.supportsGallery()) {
      showAppFeedbackSnackBar(context, context.l10n.captureGalleryUnsupported);
      return;
    }
    await _captureImage(widget.imagePicker.pickFromGallery);
  }

  Future<void> _captureImage(Future<String?> Function() pickImage) async {
    if (!widget.isActive) return;
    if (ref.read(captureDraftsProvider).isProcessing) return;
    _acceptSpeechResults = false;
    await _stopListening();
    if (!mounted || _isDisposing) return;

    String? imagePath;
    try {
      imagePath = await pickImage();
    } on MissingPluginException {
      if (mounted && !_isDisposing) {
        showAppFeedbackSnackBar(
            context, context.l10n.captureImagePluginMissing);
      }
      _refocusAfterImagePicker();
      return;
    } catch (_) {
      if (mounted && !_isDisposing) {
        showAppFeedbackSnackBar(context, context.l10n.captureImagePickFailed);
      }
      _refocusAfterImagePicker();
      return;
    }
    if (imagePath == null || imagePath.trim().isEmpty) {
      _refocusAfterImagePicker();
      return;
    }
    final selectedImagePath = imagePath.trim();
    if (!mounted || _isDisposing) return;

    final notifier = ref.read(captureDraftsProvider.notifier);
    notifier.setProcessing(true);
    String recognizedText;
    try {
      final cacheRepository = OcrTextCacheRepository(
        ref.read(appDatabaseProvider),
      );
      String? imageHash;
      try {
        final imageFile = File(selectedImagePath);
        if (!imageFile.existsSync()) {
          recognizedText = await widget.imageRecognitionService
              .recognizeText(selectedImagePath);
        } else {
          imageHash = OcrTextCacheRepository.cacheKey(
            await imageFile.readAsBytes(),
          );
          final cached = await cacheRepository.get(imageHash);
          if (cached != null) {
            recognizedText = cached.recognizedText;
          } else {
            recognizedText = await widget.imageRecognitionService
                .recognizeText(selectedImagePath);
            await cacheRepository.put(
              imageHash: imageHash,
              recognizedText: recognizedText,
            );
          }
        }
      } catch (_) {
        recognizedText = await widget.imageRecognitionService
            .recognizeText(selectedImagePath);
      }
    } catch (_) {
      if (mounted && !_isDisposing) {
        showAppFeedbackSnackBar(context, context.l10n.captureOcrFailed);
      }
      _refocusAfterImagePicker();
      return;
    } finally {
      final current = ref.read(captureDraftsProvider).isProcessing;
      if (current) {
        notifier.setProcessing(false);
      }
    }
    if (!mounted || _isDisposing) return;
    if (recognizedText.trim().isEmpty) {
      showAppFeedbackSnackBar(context, context.l10n.captureOcrEmpty);
      _refocusAfterImagePicker();
      return;
    }

    final resolvedText = _boundedCaptureInput(recognizedText);
    final submitter = widget.recognizedImageTextSubmitter;
    if (submitter != null) {
      await submitter(resolvedText);
      _refocusAfterImagePicker();
      return;
    }
    await _submitSmartCreate(resolvedText, source: CaptureInputSource.typed);
  }
}
