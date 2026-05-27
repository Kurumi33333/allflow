import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:motor/motor.dart';

class TodayCompletedGroup extends StatelessWidget {
  const TodayCompletedGroup({
    super.key,
    required this.tasks,
    required this.onTap,
    required this.onCompleteTap,
    required this.isTaskTransitioningOut,
  });

  final List<Task> tasks;
  final void Function(Task task) onTap;
  final void Function(Task task) onCompleteTap;
  final bool Function(Task task) isTaskTransitioningOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.borderSubtle.withValues(alpha: 0.7)),
      ),
      child: Column(
        children: List.generate(tasks.length, (index) {
          final task = tasks[index];
          final isLast = index == tasks.length - 1;
          return Column(
            children: [
              _TodayCompletedItem(
                task: task,
                onTap: () => onTap(task),
                onCompleteTap: () => onCompleteTap(task),
                isTransitioningOut: isTaskTransitioningOut(task),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  color: AppColors.borderSubtle.withValues(alpha: 0.5),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _TodayCompletedItem extends StatelessWidget {
  const _TodayCompletedItem({
    required this.task,
    required this.onTap,
    required this.onCompleteTap,
    required this.isTransitioningOut,
  });

  final Task task;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final bool isTransitioningOut;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleMotionBuilder(
      value: isTransitioningOut ? 0.0 : 1.0,
      from: 0.0,
      motion: const MaterialSpringMotion.standardEffectsDefault(),
      builder: (context, value, child) {
        return Opacity(opacity: value.clamp(0.0, 1.0), child: child);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md3,
        ),
        child: Row(
          children: [
            SizedBox(
              width: AppSpacing.xl + AppSpacing.md,
              height: AppSpacing.xl + AppSpacing.md,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onCompleteTap,
                child: Center(
                  child: Container(
                    width: AppSpacing.xl,
                    height: AppSpacing.xl,
                    decoration: const BoxDecoration(
                      color: AppColors.successSoft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppColors.success,
                      size: AppSpacing.md3 + AppSpacing.xs,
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
                      style:
                          (textTheme.bodyMedium ?? AppTypography.bodyMedium)
                              .copyWith(
                        color: AppColors.textPrimary,
                        decoration: TextDecoration.lineThrough,
                        decorationColor:
                            AppColors.textSecondary.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      task.courseName.isEmpty ? '学习任务' : task.courseName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.bodySmall ?? AppTypography.meta)
                          .copyWith(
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
                    formatTaskSubtitle(task.dueAt),
                    style: (textTheme.bodySmall ?? AppTypography.meta)
                        .copyWith(
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Gap(AppSpacing.xs),
                  const Icon(
                    Icons.chevron_right_rounded,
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
