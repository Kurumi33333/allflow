import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:flutter/material.dart';

class InboxCompletedRow extends StatelessWidget {
  const InboxCompletedRow({
    super.key,
    required this.task,
    this.completionMotion = InboxTaskCompletionMotion.none,
    required this.onTap,
    required this.onCompleteTap,
    required this.onDelete,
    required this.horizontalInset,
    required this.showBottomDivider,
    this.categoryAnalyzing = false,
    this.searchQuery = '',
    this.dividerIndent,
  });

  final Task task;
  final InboxTaskCompletionMotion completionMotion;
  final VoidCallback onTap;
  final void Function(Offset checkboxCenter) onCompleteTap;
  final VoidCallback onDelete;
  final double horizontalInset;
  final bool showBottomDivider;
  final bool categoryAnalyzing;
  final String searchQuery;

  /// Draws the row separator as a hairline starting at this indent.
  final double? dividerIndent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return AppSlidableTaskRow(
      taskId: task.id,
      completed: true,
      onCompleteToggle: () => onCompleteTap(Offset.zero),
      onEdit: onTap,
      onDelete: onDelete,
      surfaceStyle: AppSlidableSurfaceStyle.divider,
      horizontalSurfaceInset: horizontalInset,
      dividerIndent: dividerIndent,
      showBottomDivider: showBottomDivider,
      child: InboxTaskRow(
        title: task.title,
        timeLabel: formatTaskSubtitle(task.dueAt),
        onTap: onTap,
        onCheckboxTap: onCompleteTap,
        checkboxChecked: true,
        completionMotion: completionMotion,
        checkboxAnimationBuilder: ({
          required progress,
          required pressScale,
          required unchecking,
        }) =>
            InboxTaskCheckbox(
          checked: progress >= 1,
          completionProgress: progress,
          unchecking: unchecking,
          pressScale: pressScale,
          borderColor: AppColors.completedIcon,
          fillColor: AppColors.completedIcon,
          checkColor: Colors.white,
        ),
        isCollaborative: task.isCollaborative,
        isImportant: task.isImportant,
        checklistCompletedCount: task.checklistCompletedCount,
        checklistTotalCount: task.checklistTotalCount,
        categoryKey: TaskCategoryPresets.categoryForTask(task).key,
        categoryName: TaskCategoryPresets.categoryForTask(task).name,
        categoryAnalyzing: categoryAnalyzing,
        searchQuery: searchQuery,
        metaBadgeMuted: true,
        padding: const EdgeInsets.symmetric(
          horizontal: InboxTaskRowTokens.rowHorizontalPadding,
          vertical: InboxTaskRowTokens.rowVerticalPadding,
        ),
        checkboxSemanticLabel: '标记为未完成',
        titleStyle: (textTheme.titleLarge ?? AppTypography.titleLarge).copyWith(
          fontSize:
              ((textTheme.titleLarge ?? AppTypography.titleLarge).fontSize ??
                      AppTypography.titleLarge.fontSize!) +
                  1,
          color: isDark ? AppColors.darkTextSecondary : AppColors.completedText,
          fontWeight: FontWeight.w500,
        ),
        timeColor:
            isDark ? AppColors.darkTextTertiary : AppColors.completedMeta,
        checkbox: const InboxTaskCheckbox(
          checked: true,
          borderColor: AppColors.completedIcon,
          fillColor: AppColors.completedIcon,
          checkColor: Colors.white,
        ),
      ),
    );
  }
}

class InboxCompletedSectionIndicator extends StatelessWidget {
  const InboxCompletedSectionIndicator({
    super.key,
    required this.count,
    required this.isExpanded,
  });

  final int count;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$count',
          style: (textTheme.titleMedium ?? AppTypography.titleMedium).copyWith(
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: AppSpacing.micro),
        Icon(
          isExpanded
              ? AppIcons.keyboard_arrow_up
              : AppIcons.keyboard_arrow_down,
          size: AppSpacing.md2,
          color: isDark ? AppColors.darkTextTertiary : AppColors.completedArrow,
        ),
      ],
    );
  }
}

class InboxLoadMoreButton extends StatelessWidget {
  const InboxLoadMoreButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Center(
        child: AppPressableSurface(
          onPressed: onTap,
          semanticLabel: '查看更多已完成任务',
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            '查看更多',
            style:
                (textTheme.titleMedium ?? AppTypography.titleMedium).copyWith(
              color:
                  isDark ? AppColors.darkTextTertiary : AppColors.completedMeta,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
