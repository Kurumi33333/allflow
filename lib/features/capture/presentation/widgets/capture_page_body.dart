import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/capture/presentation/services/capture_speech_controller.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_ai_badge.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:flutter/material.dart';

class CapturePageBody extends StatelessWidget {
  const CapturePageBody({
    super.key,
    required this.isDark,
    required this.controller,
    required this.quickAddSubmitText,
    required this.recognitionHint,
    required this.hasRecognizedDueAt,
    this.recognizedDueAtLabel,
    this.onRecognizedDueAtTap,
    this.voiceState = CaptureVoiceState.idle,
    required this.onInputChanged,
    required this.onQuickAddSubmit,
    required this.onVoiceInputTap,
    required this.onPhotoTap,
    required this.onGalleryTap,
    this.voiceEnabled = true,
    this.voiceUnavailableMessage,
    this.inputFocusNode,
  });

  final bool isDark;
  final TextEditingController controller;
  final String quickAddSubmitText;
  final String recognitionHint;
  final bool hasRecognizedDueAt;
  final String? recognizedDueAtLabel;
  final VoidCallback? onRecognizedDueAtTap;
  final CaptureVoiceState voiceState;
  final ValueChanged<String> onInputChanged;
  final VoidCallback onQuickAddSubmit;
  final VoidCallback onVoiceInputTap;
  final VoidCallback onPhotoTap;
  final VoidCallback onGalleryTap;
  final bool voiceEnabled;
  final String? voiceUnavailableMessage;
  final FocusNode? inputFocusNode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    const topSpacerFlex = 1;
    final bottomSpacerFlex = keyboardVisible ? 4 : 1;

    return Padding(
      padding: EdgeInsets.only(
          bottom: keyboardVisible ? AppSpacing.md : AppSpacing.none),
      child: Column(
        children: [
          Spacer(flex: topSpacerFlex),
          CaptureAiBadge(isDark: isDark),
          const SizedBox(height: AppSpacing.sectionGap),
          CaptureQuickAddSection(
            isDark: isDark,
            hintText: l10n.captureQuickAddHint,
            submitText: quickAddSubmitText,
            emptyMessage: l10n.captureEmptyQuickAdd,
            controller: controller,
            focusNode: inputFocusNode,
            onInputChanged: onInputChanged,
            recognitionHint: recognitionHint,
            hasRecognizedDueAt: hasRecognizedDueAt,
            recognizedDueAtLabel: recognizedDueAtLabel,
            onRecognizedDueAtTap: onRecognizedDueAtTap,
            voiceState: voiceState,
            voiceEnabled: voiceEnabled,
            voiceUnavailableMessage:
                voiceUnavailableMessage ?? l10n.captureVoiceInitFailed,
            onVoiceTap: onVoiceInputTap,
            onSubmit: onQuickAddSubmit,
            photoText: l10n.capturePhoto,
            galleryText: l10n.captureGallery,
            onPhotoTap: onPhotoTap,
            onGalleryTap: onGalleryTap,
          ),
          Spacer(flex: bottomSpacerFlex),
        ],
      ),
    );
  }
}
