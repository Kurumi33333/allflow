import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_completed_section.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:flutter/material.dart';

class CalendarTaskListSection extends StatelessWidget {
  const CalendarTaskListSection({
    super.key,
    required this.tasks,
    required this.now,
    required this.onTaskTap,
    required this.onTaskCompleteTap,
    required this.onTaskDelete,
    this.onTaskSendToSpace,
    this.categoryAnalyzingTaskIds = const {},
    this.horizontalInset = AppSpacing.none,
    this.bottomPadding = AppSpacing.none,
    this.searchQuery = '',
  });

  final List<Task> tasks;
  final DateTime now;
  final void Function(Task task) onTaskTap;
  final void Function(Task task, Offset checkboxCenter) onTaskCompleteTap;
  final void Function(Task task) onTaskDelete;
  final void Function(Task task)? onTaskSendToSpace;
  final Set<String> categoryAnalyzingTaskIds;
  final double horizontalInset;
  final double bottomPadding;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    return AppSlidableActionScope(
      child: CustomScrollView(
        primary: false,
        slivers: [
          CalendarTaskListSliver(
            tasks: tasks,
            now: now,
            onTaskTap: onTaskTap,
            onTaskCompleteTap: onTaskCompleteTap,
            onTaskDelete: onTaskDelete,
            onTaskSendToSpace: onTaskSendToSpace,
            categoryAnalyzingTaskIds: categoryAnalyzingTaskIds,
            horizontalInset: horizontalInset,
            bottomPadding: bottomPadding,
            searchQuery: searchQuery,
          ),
        ],
      ),
    );
  }
}

class CalendarTaskListSliver extends StatelessWidget {
  const CalendarTaskListSliver({
    super.key,
    required this.tasks,
    required this.now,
    required this.onTaskTap,
    required this.onTaskCompleteTap,
    required this.onTaskDelete,
    this.onTaskSendToSpace,
    this.categoryAnalyzingTaskIds = const {},
    this.horizontalInset = AppSpacing.none,
    this.bottomPadding = AppSpacing.none,
    this.searchQuery = '',
  });

  final List<Task> tasks;
  final DateTime now;
  final void Function(Task task) onTaskTap;
  final void Function(Task task, Offset checkboxCenter) onTaskCompleteTap;
  final void Function(Task task) onTaskDelete;
  final void Function(Task task)? onTaskSendToSpace;
  final Set<String> categoryAnalyzingTaskIds;
  final double horizontalInset;
  final double bottomPadding;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    final pending = <Task>[];
    final completed = <Task>[];
    for (final task in tasks) {
      (task.isCompleted ? completed : pending).add(task);
    }
    return SliverPadding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      sliver: SliverList.builder(
        itemCount: pending.length +
            (pending.isNotEmpty && completed.isNotEmpty ? 1 : 0) +
            completed.length,
        itemBuilder: (context, index) {
          if (index < pending.length) {
            final task = pending[index];
            final meta = _buildPendingTimeMeta(task, now);
            return AppSlidableTaskRow(
              taskId: task.id,
              completed: false,
              onCompleteToggle: () => onTaskCompleteTap(task, Offset.zero),
              onEdit: () => onTaskTap(task),
              onDelete: () => onTaskDelete(task),
              onSendToSpace: onTaskSendToSpace == null
                  ? null
                  : () => onTaskSendToSpace!(task),
              surfaceStyle: AppSlidableSurfaceStyle.divider,
              horizontalSurfaceInset: horizontalInset,
              showBottomDivider:
                  index < pending.length - 1 || completed.isNotEmpty,
              child: InboxTaskRow(
                title: task.title,
                timeLabel: meta.label,
                onTap: () => onTaskTap(task),
                onCheckboxTap: (center) => onTaskCompleteTap(task, center),
                timeColor: meta.color,
                isCollaborative: task.isCollaborative,
                isOverdue: meta.isOverdue,
                isImportant: task.isImportant,
                categoryKey: TaskCategoryPresets.categoryForTask(task).key,
                categoryName: TaskCategoryPresets.categoryForTask(task).name,
                categoryAnalyzing: categoryAnalyzingTaskIds.contains(task.id),
                searchQuery: searchQuery,
                checkbox: const InboxTaskCheckbox(checked: false),
              ),
            );
          }
          if (pending.isNotEmpty &&
              completed.isNotEmpty &&
              index == pending.length) {
            return const SizedBox(height: AppSpacing.sm);
          }
          final completedIndex = index -
              pending.length -
              (pending.isNotEmpty && completed.isNotEmpty ? 1 : 0);
          final task = completed[completedIndex];
          return InboxCompletedRow(
            task: task,
            onTap: () => onTaskTap(task),
            onCompleteTap: (center) => onTaskCompleteTap(task, center),
            onDelete: () => onTaskDelete(task),
            horizontalInset: horizontalInset,
            categoryAnalyzing: categoryAnalyzingTaskIds.contains(task.id),
            searchQuery: searchQuery,
            showBottomDivider: completedIndex < completed.length - 1,
          );
        },
      ),
    );
  }
}

_PendingTimeMeta _buildPendingTimeMeta(Task task, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);

  if (dueDay.isBefore(today)) {
    return _PendingTimeMeta(
      label: formatTaskListTime(task.dueAt, now: now),
      color: AppColors.error,
      isOverdue: true,
    );
  }
  if (dueDay == today || dueDay == tomorrow) {
    return _PendingTimeMeta(
      label: formatTaskListTime(task.dueAt, now: now),
      color: AppColors.primary,
      isOverdue: false,
    );
  }
  return _PendingTimeMeta(
    label: formatTaskListTime(task.dueAt, now: now),
    color: AppColors.primary,
    isOverdue: false,
  );
}

class _PendingTimeMeta {
  const _PendingTimeMeta({
    required this.label,
    required this.color,
    required this.isOverdue,
  });

  final String label;
  final Color color;
  final bool isOverdue;
}
