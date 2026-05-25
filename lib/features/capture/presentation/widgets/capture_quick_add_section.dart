import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_tag_chip.dart';
import 'package:flutter/material.dart';

enum CaptureQuickTag { exam, assignment, meeting }

class CaptureQuickAddSection extends StatelessWidget {
  const CaptureQuickAddSection({
    super.key,
    required this.isDark,
    required this.hintText,
    required this.submitText,
    required this.emptyMessage,
    required this.controller,
    required this.selectedTag,
    required this.tagLabels,
    required this.onTagChanged,
    required this.onVoiceTap,
    required this.onSubmit,
  });

  final bool isDark;
  final String hintText;
  final String submitText;
  final String emptyMessage;
  final TextEditingController controller;
  final CaptureQuickTag? selectedTag;
  final Map<CaptureQuickTag, String> tagLabels;
  final ValueChanged<CaptureQuickTag?> onTagChanged;
  final VoidCallback onVoiceTap;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final quickTags = [
      (
        tag: CaptureQuickTag.exam,
        label: tagLabels[CaptureQuickTag.exam] ?? '考试'
      ),
      (
        tag: CaptureQuickTag.assignment,
        label: tagLabels[CaptureQuickTag.assignment] ?? '作业'
      ),
      (
        tag: CaptureQuickTag.meeting,
        label: tagLabels[CaptureQuickTag.meeting] ?? '会议'
      ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.bolt_outlined,
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: hintText,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                  style: AppTypography.bodyLarge.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              IconButton(
                tooltip: '语音输入',
                onPressed: onVoiceTap,
                icon: Icon(
                  Icons.mic_none_outlined,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              GestureDetector(
                onTap: () {
                  final text = controller.text.trim();
                  if (text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(emptyMessage)),
                    );
                    return;
                  }
                  onSubmit();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    submitText,
                    style: AppTypography.captionBold.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: quickTags.map((entry) {
                final isSelected = selectedTag == entry.tag;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: AppTagChip(
                    label: entry.label,
                    selected: isSelected,
                    variant: entry.tag == CaptureQuickTag.exam
                        ? AppTagChipVariant.important
                        : entry.tag == CaptureQuickTag.assignment
                            ? AppTagChipVariant.course
                            : AppTagChipVariant.neutral,
                    onTap: () => onTagChanged(isSelected ? null : entry.tag),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
