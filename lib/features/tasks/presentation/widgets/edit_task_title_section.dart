import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/models/task.dart';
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
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final hasFocus = _focusNode.hasFocus;
    final borderColor = hasFocus
        ? (isDark ? AppColors.darkPrimary : AppColors.primary)
        : (isDark ? AppColors.darkBorder : AppColors.borderSubtle);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _focusNode.requestFocus,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.cardPadding,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceSecondary
                  : AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(AppRadius.input),
              border: Border.all(color: borderColor, width: hasFocus ? 1.5 : 1),
            ),
            child: Row(
              children: [
                EditTaskLeadingIcon(
                  isDark: isDark,
                  icon: AppIcons.edit_outlined,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: TextField(
                    controller: widget.titleController,
                    focusNode: _focusNode,
                    textAlignVertical: TextAlignVertical.center,
                    onTapOutside: (_) => _focusNode.unfocus(),
                    style: AppTypography.titleLarge.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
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
  });

  final bool isDark;
  final Task task;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EditTaskSectionCard(
      isDark: isDark,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        children: [
          _EditTaskSwitchRow(
            isDark: isDark,
            icon: AppIcons.star_outline,
            title: l10n.editTaskImportant,
            value: task.isImportant,
            onTap: onToggleImportant,
          ),
          EditTaskDivider(isDark: isDark),
          _EditTaskSwitchRow(
            isDark: isDark,
            icon: AppIcons.check_circle_outline,
            title: l10n.editTaskCompleted,
            value: task.isCompleted,
            onTap: onToggleCompleted,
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
    required this.onTap,
  });

  final bool isDark;
  final IconData icon;
  final String title;
  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        splashColor: (isDark ? AppColors.darkPrimary : AppColors.primary)
            .withValues(alpha: 0.08),
        highlightColor: (isDark ? AppColors.darkPrimary : AppColors.primary)
            .withValues(alpha: 0.05),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Row(
            children: [
              Icon(
                icon,
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Switch(value: value, onChanged: (_) => onTap()),
            ],
          ),
        ),
      ),
    );
  }
}
