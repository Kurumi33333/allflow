import 'package:flutter/material.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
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
  });

  final Task task;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final VoidCallback onImportantTap;

  @override
  Widget build(BuildContext context) {
    final timeLabel = isOverdue
        ? '逾期 · ${formatTaskSubtitle(task.dueAt)}'
        : formatTaskSubtitle(task.dueAt);

    return AppTaskCard(
      title: task.title,
      timeLabel: timeLabel,
      isDone: task.isCompleted,
      isStarred: task.isImportant,
      onTap: onTap,
      onToggleDone: onCompleteTap,
      onToggleStar: onImportantTap,
    );
  }
}
