import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';

class EditTaskScheduleSection extends StatelessWidget {
  const EditTaskScheduleSection({
    super.key,
    required this.isDark,
    required this.task,
    required this.dueAt,
    required this.onPickDeadline,
    required this.onPickCourse,
    required this.onShowInfo,
  });

  final bool isDark;
  final Task task;
  final DateTime dueAt;
  final VoidCallback onPickDeadline;
  final VoidCallback onPickCourse;
  final void Function(String message) onShowInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EditTaskSectionCard(
      isDark: isDark,
      child: Column(
        children: [
          EditTaskRow(
            isDark: isDark,
            icon: Icons.calendar_today_outlined,
            label: l10n.editTaskDeadline,
            value: formatTaskSubtitle(dueAt),
            onTap: onPickDeadline,
          ),
          EditTaskDivider(isDark: isDark),
          EditTaskRow(
            isDark: isDark,
            icon: Icons.school_outlined,
            label: l10n.editTaskCourse,
            value: task.courseName.isEmpty ? '未设置' : task.courseName,
            onTap: onPickCourse,
          ),
          EditTaskDivider(isDark: isDark),
          EditTaskRow(
            isDark: isDark,
            icon: Icons.notifications_outlined,
            label: l10n.editTaskReminders,
            value: l10n.editTaskReminderValue,
            onTap: () => onShowInfo(l10n.editTaskReminders),
          ),
        ],
      ),
    );
  }
}
