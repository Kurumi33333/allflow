import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:motor/motor.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_task_card_motion.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';

class TodayTaskCard extends StatefulWidget {
  const TodayTaskCard({
    super.key,
    required this.task,
    required this.isOverdue,
    required this.onTap,
    required this.onCompleteTap,
    this.entranceDelay = Duration.zero,
    this.isTransitioningOut = false,
    this.compact = false,
    this.animateEntrance = true,
  });

  final Task task;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final Duration entranceDelay;
  final bool isTransitioningOut;
  final bool compact;
  final bool animateEntrance;

  @override
  State<TodayTaskCard> createState() => _TodayTaskCardState();
}

class _TodayTaskCardState extends State<TodayTaskCard> {
  bool get _reduceMotion => AppMotion.reduced(context);

  @override
  Widget build(BuildContext context) {
    final timeLabel = widget.isOverdue
        ? '逾期 · ${formatTaskSubtitle(widget.task.dueAt)}'
        : formatTaskSubtitle(widget.task.dueAt);
    final courseLabel =
        widget.task.courseName.isEmpty ? '学习任务' : widget.task.courseName;
    final textTheme = Theme.of(context).textTheme;
    final done = widget.task.isCompleted;
    final child = Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border:
            Border.all(color: AppColors.borderSubtle.withValues(alpha: 0.7)),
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
                  onTap: widget.onCompleteTap,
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
                          ? const Icon(
                              Icons.check_rounded,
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
                onTap: widget.onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.task.title,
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
              onTap: widget.onTap,
              child: Row(
                children: [
                  Text(
                    timeLabel,
                    style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                      color: widget.isOverdue
                          ? AppColors.error
                          : AppColors.textTertiary,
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

    final movingDownToCompleted = !widget.task.isCompleted;
    final shouldAnimate =
        !_reduceMotion && (widget.isTransitioningOut || widget.animateEntrance);
    return SingleMotionBuilder(
      value: widget.isTransitioningOut ? 0.0 : 1.0,
      from:
          !_reduceMotion && widget.animateEntrance && !widget.isTransitioningOut
              ? 0
              : null,
      active: shouldAnimate,
      motion: widget.isTransitioningOut
          ? AppTaskCardMotion.transfer
          : AppTaskCardMotion.entrance,
      builder: (context, value, child) {
        final direction = movingDownToCompleted ? 1 : -1;
        final translateY =
            (1.0 - value) * (widget.isTransitioningOut ? 8 : 14) * direction;
        final scale = widget.isTransitioningOut ? 1.0 : (0.985 + value * 0.015);
        return Align(
          alignment: Alignment.topCenter,
          heightFactor: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, translateY),
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
