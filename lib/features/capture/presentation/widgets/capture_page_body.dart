import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_ai_badge.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_privacy_banner.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_square_option.dart';
import 'package:flutter/material.dart';

class CapturePageBody extends StatelessWidget {
  const CapturePageBody({
    super.key,
    required this.isDark,
    required this.controller,
    required this.saveSourceText,
    required this.quickAddSubmitText,
    required this.recognitionHint,
    required this.hasRecognizedDueAt,
    required this.onInputChanged,
    required this.onQuickAddSubmit,
    required this.onVoiceInputTap,
    required this.onPhotoTap,
    required this.onGalleryTap,
    this.inputFocusNode,
  });

  final bool isDark;
  final TextEditingController controller;
  final bool saveSourceText;
  final String quickAddSubmitText;
  final String recognitionHint;
  final bool hasRecognizedDueAt;
  final ValueChanged<String> onInputChanged;
  final VoidCallback onQuickAddSubmit;
  final VoidCallback onVoiceInputTap;
  final VoidCallback onPhotoTap;
  final VoidCallback onGalleryTap;
  final FocusNode? inputFocusNode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        const SizedBox(height: AppSpacing.md),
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
          onVoiceTap: onVoiceInputTap,
          onSubmit: onQuickAddSubmit,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        Row(
          children: [
            Expanded(
              child: CaptureSquareOption(
                icon: Icons.camera_alt_outlined,
                iconColor: colorScheme.error,
                bgColor: colorScheme.errorContainer,
                title: l10n.capturePhoto,
                onTap: onPhotoTap,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: CaptureSquareOption(
                icon: Icons.image_outlined,
                iconColor: colorScheme.primary,
                bgColor: colorScheme.primaryContainer,
                title: l10n.captureGallery,
                onTap: onGalleryTap,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        CapturePrivacyBanner(
          isDark: isDark,
          message: saveSourceText
              ? l10n.capturePrivacyNotice
              : l10n.captureSourceTextDisabled,
        ),
      ],
    );
  }
}
