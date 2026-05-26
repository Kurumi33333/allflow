import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:motor/motor.dart';

class TodayUpcomingCard extends StatelessWidget {
  const TodayUpcomingCard({
    super.key,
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
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isMath = task.courseName.contains('数学') || task.title.contains('高数');
    final icon = isMath ? Icons.functions_rounded : Icons.menu_book_rounded;
    final iconBg = isMath
        ? colorScheme.secondaryContainer.withValues(alpha: 0.72)
        : colorScheme.primaryContainer.withValues(alpha: 0.72);
    final iconFg = isMath ? colorScheme.onSecondaryContainer : colorScheme.primary;
    final dueLabel = formatTaskSubtitle(task.dueAt);

    return SingleMotionBuilder(
      value: isTransitioningOut ? 0.0 : 1.0,
      from: 0.0,
      motion: const MaterialSpringMotion.expressiveSpatialDefault(),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 10),
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onCompleteTap,
        child: AppCard(
          margin: const EdgeInsets.only(bottom: AppSpacing.sm + AppSpacing.xs),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md3,
          ),
          borderColor: AppColors.borderSubtle,
          backgroundColor: AppColors.surfaceRaised,
          showShadow: false,
          child: Row(
            children: [
              Container(
                width: AppSpacing.xl + AppSpacing.sm,
                height: AppSpacing.xl + AppSpacing.sm,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(AppSpacing.md),
                ),
                child: Icon(icon, color: iconFg, size: AppSpacing.lg),
              ),
              const Gap(AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.titleMedium ?? AppTypography.titleMedium)
                          .copyWith(color: AppColors.textPrimary),
                    ),
                    const Gap(AppSpacing.xs),
                    Row(
                      children: [
                        Container(
                          width: AppSpacing.sm,
                          height: AppSpacing.sm,
                          decoration: BoxDecoration(
                              color: iconFg, shape: BoxShape.circle),
                        ),
                        const Gap(AppSpacing.sm),
                        Expanded(
                          child: Text(
                            task.courseName.isEmpty ? '学习任务' : task.courseName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Gap(AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    dueLabel,
                    style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Gap(AppSpacing.xs),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textTertiary,
                    size: AppSpacing.md + AppSpacing.xs,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
