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
    required this.selectedTag,
    required this.saveSourceText,
    required this.onTagChanged,
    required this.onQuickAddSubmit,
    required this.onVoiceInputTap,
    required this.onPhotoTap,
    required this.onGalleryTap,
  });

  final bool isDark;
  final TextEditingController controller;
  final CaptureQuickTag? selectedTag;
  final bool saveSourceText;
  final ValueChanged<CaptureQuickTag?> onTagChanged;
  final VoidCallback onQuickAddSubmit;
  final VoidCallback onVoiceInputTap;
  final VoidCallback onPhotoTap;
  final VoidCallback onGalleryTap;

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
          submitText: l10n.captureQuickAddSubmit,
          emptyMessage: l10n.captureEmptyQuickAdd,
          controller: controller,
          selectedTag: selectedTag,
          tagLabels: {
            CaptureQuickTag.exam: l10n.captureTagExam,
            CaptureQuickTag.assignment: l10n.captureTagAssignment,
            CaptureQuickTag.meeting: l10n.captureTagMeeting,
          },
          onTagChanged: onTagChanged,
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
