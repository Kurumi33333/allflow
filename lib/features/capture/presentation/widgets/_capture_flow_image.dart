part of 'capture_flow.dart';

/// Image capture and OCR methods for [_CaptureFlowState].
extension _CaptureFlowImageMethods on _CaptureFlowState {
  void _scheduleSharedImages() {
    final shareId = widget.initialShareId;
    final imagePaths = widget.initialImagePaths;
    if (shareId == null ||
        imagePaths.isEmpty ||
        shareId == _processedSharedImageShareId) {
      return;
    }
    _processedSharedImageShareId = shareId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isDisposing || !widget.isActive) return;
      _fireAndReport(
        _recognizeSharedImages(imagePaths),
        'recognize shared images failed',
      );
    });
  }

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
    await _voiceController.stopListening();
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
      recognizedText = await _recognizeImagePath(selectedImagePath);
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

  Future<void> _recognizeSharedImages(List<String> imagePaths) async {
    if (!widget.isActive || ref.read(captureDraftsProvider).isProcessing) {
      return;
    }
    await _voiceController.stopListening();
    if (!mounted || _isDisposing || !widget.isActive) return;

    final notifier = ref.read(captureDraftsProvider.notifier);
    notifier.setProcessing(true);
    final recognizedTexts = <String>[];
    try {
      for (final path in imagePaths) {
        try {
          final text = await _recognizeImagePath(path);
          if (text.trim().isNotEmpty) recognizedTexts.add(text.trim());
        } catch (_) {
          // Continue so one unreadable image does not discard the others.
        }
      }

      if (recognizedTexts.isEmpty) {
        if (mounted && _quickAddController.text.trim().isEmpty) {
          showAppFeedbackSnackBar(context, context.l10n.captureOcrFailed);
        }
        return;
      }

      final existingText = _quickAddController.text.trim();
      final mergedText = [
        if (existingText.isNotEmpty) existingText,
        ...recognizedTexts,
      ].join('\n\n');
      final boundedText = _boundedCaptureInput(mergedText);
      _quickAddController.text = boundedText;
      _quickAddController.selection =
          TextSelection.collapsed(offset: boundedText.length);
      _manualDueAtOverride = null;
      _manualDueAtSourceText = null;
      _refreshSmartDecision();
    } finally {
      if (ref.read(captureDraftsProvider).isProcessing) {
        notifier.setProcessing(false);
      }
      await _removeSharedImageCopies(imagePaths);
    }
  }

  Future<String> _recognizeImagePath(String imagePath) async {
    final cacheRepository = OcrTextCacheRepository(
      ref.read(appDatabaseProvider),
    );
    try {
      final imageFile = File(imagePath);
      if (!imageFile.existsSync()) {
        return await widget.imageRecognitionService.recognizeText(imagePath);
      }
      final imageHash = OcrTextCacheRepository.cacheKey(
        await imageFile.readAsBytes(),
      );
      final cached = await cacheRepository.get(imageHash);
      if (cached != null) return cached.recognizedText;

      final recognizedText =
          await widget.imageRecognitionService.recognizeText(imagePath);
      await cacheRepository.put(
        imageHash: imageHash,
        recognizedText: recognizedText,
      );
      return recognizedText;
    } catch (_) {
      return widget.imageRecognitionService.recognizeText(imagePath);
    }
  }

  Future<void> _removeSharedImageCopies(List<String> imagePaths) async {
    for (final path in imagePaths) {
      try {
        final file = File(path);
        if (await file.exists()) await file.delete();
      } catch (_) {
        // Temporary share copies may already have been removed by the OS.
      }
    }
  }
}
