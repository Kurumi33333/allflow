import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskTitleSection extends StatefulWidget {
  const EditTaskTitleSection({
    super.key,
    required this.isDark,
    required this.titleController,
  });

  final bool isDark;
  final TextEditingController titleController;

  @override
  State<EditTaskTitleSection> createState() => _EditTaskTitleSectionState();
}

class _EditTaskTitleSectionState extends State<EditTaskTitleSection> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '任务标题',
          style: AppTypography.captionBold.copyWith(
            color:
                isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Material(
          color: Colors.transparent,
          child: AppPressableSurface(
            onPressed: _focusNode.requestFocus,
            pressFeedback: AppPressFeedback.none,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppActionTokens.editTaskControlMinHeight,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: widget.titleController,
                      focusNode: _focusNode,
                      textAlignVertical: TextAlignVertical.center,
                      onTapOutside: (_) => _focusNode.unfocus(),
                      maxLines: 1,
                      style: AppTypography.navTitle.copyWith(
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
                        hintStyle: AppTypography.navTitle.copyWith(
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
            ),
          ),
        ),
      ],
    );
  }
}

class EditTaskPropertiesSection extends StatelessWidget {
  const EditTaskPropertiesSection({
    super.key,
    required this.isDark,
    required this.task,
    required this.onToggleImportant,
    required this.onToggleCompleted,
    required this.onPickCategory,
    this.showCompletedToggle = true,
    this.showCategoryPicker = true,
  });

  final bool isDark;
  final Task task;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final ValueChanged<TaskCategory> onPickCategory;
  final bool showCompletedToggle;
  final bool showCategoryPicker;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final category = TaskCategoryPresets.categoryForTask(task);
    return Column(
      children: [
        _EditTaskSwitchRow(
          isDark: isDark,
          icon: AppIcons.star_outline,
          title: l10n.editTaskImportant,
          value: task.isImportant,
          onTap: onToggleImportant,
        ),
        if (showCompletedToggle) ...[
          EditTaskDivider(isDark: isDark),
          _EditTaskSwitchRow(
            isDark: isDark,
            icon: AppIcons.check_circle_outline,
            title: l10n.editTaskCompleted,
            value: task.isCompleted,
            onTap: onToggleCompleted,
          ),
        ],
        if (showCategoryPicker) ...[
          EditTaskDivider(isDark: isDark),
          EditTaskRow(
            isDark: isDark,
            icon: AppTaskCategoryTokens.icon(category.key),
            label: '任务分类',
            value: category.name,
            onTap: () => onPickCategory(category),
          ),
        ],
      ],
    );
  }
}

class _EditTaskSwitchRow extends StatelessWidget {
  const _EditTaskSwitchRow({
    required this.isDark,
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final bool isDark;
  final IconData icon;
  final String title;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressableSurface(
      onPressed: onTap,
      alignment: Alignment.centerLeft,
      constraints: const BoxConstraints(
        minHeight: AppActionTokens.editTaskControlMinHeight,
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              title,
              style: AppTypography.cardTitle.copyWith(
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Switch(value: value, onChanged: (_) => onTap()),
        ],
      ),
    );
  }
}
