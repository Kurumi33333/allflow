import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:intl/intl.dart';

class ReviewDraftCard extends StatelessWidget {
  const ReviewDraftCard({
    super.key,
    required this.task,
    required this.isDark,
    required this.confidence,
    required this.confidenceColor,
    required this.onDelete,
    required this.onToggleImportant,
    required this.onOpen,
    required this.onPickDate,
    required this.onPickTime,
    this.borderColor,
  });

  final Task task;
  final bool isDark;
  final String confidence;
  final Color confidenceColor;
  final Color? borderColor;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleImportant;
  final VoidCallback onOpen;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dueDate =
        DateFormat('yyyy-MM-dd', 'zh_CN').format(task.dueAt);
    final time = DateFormat('HH:mm', 'zh_CN').format(task.dueAt);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceRaised : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: borderColor ??
              (isDark
                  ? AppColors.darkBorder
                  : AppColors.border.withValues(alpha: 0.7)),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF1F1F26).withValues(alpha: 0.06),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            Row(
              children: [
                Icon(AppIcons.auto_awesome, color: confidenceColor, size: 16),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  confidence,
                  style: AppTypography.captionBold.copyWith(
                    color: confidenceColor,
                  ),
                ),
                const Spacer(),
                AppPressMotion(
                  enabled: true,
                  child: GestureDetector(
                    onTap: onDelete,
                    child: Icon(
                      AppIcons.delete_outline,
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.draftsTaskTitle,
              style: AppTypography.captionBold.copyWith(
                color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _InputBox(AppIcons.edit_outlined, task.title, isDark, onTap: onOpen),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.draftsDueDate,
                        style: AppTypography.captionBold.copyWith(
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _InputBox(
                        AppIcons.calendar_today_outlined,
                        dueDate,
                        isDark,
                        onTap: onPickDate,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.draftsTime,
                        style: AppTypography.captionBold.copyWith(
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _InputBox(
                        AppIcons.access_time_outlined,
                        time,
                        isDark,
                        onTap: onPickTime,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Icon(
                  AppIcons.school_outlined,
                  size: 18,
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  task.courseName,
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
                const Spacer(),
                Switch(
                  value: task.isImportant,
                  onChanged: onToggleImportant,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.draftsImportant,
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _InputBox extends StatelessWidget {
  const _InputBox(this.icon, this.value, this.isDark, {this.onTap});

  final IconData icon;
  final String value;
  final bool isDark;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
          ),
          const SizedBox(width: AppSpacing.md3),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodyMedium.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return box;
    return AppPressMotion(
      enabled: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: onTap,
        child: box,
      ),
    );
  }
}





