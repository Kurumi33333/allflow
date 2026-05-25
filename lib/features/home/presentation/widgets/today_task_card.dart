import 'package:flutter/material.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_shadows.dart';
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
  });

  final Task task;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final Duration entranceDelay;

  @override
  State<TodayTaskCard> createState() => _TodayTaskCardState();
}

class _TodayTaskCardState extends State<TodayTaskCard> {
  final double _doneScale = 1;

  @override
  Widget build(BuildContext context) {
    final timeLabel = widget.isOverdue
        ? '逾期 · ${formatTaskSubtitle(widget.task.dueAt)}'
        : formatTaskSubtitle(widget.task.dueAt);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = widget.isOverdue
        ? (isDark ? AppColors.darkErrorSoft : const Color(0xFFFFF6F5))
        : (widget.task.isCompleted
            ? (isDark
                ? AppColors.darkSurfaceSecondary
                : const Color(0xFFF9FAFC))
            : null);
    final borderColor = widget.isOverdue
        ? (isDark
            ? AppColors.darkError.withValues(alpha: 0.32)
            : AppColors.error.withValues(alpha: 0.12))
        : (widget.task.isCompleted
            ? (isDark ? AppColors.darkBorder : AppColors.borderSubtle)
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.md,
      ),
      borderRadius: AppRadius.md,
      backgroundColor: backgroundColor,
      borderColor: borderColor,
      shadow: shadow,
      showShadow: shadow != null,
      title: widget.task.title,
      timeLabel: timeLabel,
      isDone: widget.task.isCompleted,
      isImportant: widget.task.isImportant,
      onTap: widget.onTap,
      onToggleDone: widget.onCompleteTap,
      doneButtonScale: _doneScale,
    );

    return child;
  }
}
