import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:gap/gap.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';

class TodayTaskCard extends StatelessWidget {
  const TodayTaskCard({
    super.key,
    required this.task,
    required this.isOverdue,
    required this.onTap,
    required this.onCompleteTap,
    this.compact = false,
  });

  final Task task;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final done = task.isCompleted;
    final overdueVisual = isOverdue && !done;
    final timeLabel = isOverdue
        ? '逾期 · ${formatTaskSubtitle(task.dueAt)}'
        : formatTaskSubtitle(task.dueAt);
    final courseLabel = task.courseName.isEmpty ? '学习任务' : task.courseName;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: overdueVisual
            ? AppColors.errorSoft.withValues(alpha: 0.6)
            : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: overdueVisual
              ? AppColors.error.withValues(alpha: 0.45)
              : AppColors.borderSubtle.withValues(alpha: 0.7),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md3,
        ),
        child: Row(
          children: [
            Semantics(
              button: true,
              label: done ? '标记为未完成' : '标记为已完成',
              child: SizedBox(
                width: AppSpacing.xl + AppSpacing.md,
                height: AppSpacing.xl + AppSpacing.md,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onCompleteTap,
                  child: Center(
                    child: Container(
                      width: AppSpacing.xl,
                      height: AppSpacing.xl,
                      decoration: BoxDecoration(
                        color:
                            done ? AppColors.successSoft : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: done ? AppColors.success : AppColors.border,
                          width: 1.8,
                        ),
                      ),
                      child: done
                          ? Icon(
                              AppIcons.check_rounded,
                              color: AppColors.success,
                              size: AppSpacing.md3 + AppSpacing.xs,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const Gap(AppSpacing.sm),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.bodyMedium ?? AppTypography.bodyMedium)
                          .copyWith(
                        color: AppColors.textPrimary,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor:
                            AppColors.textSecondary.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      courseLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                        color: AppColors.textTertiary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Gap(AppSpacing.sm),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Row(
                children: [
                  Text(
                    timeLabel,
                    style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                      color:
                          isOverdue ? AppColors.error : AppColors.textTertiary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Gap(AppSpacing.xs),
                  Icon(
                    AppIcons.chevron_right_rounded,
                    size: AppSpacing.md + AppSpacing.xs,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
