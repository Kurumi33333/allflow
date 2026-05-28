import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/today_task_card.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';

class CalendarTaskItem extends StatelessWidget {
  const CalendarTaskItem({
    super.key,
    required this.task,
    required this.isOverdue,
    required this.onTap,
    required this.onCompleteTap,
  });

  final Task task;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;

  @override
  Widget build(BuildContext context) {
    return TodayTaskCard(
      key: key,
      task: task,
      isOverdue: isOverdue,
      onTap: onTap,
      onCompleteTap: onCompleteTap,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
    );
  }
}
