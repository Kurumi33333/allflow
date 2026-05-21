import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_ai_badge.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_full_width_option.dart';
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
    required this.options,
    required this.onTagChanged,
    required this.onQuickAddSubmit,
    required this.onPhotoTap,
    required this.onGalleryTap,
    required this.onOptionTap,
  });

  final bool isDark;
  final TextEditingController controller;
  final CaptureQuickTag? selectedTag;
  final bool saveSourceText;
  final List<CapturePageOptionData> options;
  final ValueChanged<CaptureQuickTag?> onTagChanged;
  final VoidCallback onQuickAddSubmit;
  final VoidCallback onPhotoTap;
  final VoidCallback onGalleryTap;
  final ValueChanged<CapturePageOptionType> onOptionTap;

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
        const SizedBox(height: AppSpacing.md),
        ...options.map(
          (opt) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: CaptureFullWidthOption(
              icon: opt.icon,
              iconColor: opt.iconColor,
              bgColor: opt.bgColor,
              title: opt.title,
              subtitle: opt.subtitle,
              onTap: () => onOptionTap(opt.type),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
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

enum CapturePageOptionType { pasteText, voiceInput, manualEntry }

class CapturePageOptionData {
  const CapturePageOptionData({
    required this.type,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.subtitle,
  });

  final CapturePageOptionType type;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String subtitle;
}
