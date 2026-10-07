import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_stack_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_pending_time_logic.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/app_diff_task_list_motion.dart';
import 'package:allflow/shared/widgets/app_stacked_task_list.dart';
import 'package:flutter/material.dart';

class InboxPendingGroup extends StatefulWidget {
  const InboxPendingGroup({
    super.key,
    required this.group,
    required this.now,
    required this.outgoingTasks,
    required this.horizontalInset,
    required this.onOutgoingChanged,
    required this.onOutgoingComplete,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.onTaskDelete,
    this.onTaskSendToSpace,
    this.categoryAnalyzingTaskIds = const {},
    this.searchQuery = '',
  });

  final PendingTimeGroup group;
  final DateTime now;
  final List<Task> outgoingTasks;
  final double horizontalInset;
  final ValueChanged<bool> onOutgoingChanged;
  final void Function(Task task) onOutgoingComplete;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task, Offset checkboxCenter) onTaskComplete;
  final void Function(Task task) onTaskDelete;
  final void Function(Task task)? onTaskSendToSpace;
  final Set<String> categoryAnalyzingTaskIds;
  final String searchQuery;

  @override
  State<InboxPendingGroup> createState() => _InboxPendingGroupState();
}

class _InboxPendingGroupState extends State<InboxPendingGroup> {
  bool _stackExpanded = false;

  @override
  void didUpdateWidget(covariant InboxPendingGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_taskCountWithOutgoing <= AppTaskStackTokens.maxCollapsedItems &&
        _stackExpanded) {
      _stackExpanded = false;
    }
  }

  int get _taskCountWithOutgoing =>
      widget.group.tasks.length + widget.outgoingTasks.length;

  @override
  Widget build(BuildContext context) {
    final heading =
        '${widget.group.label} ${widget.group.tasks.length + widget.outgoingTasks.length}';
    final stackable =
        _taskCountWithOutgoing > AppTaskStackTokens.maxCollapsedItems;
    final pinnedTasks = widget.group.tasks
        .take(AppTaskStackTokens.pinnedVisibleCount)
        .toList(growable: false);
    final stackedTasks = widget.group.tasks
        .skip(AppTaskStackTokens.pinnedVisibleCount)
        .toList(growable: false);
    return SliverMainAxisGroup(
      key: ValueKey('inbox-pending-group-${widget.group.bucket.name}'),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              widget.horizontalInset + AppSpacing.xs2,
              AppSpacing.xs,
              widget.horizontalInset + AppSpacing.xs2,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                Text(
                  heading,
                  style: AppTypography.captionBold.copyWith(
                    color: pendingGroupColor(context, widget.group.bucket),
                  ),
                ),
                if (stackable) ...[
                  const Spacer(),
                  _PendingStackToggle(
                    label: widget.group.label,
                    expanded: _stackExpanded,
                    onTap: () => _setStackExpanded(!_stackExpanded),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (!stackable)
          AppDiffTaskSliverListMotion<Task>(
            key: ValueKey('pending-diff-list-${widget.group.bucket.name}'),
            items: widget.group.tasks,
            outgoingItems: widget.outgoingTasks,
            itemKey: (task) => task.id,
            estimatedExtent: AppTaskStackTokens.expandedItemStride,
            onOutgoingChanged: widget.onOutgoingChanged,
            onOutgoingComplete: widget.onOutgoingComplete,
            builder: _buildRow,
          ),
        if (stackable) ...[
          AppDiffTaskSliverListMotion<Task>(
            key: ValueKey(
              'pending-diff-list-${widget.group.bucket.name}-pinned',
            ),
            items: pinnedTasks,
            outgoingItems: widget.outgoingTasks,
            itemKey: (task) => task.id,
            estimatedExtent: AppTaskStackTokens.expandedItemStride,
            onOutgoingChanged: widget.onOutgoingChanged,
            onOutgoingComplete: widget.onOutgoingComplete,
            builder: _buildRow,
          ),
          AppStackedTaskSliver<Task>(
            key: ValueKey('pending-stack-${widget.group.bucket.name}'),
            items: stackedTasks,
            outgoingItems: widget.outgoingTasks,
            expanded: _stackExpanded,
            onExpandedChanged: _setStackExpanded,
            itemKey: (task) => task.id,
            onOutgoingChanged: widget.onOutgoingChanged,
            onOutgoingComplete: widget.onOutgoingComplete,
            builder: _buildRow,
          ),
        ],
      ],
    );
  }

  Widget _buildRow(BuildContext context, Task task) {
    return _InboxPendingRow(
      task: task,
      now: widget.now,
      onTap: () => widget.onTaskOpen(task),
      onCompleteTap: (center) => widget.onTaskComplete(task, center),
      onDelete: () => widget.onTaskDelete(task),
      onSendToSpace: widget.onTaskSendToSpace != null
          ? () => widget.onTaskSendToSpace!(task)
          : null,
      horizontalInset: widget.horizontalInset,
      categoryAnalyzing: widget.categoryAnalyzingTaskIds.contains(task.id),
      searchQuery: widget.searchQuery,
    );
  }

  void _setStackExpanded(bool value) {
    setState(() => _stackExpanded = value);
  }
}

class _PendingStackToggle extends StatelessWidget {
  const _PendingStackToggle({
    required this.label,
    required this.expanded,
    required this.onTap,
  });

  final String label;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel: expanded ? '收起$label剩余任务' : '展开$label剩余任务',
      clipBehavior: Clip.none,
      constraints: const BoxConstraints.tightFor(
        width: AppTaskStackTokens.collapseControlTapSize,
        height: AppTaskStackTokens.collapseControlTapSize,
      ),
      child: Icon(
        expanded ? AppIcons.keyboard_arrow_up : AppIcons.keyboard_arrow_down,
        size: AppTaskStackTokens.collapseControlIconSize,
        color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
      ),
    );
  }
}

class _InboxPendingRow extends StatelessWidget {
  const _InboxPendingRow({
    required this.task,
    required this.now,
    required this.onTap,
    required this.onCompleteTap,
    required this.onDelete,
    required this.horizontalInset,
    required this.categoryAnalyzing,
    required this.searchQuery,
    this.onSendToSpace,
  });

  final Task task;
  final DateTime now;
  final VoidCallback onTap;
  final void Function(Offset checkboxCenter) onCompleteTap;
  final VoidCallback onDelete;
  final double horizontalInset;
  final bool categoryAnalyzing;
  final String searchQuery;
  final VoidCallback? onSendToSpace;

  @override
  Widget build(BuildContext context) {
    final timeMeta = buildPendingTimeMeta(task, now);

    return AppSlidableTaskRow(
      taskId: task.id,
      completed: false,
      onCompleteToggle: () => onCompleteTap(Offset.zero),
      onEdit: onTap,
      onDelete: onDelete,
      onSendToSpace: onSendToSpace,
      surfaceStyle: AppSlidableSurfaceStyle.divider,
      horizontalSurfaceInset: horizontalInset,
      child: InboxTaskRow(
        title: task.title,
        timeLabel: timeMeta.label,
        onTap: onTap,
        onCheckboxTap: onCompleteTap,
        timeColor: timeMeta.color,
        isCollaborative: task.isCollaborative,
        isOverdue: timeMeta.isOverdue,
        isImportant: task.isImportant,
        categoryKey: TaskCategoryPresets.categoryForTask(task).key,
        categoryName: TaskCategoryPresets.categoryForTask(task).name,
        categoryAnalyzing: categoryAnalyzing,
        searchQuery: searchQuery,
        checkbox: const InboxTaskCheckbox(checked: false),
      ),
    );
  }
}
