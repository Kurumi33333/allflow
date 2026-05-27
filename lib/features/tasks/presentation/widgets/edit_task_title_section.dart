import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskTitleSection extends StatelessWidget {
  const EditTaskTitleSection({
    super.key,
    required this.isDark,
    required this.task,
    required this.titleController,
    required this.onToggleImportant,
    required this.onToggleCompleted,
  });

  final bool isDark;
  final Task task;
  final TextEditingController titleController;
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
                icon: AppIcons.edit_outlined,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: TextField(
                  controller: titleController,
                  style: AppTypography.titleLarge.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                    hintText: '输入任务标题',
                    hintStyle: AppTypography.titleLarge.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                    ),
                    contentPadding: EdgeInsets.zero,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _EditTaskSwitchRow(
            isDark: isDark,
            icon: AppIcons.star_outline,
            title: l10n.editTaskImportant,
            value: task.isImportant,
            onChanged: (_) => onToggleImportant(),
          ),
          const SizedBox(height: AppSpacing.sm),
          _EditTaskSwitchRow(
            isDark: isDark,
            icon: AppIcons.check_circle_outline,
            title: l10n.editTaskCompleted,
            value: task.isCompleted,
            onChanged: (_) => onToggleCompleted(),
          ),
        ],
      ),
    );
  }
}

class _EditTaskSwitchRow extends StatelessWidget {
  const _EditTaskSwitchRow({
    required this.isDark,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final bool isDark;
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          size: 22,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            title,
            style: AppTypography.cardTitle.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

