import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
import 'package:flutter/material.dart';

class CalendarTaskItem extends StatelessWidget {
  const CalendarTaskItem({super.key, required this.task});

  final Task task;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitle = task.courseName.isEmpty
        ? formatTimeOnly(task.dueAt)
        : '${task.courseName} · ${formatTimeOnly(task.dueAt)}';
    return AppTaskCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      title: task.title,
      subtitle: subtitle,
      isCompleted: task.isCompleted,
      leading: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: task.isCompleted
                ? (isDark ? AppColors.darkBorder : AppColors.border)
                : (isDark ? AppColors.darkBorder : AppColors.border),
            width: 2,
          ),
        ),
      ),
      trailing: task.isImportant
          ? Icon(
              Icons.star,
              color: isDark ? AppColors.darkWarning : AppColors.warning,
              size: 18,
            )
          : null,
    );
  }
}
