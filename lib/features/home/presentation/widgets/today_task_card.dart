import 'package:flutter/material.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';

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
    final timeLabel = isOverdue
        ? '逾期 · ${formatTaskSubtitle(task.dueAt)}'
        : formatTaskSubtitle(task.dueAt);

    final card = AppTaskCard(
      title: task.title,
      timeLabel: timeLabel,
      isDone: task.isCompleted || isCompleting,
      isStarred: task.isImportant,
      onTap: onTap,
      onToggleDone: onCompleteTap,
      onToggleStar: onImportantTap,
    );

    if (isExiting) {
      return TweenAnimationBuilder<double>(
        key: ValueKey('exit_${task.id}'),
        tween: Tween(begin: 1.0, end: 0.0),
        duration: AppMotion.taskExit,
        curve: AppMotion.enter,
        builder: (context, value, child) {
          return Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 12 * (1 - value)),
              child: Transform.scale(scale: 0.96 + value * 0.04, child: child),
            ),
          );
        },
        child: card,
      );
    }

    if (isEntering) {
      return TweenAnimationBuilder<double>(
        key: ValueKey('enter_${task.id}'),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: AppMotion.taskEnter,
        curve: AppMotion.enter,
        builder: (context, value, child) {
          return Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, 10 * (1 - value)),
              child: Transform.scale(scale: 0.98 + value * 0.02, child: child),
            ),
          );
        },
        child: card,
      );
    }

    return card;
  }
}
