import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskNotesSection extends StatelessWidget {
  const EditTaskNotesSection({
    super.key,
    required this.isDark,
    required this.note,
    required this.noNotesText,
    required this.onShowSourceText,
    required this.onShowAiRawResponse,
    required this.showSourceTextAction,
    required this.showAiRawAction,
  });

  final bool isDark;
  final String? note;
  final String noNotesText;
  final VoidCallback onShowSourceText;
  final VoidCallback onShowAiRawResponse;
  final bool showSourceTextAction;
  final bool showAiRawAction;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasAction = showSourceTextAction || showAiRawAction;
    return EditTaskSectionCard(
      isDark: isDark,
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.notes_outlined,
                size: 20,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                l10n.editTaskNotes,
                style: AppTypography.cardTitle.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            note ?? noNotesText,
            style: AppTypography.bodyLarge.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
            ),
          ),
          if (hasAction) ...[
            const SizedBox(height: AppSpacing.md),
            EditTaskDivider(isDark: isDark),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (showSourceTextAction) ...[
                  Expanded(
                    child: _NoteActionButton(
                      isDark: isDark,
                      icon: AppIcons.description_outlined,
                      label: '查看原文',
                      onTap: onShowSourceText,
                    ),
                  ),
                ],
                if (showSourceTextAction && showAiRawAction)
                  const SizedBox(width: AppSpacing.sm),
                if (showAiRawAction) ...[
                  Expanded(
                    child: _NoteActionButton(
                      isDark: isDark,
                      icon: AppIcons.bug_report_outlined,
                      label: '查看识别结果',
                      onTap: onShowAiRawResponse,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteActionButton extends StatelessWidget {
  const _NoteActionButton({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool isDark;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressMotion(
      enabled: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          splashColor: (isDark ? AppColors.darkPrimary : AppColors.primary)
              .withValues(alpha: 0.08),
          highlightColor: (isDark ? AppColors.darkPrimary : AppColors.primary)
              .withValues(alpha: 0.05),
          child: Ink(
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceSecondary
                  : AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.md3,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color: isDark ? AppColors.darkPrimary : AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: AppTypography.captionBold.copyWith(
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
