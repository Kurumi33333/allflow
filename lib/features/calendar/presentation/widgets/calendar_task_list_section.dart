import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_completed_group.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/task_card.dart';
import 'package:flutter/material.dart';

class CalendarTaskListSection extends StatelessWidget {
  const CalendarTaskListSection({
    super.key,
    required this.tasks,
    required this.now,
    required this.onTaskTap,
    required this.onTaskCompleteTap,
  });

  final List<Task> tasks;
  final DateTime now;
  final void Function(Task task) onTaskTap;
  final void Function(Task task) onTaskCompleteTap;

  bool _isOverdue(Task task) {
    final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);
    final today = DateTime(now.year, now.month, now.day);
    return dueDay.isBefore(today);
  }

  @override
  Widget build(BuildContext context) {
    final pending = tasks.where((task) => !task.isCompleted).toList();
    final completed = tasks.where((task) => task.isCompleted).toList();

    return Column(
      children: [
        ...pending.map(
          (task) => TaskCard.fromTask(
            key: ValueKey('calendar_pending_${task.id}'),
            task: task,
            isOverdue: _isOverdue(task),
            onTap: () => onTaskTap(task),
            onCompleteTap: () => onTaskCompleteTap(task),
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
          ),
        ),
        if (pending.isNotEmpty && completed.isNotEmpty)
          const SizedBox(height: AppSpacing.sm),
        if (completed.isNotEmpty)
          InboxCompletedGroup(
            tasks: completed,
            now: DateTime.now(),
            onTap: onTaskTap,
            onCompleteTap: onTaskCompleteTap,
          ),
      ],
    );
  }
}
