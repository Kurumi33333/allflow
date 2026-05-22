import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';

class EditTaskTitleSection extends StatelessWidget {
  const EditTaskTitleSection({
    super.key,
    required this.isDark,
    required this.task,
    required this.titleController,
    required this.courseController,
    required this.onToggleImportant,
    required this.onToggleCompleted,
  });

  final bool isDark;
  final Task task;
  final TextEditingController titleController;
  final TextEditingController courseController;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EditTaskSectionCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              EditTaskLeadingIcon(
                isDark: isDark,
                icon: Icons.edit_outlined,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: titleController,
                  style: AppTypography.titleLarge.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: '输入任务标题',
                    hintStyle: AppTypography.titleLarge.copyWith(
                      color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                    ),
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              EditTaskLeadingIcon(isDark: isDark, icon: Icons.school_outlined),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: courseController,
                  style: AppTypography.bodyLarge.copyWith(
                    color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: l10n.editTaskCourse,
                    hintStyle: AppTypography.bodyLarge.copyWith(
                      color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                    ),
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            children: [
              EditTaskTagChip(
                isDark: isDark,
                icon: Icons.star_outline,
                label: l10n.editTaskImportant,
                selected: task.isImportant,
                onTap: onToggleImportant,
              ),
              EditTaskTagChip(
                isDark: isDark,
                icon: null,
                label: task.isCompleted ? l10n.editTaskCompleted : l10n.editTaskPending,
                selected: task.isCompleted,
                onTap: onToggleCompleted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
