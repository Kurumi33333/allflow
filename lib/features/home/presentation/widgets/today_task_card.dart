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
    this.animateEntrance = false,
  });

  final Task task;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final VoidCallback onImportantTap;
  final bool animateEntrance;

  @override
  Widget build(BuildContext context) {
    final timeLabel = isOverdue
        ? '逾期 · ${formatTaskSubtitle(task.dueAt)}'
        : formatTaskSubtitle(task.dueAt);
    final reduceMotion = AppMotion.reduced(context);
    final child = AppTaskCard(
      title: task.title,
      timeLabel: timeLabel,
      isDone: task.isCompleted,
      isStarred: task.isImportant,
      onTap: onTap,
      onToggleDone: onCompleteTap,
      onToggleStar: onImportantTap,
    );

    final completedKey = ValueKey('${task.id}-${task.isCompleted}');
    final content = KeyedSubtree(
      key: completedKey,
      child: child,
    );

    if (!animateEntrance || reduceMotion) {
      return content;
    }

    return TweenAnimationBuilder<double>(
      duration: AppMotion.fast,
      tween: Tween(begin: 0, end: 1),
      curve: AppMotion.enter,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 8),
            child: child,
          ),
        );
      },
      child: content,
    );
  }
}
