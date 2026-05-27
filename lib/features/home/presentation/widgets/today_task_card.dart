import 'package:flutter/material.dart';
import 'package:motor/motor.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_task_card_motion.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';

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
  final double _doneScale = 1;

  bool get _reduceMotion => AppMotion.reduced(context);

  @override
  Widget build(BuildContext context) {
    final timeLabel = widget.isOverdue
        ? '逾期 · ${formatTaskSubtitle(widget.task.dueAt)}'
        : formatTaskSubtitle(widget.task.dueAt);
    final courseLabel =
        widget.task.courseName.isEmpty ? '学习任务' : widget.task.courseName;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompletedCompact = widget.compact && widget.task.isCompleted;
    final completedBackgroundColor =
        isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary;
    final completedCompactBackgroundColor = isDark
        ? AppColors.darkSurfaceSecondary.withValues(alpha: 0.54)
        : AppColors.surfaceOverlay.withValues(alpha: 0.52);
    final completedBorderColor =
        isDark ? AppColors.darkBorder : AppColors.borderSubtle;
    final completedCompactBorderColor = isDark
        ? AppColors.darkBorder.withValues(alpha: 0.46)
        : AppColors.borderSubtle.withValues(alpha: 0.72);

    final backgroundColor = widget.isOverdue
        ? (isDark ? AppColors.darkErrorSoft : AppColors.errorSoft)
        : (isCompletedCompact
            ? completedCompactBackgroundColor
            : widget.task.isCompleted
                ? completedBackgroundColor
                : null);
    final borderColor = widget.isOverdue
        ? (isDark
            ? AppColors.darkError.withValues(alpha: 0.32)
            : AppColors.error.withValues(alpha: 0.12))
        : (isCompletedCompact
            ? completedCompactBorderColor
            : widget.task.isCompleted
                ? completedBorderColor
                : (isDark ? AppColors.darkBorder : AppColors.borderSubtle));
    final shadow = widget.isOverdue
        ? AppShadows.tinted(
            AppColors.error,
            blur: 20,
            y: 10,
            alpha: isDark ? 0.08 : 0.05,
          )
        : null;
    final child = AppTaskCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: EdgeInsets.symmetric(
        horizontal: widget.compact ? AppSpacing.md : AppSpacing.cardPadding,
        vertical: widget.compact ? AppSpacing.md3 : AppSpacing.md,
      ),
      borderRadius: AppRadius.md,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      shadow: shadow,
      showShadow: shadow != null && !isCompletedCompact,
      title: widget.task.title,
      timeLabel: timeLabel,
      isDone: widget.task.isCompleted,
      isImportant: widget.task.isImportant,
      leading: Text(
        courseLabel,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.caption.copyWith(
          color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
          fontWeight: FontWeight.w500,
        ),
      ),
      compact: widget.compact,
      onTap: widget.onTap,
      onToggleDone: widget.onCompleteTap,
      doneButtonScale: _doneScale,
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
