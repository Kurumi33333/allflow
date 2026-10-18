import 'package:allflow/features/capture/presentation/services/capture_image_recognition_service.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_flow.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel_action.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/services/speech/speech_service.dart' if (dart.library.js_interop) 'package:allflow/services/speech/speech_service_web.dart';
import 'package:flutter/material.dart';

class CapturePage extends StatelessWidget {
  const CapturePage({
    super.key,
    this.onBackToHome,
    this.isActive = true,
    this.imagePicker,
    this.imageRecognitionService,
    this.recognizedImageTextSubmitter,
    this.targetSpace,
    this.speech,
    this.initialDueAt,
    this.initialText,
    this.initialAction,
  });

  final VoidCallback? onBackToHome;
  final bool isActive;
  final CaptureImagePicker? imagePicker;
  final CaptureImageRecognitionService? imageRecognitionService;
  final Future<void> Function(String text)? recognizedImageTextSubmitter;
  final Space? targetSpace;
  final CaptureSpeechService? speech;
  final DateTime? initialDueAt;
  final String? initialText;
  final CapturePanelAction? initialAction;

  @override
  Widget build(BuildContext context) {
    return CaptureFlow(
      onBackToHome: onBackToHome,
      isActive: isActive,
      imagePicker: imagePicker,
      imageRecognitionService: imageRecognitionService,
      recognizedImageTextSubmitter: recognizedImageTextSubmitter,
      targetSpace: targetSpace,
      speech: speech,
      initialDueAt: initialDueAt,
      initialText: initialText,
      initialAction: initialAction,
    );
  }
}
