import 'package:flutter/material.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_card.dart';

class TodayTaskCard extends StatelessWidget {
  const TodayTaskCard({
    super.key,
    required this.task,
    required this.isOverdue,
    required this.onTap,
    required this.onCompleteTap,
    required this.onImportantTap,
    required this.isCompleting,
    required this.isExiting,
    required this.isEntering,
  });

  final Task task;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final VoidCallback onImportantTap;
  final bool isCompleting;
  final bool isExiting;
  final bool isEntering;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitle = formatTaskSubtitle(task.dueAt);
    final deadlineColor = isOverdue
        ? (isDark ? AppColors.darkError : AppColors.error)
        : (isDark ? AppColors.darkPrimary : AppColors.primary);
    final isDimmed = task.isCompleted;
    final titleColor = isDimmed
        ? (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);
    final subtitleTextColor = isDimmed
        ? (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);
    final deadlineTextColor = isDimmed
        ? (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
        : deadlineColor;
    final starColor = task.isImportant
        ? (isDark ? AppColors.darkWarning : AppColors.warning)
        : (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary);

    Widget card = AppCard(
      key: ValueKey(task.id),
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      onTap: onTap,
      child: Row(
        children: [
          GestureDetector(
            onTap: onCompleteTap,
            child: _buildCheckbox(isDark),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: AppTypography.cardTitle.copyWith(
                    color: titleColor,
                    decoration:
                        task.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      isOverdue
                          ? Icons.warning_amber_rounded
                          : Icons.schedule_outlined,
                      size: 13,
                      color: deadlineTextColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      subtitle,
                      style: AppTypography.meta.copyWith(
                        color: deadlineTextColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (task.courseName.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isDimmed
                              ? (isDark
                                  ? AppColors.darkSurfaceMuted
                                  : AppColors.surfaceMuted)
                              : (isDark
                                  ? AppColors.darkPrimaryLight
                                  : AppColors.primaryLight),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          task.courseName,
                          style: AppTypography.caption.copyWith(
                            color: isDimmed
                                ? subtitleTextColor
                                : (isDark
                                    ? AppColors.darkPrimary
                                    : AppColors.primary),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: onImportantTap,
            child: Icon(
              task.isImportant ? Icons.star : Icons.star_border,
              color: starColor,
              size: 20,
            ),
          ),
        ],
      ),
    );

    if (isExiting) {
      card = TweenAnimationBuilder<double>(
        key: ValueKey('exit_${task.id}'),
        tween: Tween(begin: 1.0, end: 0.0),
        duration: AppMotion.taskExit,
        curve: AppMotion.emphasized,
        builder: (context, value, child) {
          final scale = 0.85 + value * 0.15;
          return Transform.scale(
            scale: scale,
            child: Opacity(opacity: value.clamp(0.0, 1.0), child: child),
          );
        },
        child: card,
      );
    }

    if (isEntering) {
      card = TweenAnimationBuilder<double>(
        key: ValueKey('enter_${task.id}'),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: AppMotion.taskEnter,
        curve: AppMotion.emphasized,
        builder: (context, value, child) {
          final opacity = value.clamp(0.0, 1.0);
          final scale = 0.96 + value * 0.04;
          return Opacity(
            opacity: opacity,
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: card,
      );
    }

    return card;
  }

  Widget _buildCheckbox(bool isDark) {
    final successColor = isDark ? AppColors.darkSuccess : AppColors.success;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final completedColor = isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
    final showFilled = task.isCompleted || isCompleting;
    final boxColor = task.isCompleted ? completedColor : successColor;

    Widget checkbox = Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        border: Border.all(
          color: showFilled ? boxColor : borderColor,
          width: 2,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xs),
        color: showFilled ? boxColor : null,
      ),
      child: showFilled
          ? CustomPaint(
              painter: _CheckmarkPainter(
                progress: 1.0,
                color: task.isCompleted ? Colors.white70 : Colors.white,
              ),
            )
          : null,
    );

    if (isCompleting) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: AppMotion.checkComplete,
        curve: AppMotion.enter,
        builder: (context, value, child) {
          final checkProgress = ((value - 0.2) / 0.8).clamp(0.0, 1.0);
          return Transform.scale(
            scale: value,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                border: Border.all(color: successColor, width: 2),
                borderRadius: BorderRadius.circular(AppRadius.xs),
                color: successColor,
              ),
              child: CustomPaint(
                painter: _CheckmarkPainter(progress: checkProgress, color: Colors.white),
              ),
            ),
          );
        },
      );
    }

    return checkbox;
  }
}

class _CheckmarkPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CheckmarkPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * 0.22, h * 0.52)
      ..lineTo(w * 0.42, h * 0.72)
      ..lineTo(w * 0.78, h * 0.28);

    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      paint,
    );
  }

  @override
  bool shouldRepaint(_CheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
