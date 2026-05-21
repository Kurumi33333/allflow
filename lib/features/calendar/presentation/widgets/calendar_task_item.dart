import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
import 'package:flutter/material.dart';

class CalendarTaskItem extends StatelessWidget {
  const CalendarTaskItem({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final subtitle = task.courseName.isEmpty
        ? formatTimeOnly(task.dueAt)
        : '${task.courseName} · ${formatTimeOnly(task.dueAt)}';
    return AppTaskCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      title: task.title,
      subtitle: subtitle,
      isCompleted: task.isCompleted,
      isImportant: task.isImportant,
    );
  }
}
