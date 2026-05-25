import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';

class CaptureQuickAddSection extends StatelessWidget {
  const CaptureQuickAddSection({
    super.key,
    required this.isDark,
    required this.hintText,
    required this.submitText,
    required this.emptyMessage,
    required this.controller,
    required this.onInputChanged,
    required this.recognitionHint,
    required this.hasRecognizedDueAt,
    required this.onVoiceTap,
    required this.onSubmit,
    this.focusNode,
  });

  final bool isDark;
  final String hintText;
  final String submitText;
  final String emptyMessage;
  final TextEditingController controller;
  final ValueChanged<String> onInputChanged;
  final String recognitionHint;
  final bool hasRecognizedDueAt;
  final VoidCallback onVoiceTap;
  final VoidCallback onSubmit;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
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
                  focusNode: focusNode,
                  onChanged: onInputChanged,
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: hasRecognizedDueAt
                  ? (isDark
                      ? AppColors.darkPrimary.withValues(alpha: 0.18)
                      : AppColors.primary.withValues(alpha: 0.08))
                  : (isDark
                      ? AppColors.darkSurfaceSecondary
                      : AppColors.surfaceSecondary),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              children: [
                Icon(
                  hasRecognizedDueAt
                      ? Icons.event_available_outlined
                      : Icons.auto_awesome_outlined,
                  size: 16,
                  color: hasRecognizedDueAt
                      ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                      : (isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    recognitionHint,
                    style: AppTypography.caption.copyWith(
                      color: hasRecognizedDueAt
                          ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                          : (isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
