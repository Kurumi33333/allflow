import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/app_task_list_motion_item.dart';
import 'package:flutter/material.dart';

class InboxCompletedGroup extends StatelessWidget {
  const InboxCompletedGroup({
    super.key,
    required this.tasks,
    required this.onTap,
    required this.onCompleteTap,
    required this.onDelete,
    this.useGroupCard = true,
    this.horizontalInset = AppSpacing.none,
    this.categoryAnalyzingTaskIds = const {},
  });

  final List<Task> tasks;
  final void Function(Task task) onTap;
  final void Function(Task task, Offset checkboxCenter) onCompleteTap;
  final void Function(Task task) onDelete;
  final bool useGroupCard;
  final double horizontalInset;
  final Set<String> categoryAnalyzingTaskIds;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (useGroupCard) {
      return InboxCard(child: _buildRows(tasks, textTheme));
    }
    return _buildRows(
      tasks,
      textTheme,
      surfaceStyle: AppSlidableSurfaceStyle.divider,
    );
  }

  Widget _buildRows(
    List<Task> rows,
    TextTheme textTheme, {
    AppSlidableSurfaceStyle surfaceStyle = AppSlidableSurfaceStyle.card,
  }) {
    return InboxCard.separated(
      count: rows.length,
      showDivider: false,
      builder: (index) {
        final task = rows[index];
        return AppTaskListMotionItem(
          child: AppSlidableTaskRow(
            taskId: task.id,
            completed: true,
            onCompleteToggle: () => onCompleteTap(task, Offset.zero),
            onEdit: () => onTap(task),
            onDelete: () => onDelete(task),
            surfaceStyle: surfaceStyle,
            horizontalSurfaceInset: horizontalInset,
            showBottomDivider:
                surfaceStyle != AppSlidableSurfaceStyle.divider ||
                    index < rows.length - 1,
            child: InboxTaskRow(
              title: task.title,
              timeLabel: formatTaskSubtitle(task.dueAt),
              onTap: () => onTap(task),
              onCheckboxTap: (center) => onCompleteTap(task, center),
              isCollaborative: task.isCollaborative,
              isImportant: task.isImportant,
              categoryKey: TaskCategoryPresets.categoryForTask(task).key,
              categoryName: TaskCategoryPresets.categoryForTask(task).name,
              categoryAnalyzing: categoryAnalyzingTaskIds.contains(task.id),
              metaBadgeMuted: true,
              padding: const EdgeInsets.symmetric(
                horizontal: InboxTaskRowTokens.rowHorizontalPadding,
                vertical: InboxTaskRowTokens.rowVerticalPadding,
              ),
              titleStyle:
                  (textTheme.titleLarge ?? AppTypography.titleLarge).copyWith(
                fontSize: ((textTheme.titleLarge ?? AppTypography.titleLarge)
                            .fontSize ??
                        AppTypography.titleLarge.fontSize!) +
                    1,
                color: AppColors.completedText.withValues(
                  alpha: InboxPageTokens.completedTitleAlpha,
                ),
                fontWeight: FontWeight.w500,
              ),
              timeColor: AppColors.completedMeta.withValues(
                alpha: InboxPageTokens.completedTimeAlpha,
              ),
              checkbox: const InboxTaskCheckbox(
                checked: true,
                borderColor: AppColors.completedIcon,
                fillColor: AppColors.completedIcon,
                checkColor: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }
}
