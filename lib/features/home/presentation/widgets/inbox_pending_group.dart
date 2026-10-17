import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_stack_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_pending_time_logic.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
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
    this.completingTaskIds = const {},
    this.uncompletingTaskIds = const {},
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.onTaskDelete,
    this.onTaskSendToSpace,
    this.onTaskReschedule,
    this.onChecklistItemToggle,
    this.categoryAnalyzingTaskIds = const {},
    this.searchQuery = '',
    this.selectionMode = false,
    this.selectedTaskIds = const {},
    this.onTaskSelect,
  });

  final PendingTimeGroup group;
  final DateTime now;
  final List<Task> outgoingTasks;
  final double horizontalInset;
  final ValueChanged<bool> onOutgoingChanged;
  final void Function(Task task) onOutgoingComplete;
  final Set<String> completingTaskIds;
  final Set<String> uncompletingTaskIds;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task, Offset checkboxCenter) onTaskComplete;
  final void Function(Task task) onTaskDelete;
  final void Function(Task task)? onTaskSendToSpace;
  final void Function(Task task)? onTaskReschedule;
  final Future<void> Function(Task task, String itemId)? onChecklistItemToggle;
  final Set<String> categoryAnalyzingTaskIds;
  final String searchQuery;
  final bool selectionMode;
  final Set<String> selectedTaskIds;
  final ValueChanged<String>? onTaskSelect;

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
    final colors = AppColors.of(context);
    final count = widget.group.tasks.length + widget.outgoingTasks.length;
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
                Text.rich(
                  TextSpan(
                    text: widget.group.label,
                    style: AppTypography.titleMedium.copyWith(
                      color: colors.textPrimary,
                    ),
                    children: [
                      TextSpan(
                        text: ' $count',
                        style: AppTypography.bodyMedium.copyWith(
                          color: pendingGroupColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (stackable && !widget.selectionMode) ...[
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
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: widget.horizontalInset),
          sliver: DecoratedSliver(
            decoration: ShapeDecoration(
              color: colors.surfaceRaised,
              shape: AppShapes.smoothRect(InboxPageTokens.groupRadius),
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                if (!stackable || widget.selectionMode)
                  AppDiffTaskSliverListMotion<Task>(
                    key: ValueKey(
                        'pending-diff-list-${widget.group.bucket.name}'),
                    items: widget.group.tasks,
                    outgoingItems: widget.outgoingTasks,
                    itemKey: (task) => task.id,
                    outgoingHoldDurationFor: (task) =>
                        widget.completingTaskIds.contains(task.id)
                            ? AppMotion.checkComplete
                            : null,
                    estimatedExtent: AppTaskStackTokens.expandedItemStride,
                    onOutgoingChanged: widget.onOutgoingChanged,
                    onOutgoingComplete: widget.onOutgoingComplete,
                    builder: _buildRow,
                  ),
                if (stackable && !widget.selectionMode) ...[
                  AppDiffTaskSliverListMotion<Task>(
                    key: ValueKey(
                      'pending-diff-list-${widget.group.bucket.name}-pinned',
                    ),
                    items: pinnedTasks,
                    outgoingItems: widget.outgoingTasks,
                    itemKey: (task) => task.id,
                    outgoingHoldDurationFor: (task) =>
                        widget.completingTaskIds.contains(task.id)
                            ? AppMotion.checkComplete
                            : null,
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
                    outgoingHoldDurationFor: (task) =>
                        widget.completingTaskIds.contains(task.id)
                            ? AppMotion.checkComplete
                            : null,
                    onOutgoingChanged: widget.onOutgoingChanged,
                    onOutgoingComplete: widget.onOutgoingComplete,
                    builder: _buildStackedRow,
                  ),
                  if (!_stackExpanded &&
                      widget.outgoingTasks.isEmpty &&
                      stackedTasks.length > 1)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(
                          left: InboxPageTokens.groupRowInset +
                              InboxTaskRowTokens.rowHorizontalPadding +
                              InboxTaskRowTokens.checkboxTapTargetSize,
                          right: InboxPageTokens.groupRowInset +
                              InboxTaskRowTokens.rowHorizontalPadding,
                          top: AppSpacing.xs2,
                          bottom: AppSpacing.xs2,
                        ),
                        child: AppPressableSurface(
                          onPressed: () => _setStackExpanded(true),
                          semanticLabel: '展开剩余${stackedTasks.length - 1}项任务',
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.xs2,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                AppIcons.unfold_more_rounded,
                                size: AppSpacing.md2,
                                color: AppColors.of(context).primary,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                '还有 ${stackedTasks.length - 1} 项任务',
                                style: AppTypography.captionBold.copyWith(
                                  color: AppColors.of(context).primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStackedRow(BuildContext context, Task task) {
    // 层叠行需要不透明底色遮住后层；最后一行贴着卡片底边，补上卡片圆角。
    final isLast = task.id == widget.group.tasks.lastOrNull?.id;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.of(context).surfaceRaised,
        borderRadius: isLast
            ? const BorderRadius.vertical(
                bottom: Radius.circular(InboxPageTokens.groupRadius),
              )
            : null,
      ),
      child: _buildRow(context, task),
    );
  }

  Widget _buildRow(BuildContext context, Task task) {
    return _InboxPendingRow(
      task: task,
      now: widget.now,
      selectionMode: widget.selectionMode,
      selected: widget.selectedTaskIds.contains(task.id),
      onSelectionToggle: () => widget.onTaskSelect?.call(task.id),
      onTap: () => widget.onTaskOpen(task),
      onCompleteTap: (center) => widget.onTaskComplete(task, center),
      onDelete: () => widget.onTaskDelete(task),
      onSendToSpace: widget.onTaskSendToSpace != null
          ? () => widget.onTaskSendToSpace!(task)
          : null,
      onReschedule: widget.onTaskReschedule != null
          ? () => widget.onTaskReschedule!(task)
          : null,
      horizontalInset: InboxPageTokens.groupRowInset,
      showBottomDivider: task.id != widget.group.tasks.lastOrNull?.id,
      categoryAnalyzing: widget.categoryAnalyzingTaskIds.contains(task.id),
      searchQuery: widget.searchQuery,
      completionMotion: widget.completingTaskIds.contains(task.id)
          ? InboxTaskCompletionMotion.completing
          : widget.uncompletingTaskIds.contains(task.id)
              ? InboxTaskCompletionMotion.uncompleting
              : InboxTaskCompletionMotion.none,
      onChecklistItemToggle: widget.onChecklistItemToggle == null
          ? null
          : (itemId) => widget.onChecklistItemToggle!(task, itemId),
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
    required this.selectionMode,
    required this.selected,
    required this.onSelectionToggle,
    required this.onTap,
    required this.onCompleteTap,
    required this.onDelete,
    required this.horizontalInset,
    required this.showBottomDivider,
    required this.categoryAnalyzing,
    required this.searchQuery,
    required this.completionMotion,
    this.onSendToSpace,
    this.onReschedule,
    this.onChecklistItemToggle,
  });

  final Task task;
  final DateTime now;
  final bool selectionMode;
  final bool selected;
  final VoidCallback onSelectionToggle;
  final VoidCallback onTap;
  final void Function(Offset checkboxCenter) onCompleteTap;
  final VoidCallback onDelete;
  final double horizontalInset;
  final bool showBottomDivider;
  final bool categoryAnalyzing;
  final String searchQuery;
  final InboxTaskCompletionMotion completionMotion;
  final VoidCallback? onSendToSpace;
  final VoidCallback? onReschedule;
  final Future<void> Function(String itemId)? onChecklistItemToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final timeMeta = buildPendingTimeMeta(
      task,
      now,
      primary: AppColors.of(context).primary,
    );
    final InboxTaskCheckboxAnimationBuilder? checkboxAnimationBuilder =
        selectionMode
            ? null
            : ({
                required double progress,
                required double pressScale,
                required bool unchecking,
              }) =>
                InboxTaskCheckbox(
                  checked: progress >= 1,
                  completionProgress: progress,
                  unchecking: unchecking,
                  pressScale: pressScale,
                  showCompletionBurst: !unchecking && progress > 0,
                  borderColor: AppColors.borderStrong,
                  checkColor: Colors.white,
                  fillColor: AppColors.completedIcon,
                );

    final row = InboxTaskRow(
      title: task.title,
      timeLabel: timeMeta.label,
      onTap: selectionMode ? onSelectionToggle : onTap,
      onCheckboxTap: selectionMode ? (_) => onSelectionToggle() : onCompleteTap,
      timeColor: timeMeta.color,
      isCollaborative: task.isCollaborative,
      isImportant: task.isImportant,
      checklistCompletedCount: task.checklistCompletedCount,
      checklistTotalCount: task.checklistTotalCount,
      checklistItems: task.checklistItems,
      onChecklistItemToggle: selectionMode ? null : onChecklistItemToggle,
      categoryKey: TaskCategoryPresets.categoryForTask(task).key,
      categoryName: TaskCategoryPresets.categoryForTask(task).name,
      categoryAnalyzing: categoryAnalyzing,
      searchQuery: searchQuery,
      checkbox: InboxTaskCheckbox(
        checked: selectionMode ? selected : false,
        borderColor: selectionMode && selected
            ? AppColors.of(context).primary
            : AppColors.borderStrong,
        checkColor: Colors.white,
        fillColor:
            selectionMode && selected ? AppColors.of(context).primary : null,
      ),
      checkboxChecked: selectionMode ? selected : false,
      checkboxSemanticLabel: selectionMode
          ? selected
              ? l10n.inboxDeselectTask(task.title)
              : l10n.inboxSelectTask(task.title)
          : '标记为已完成',
      completionMotion:
          selectionMode ? InboxTaskCompletionMotion.none : completionMotion,
      checkboxAnimationBuilder: checkboxAnimationBuilder,
    );
    if (selectionMode) {
      return Semantics(
        container: true,
        button: true,
        selected: selected,
        label: selected
            ? l10n.inboxDeselectTask(task.title)
            : l10n.inboxSelectTask(task.title),
        onTap: onSelectionToggle,
        child: ExcludeSemantics(child: row),
      );
    }
    return AppSlidableTaskRow(
      taskId: task.id,
      completed: false,
      onCompleteToggle: () => onCompleteTap(Offset.zero),
      onEdit: onTap,
      onDelete: onDelete,
      onSendToSpace: onSendToSpace,
      onReschedule: onReschedule,
      surfaceStyle: AppSlidableSurfaceStyle.divider,
      horizontalSurfaceInset: horizontalInset,
      showBottomDivider: showBottomDivider,
      child: row,
    );
  }
}
