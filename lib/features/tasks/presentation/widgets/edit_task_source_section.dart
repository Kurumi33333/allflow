import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';

class EditTaskSourceSection extends StatelessWidget {
  const EditTaskSourceSection({
    super.key,
    required this.isDark,
    required this.sourceText,
    required this.noSourceText,
    required this.aiRawResponse,
    required this.onShowAiRawResponse,
  });

  final bool isDark;
  final String? sourceText;
  final String noSourceText;
  final String? aiRawResponse;
  final VoidCallback onShowAiRawResponse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EditTaskSectionCard(
      isDark: isDark,
      backgroundColor: isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
      borderColor: isDark ? AppColors.darkPrimary.withValues(alpha: 0.2) : AppColors.primary.withValues(alpha: 0.12),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.source_outlined,
                size: 18,
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.editTaskSourceContext,
                style: AppTypography.captionBold.copyWith(
                  color: isDark ? AppColors.darkPrimary : AppColors.primary,
                ),
              ),
              const Spacer(),
              if (aiRawResponse != null && aiRawResponse!.trim().isNotEmpty)
                AppPressMotion(
                  enabled: true,
                  child: GestureDetector(
                    onTap: onShowAiRawResponse,
                    child: Row(
                      children: [
                        Icon(
                          Icons.bug_report_outlined,
                          size: 15,
                          color: isDark ? AppColors.darkPrimary : AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '查看AI返回',
                          style: AppTypography.caption.copyWith(
                            color: isDark ? AppColors.darkPrimary : AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            sourceText ?? noSourceText,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLarge.copyWith(
              height: 1.6,
              fontStyle: FontStyle.italic,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
