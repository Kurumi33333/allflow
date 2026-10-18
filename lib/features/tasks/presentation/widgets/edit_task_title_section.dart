import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/shared/widgets/actions/app_switch.dart';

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
        AppPressableSurface(
          onPressed: _focusNode.requestFocus,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPadding,
            vertical: AppSpacing.sm,
          ),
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
                    style: AppTypography.headlineMedium.copyWith(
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
                      hintStyle: AppTypography.headlineMedium.copyWith(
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
    this.showCompletedToggle = true,
  });

  final bool isDark;
  final Task task;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final bool showCompletedToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        EditTaskSwitchRow(
          isDark: isDark,
          icon: AppIcons.star_outline,
          color: SettingsIconBadge.orange,
          title: l10n.editTaskImportant,
          value: task.isImportant,
          onTap: onToggleImportant,
        ),
        if (showCompletedToggle) ...[
          EditTaskDivider(isDark: isDark),
          EditTaskSwitchRow(
            isDark: isDark,
            icon: AppIcons.check_circle_outline,
            color: AppColors.of(context).success,
            title: l10n.editTaskCompleted,
            value: task.isCompleted,
            onTap: onToggleCompleted,
          ),
        ],
      ],
    );
  }
}

class EditTaskSwitchRow extends StatelessWidget {
  const EditTaskSwitchRow({
    super.key,
    required this.isDark,
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final bool isDark;
  final IconData icon;
  final Color color;
  final String title;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressableSurface(
      onPressed: onTap,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.xs,
      ),
      constraints: const BoxConstraints(minHeight: EditTaskRow.minHeight),
      child: Row(
        children: [
          SettingsIconBadge(icon: icon, color: color),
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
          AppSwitch(value: value, onChanged: (_) => onTap()),
        ],
      ),
    );
  }
}
