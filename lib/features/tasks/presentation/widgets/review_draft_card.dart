import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_title_section.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:intl/intl.dart';

class ReviewDraftCard extends StatelessWidget {
  const ReviewDraftCard({
    super.key,
    required this.task,
    required this.isDark,
    required this.confidence,
    required this.confidenceColor,
    required this.onDelete,
    required this.onToggleImportant,
    required this.onOpen,
    required this.onPickDate,
    required this.onPickTime,
    required this.onPickCategory,
  });

  final Task task;
  final bool isDark;
  final String confidence;
  final Color confidenceColor;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleImportant;
  final VoidCallback onOpen;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final VoidCallback onPickCategory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    final dueDate = DateFormat('yyyy-MM-dd', 'zh_CN').format(task.dueAt);
    final time = formatPeriodTime(task.dueAt);
    final category = TaskCategoryPresets.categoryForTask(task);

    return EditTaskSectionCard(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.cardPadding,
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.none,
            ),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: ShapeDecoration(
                    color: confidenceColor.withValues(alpha: 0.12),
                    shape: AppShapes.smoothRect(AppRadius.chip),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm2,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          AppIcons.auto_awesome,
                          color: confidenceColor,
                          size: 14,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          confidence,
                          style: AppTypography.captionBold.copyWith(
                            color: confidenceColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                AppIconButton(
                  icon: AppIcons.delete_outline,
                  tooltip: '删除',
                  variant: AppActionVariant.danger,
                  size: AppActionSize.sm,
                  iconSize: AppIconTokens.iconSizeSm,
                  shadowEnabled: false,
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
          AppPressableSurface(
            onPressed: onOpen,
            alignment: Alignment.centerLeft,
            semanticLabel: l10n.draftsTaskTitle,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.cardPadding,
              AppSpacing.xs,
              AppSpacing.cardPadding,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    style: AppTypography.titleLarge.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  AppIcons.chevron_right,
                  color: colors.textTertiary,
                  size: AppIconTokens.iconSizeSm,
                ),
              ],
            ),
          ),
          EditTaskDivider(isDark: isDark, indented: false),
          EditTaskRow(
            isDark: isDark,
            icon: AppIcons.calendar_today_outlined,
            iconColor: SettingsIconBadge.red,
            label: l10n.draftsDueDate,
            value: dueDate,
            onTap: onPickDate,
          ),
          EditTaskDivider(isDark: isDark),
          EditTaskRow(
            isDark: isDark,
            icon: AppIcons.access_time_outlined,
            label: l10n.draftsTime,
            value: time,
            onTap: onPickTime,
          ),
          EditTaskDivider(isDark: isDark),
          EditTaskRow(
            isDark: isDark,
            icon: AppTaskCategoryTokens.icon(category.key),
            iconColor: AppTaskCategoryTokens.color(category.key),
            label: '分类',
            value: category.name,
            semanticLabel: '修改任务分类',
            onTap: onPickCategory,
          ),
          EditTaskDivider(isDark: isDark),
          EditTaskSwitchRow(
            isDark: isDark,
            icon: AppIcons.star_outline,
            color: SettingsIconBadge.orange,
            title: l10n.draftsImportant,
            value: task.isImportant,
            onTap: () => onToggleImportant(!task.isImportant),
          ),
        ],
      ),
    );
  }
}
