import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_stack_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_section_head.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/app_diff_task_list_motion.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
import 'package:allflow/shared/widgets/app_stacked_task_list.dart';
import 'package:flutter/material.dart';

class InboxTasksSection extends StatefulWidget {
  const InboxTasksSection({
    super.key,
    required this.pendingGroups,
    required this.pendingCount,
    required this.todayPendingCount,
    required this.overduePendingCount,
    required this.completed,
    required this.now,
    required this.emptyMessage,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.onTaskDelete,
    this.onTaskSendToSpace,
    this.horizontalInset = AppSpacing.none,
  });

  final List<PendingTimeGroup> pendingGroups;
  final int pendingCount;
  final int todayPendingCount;
  final int overduePendingCount;
  final List<Task> completed;
  final DateTime now;
  final String emptyMessage;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task, Offset checkboxCenter) onTaskComplete;
  final void Function(Task task) onTaskDelete;
  final void Function(Task task)? onTaskSendToSpace;
  final double horizontalInset;

  @override
  State<InboxTasksSection> createState() => _InboxTasksSectionState();
}

class _InboxTasksSectionState extends State<InboxTasksSection> {
  late bool _showCompleted;
  bool _pendingHasOutgoing = false;
  bool _completedHasOutgoing = false;
  int _visibleCount = InboxPageTokens.completedPageSize;
  final _pendingOutgoingTasks = <Task>[];
  final _pendingOutgoingByBucket = <PendingTimeBucket, bool>{};
  final _completedOutgoingTasks = <Task>[];

  @override
  void initState() {
    super.initState();
    _showCompleted = widget.pendingCount == 0;
  }

  @override
  void didUpdateWidget(covariant InboxTasksSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pendingCount == 0 && widget.pendingCount > 0) {
      _showCompleted = false;
    } else if (oldWidget.pendingCount > 0 &&
        widget.pendingCount == 0 &&
        widget.completed.isNotEmpty) {
      _showCompleted = true;
    }
  }

  void _toggleCompleted() {
    setState(() {
      _showCompleted = !_showCompleted;
      if (!_showCompleted) {
        _visibleCount = InboxPageTokens.completedPageSize;
      }
    });
  }

  void _setPendingGroupOutgoing(
    PendingTimeBucket bucket,
    bool hasOutgoing,
  ) {
    if (_pendingOutgoingByBucket[bucket] == hasOutgoing) return;
    setState(() {
      _pendingOutgoingByBucket[bucket] = hasOutgoing;
      _pendingHasOutgoing =
          _pendingOutgoingByBucket.values.any((value) => value);
    });
  }

  void _handleCompleteTap(Task task, Offset checkboxCenter) {
    // 已完成 → 取消勾选：立即生效。
    if (task.isCompleted) {
      if (!AppMotion.reduced(context)) {
        setState(() {
          if (_completedOutgoingTasks.every((item) => item.id != task.id)) {
            _completedOutgoingTasks.add(task);
          }
        });
      }
      widget.onTaskComplete(task, checkboxCenter);
      return;
    }

    if (!AppMotion.reduced(context)) {
      setState(() {
        if (_pendingOutgoingTasks.every((item) => item.id != task.id)) {
          _pendingOutgoingTasks.add(task);
        }
      });
    }
    widget.onTaskComplete(task, checkboxCenter);
  }

  void _removePendingOutgoing(Task task) {
    if (_pendingOutgoingTasks.every((item) => item.id != task.id)) return;
    final bucket = _bucketForPendingTask(task, widget.now);
    setState(() {
      _pendingOutgoingTasks.removeWhere((item) => item.id == task.id);
      _pendingOutgoingByBucket[bucket] = _pendingOutgoingTasks
          .any((item) => _bucketForPendingTask(item, widget.now) == bucket);
      _pendingHasOutgoing =
          _pendingOutgoingByBucket.values.any((value) => value);
    });
  }

  void _removeCompletedOutgoing(Task task) {
    if (_completedOutgoingTasks.every((item) => item.id != task.id)) return;
    setState(() {
      _completedOutgoingTasks.removeWhere((item) => item.id == task.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pendingGroups = _pendingGroupsWithOutgoing();
    final completedAll = widget.completed;
    final visibleEnd = _visibleCount.clamp(0, completedAll.length);
    final hasMore = completedAll.length > visibleEnd;
    final completedVisible = completedAll.take(visibleEnd).toList();
    final lastCompletedVisibleId =
        completedVisible.isEmpty ? null : completedVisible.last.id;
    final showPendingSection = pendingGroups.isNotEmpty ||
        _pendingHasOutgoing ||
        _pendingOutgoingTasks.isNotEmpty;
    final showCompletedSection = completedAll.isNotEmpty ||
        _completedHasOutgoing ||
        _completedOutgoingTasks.isNotEmpty;
    final showEmptyState = !showPendingSection && !showCompletedSection;

    return SliverMainAxisGroup(
      slivers: [
        if (showEmptyState)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.horizontalInset,
              ),
              child: AppEmptyState(
                icon: AppIcons.inbox_outlined,
                message: widget.emptyMessage,
                variant: AppEmptyStateVariant.quiet,
              ),
            ),
          ),
        if (showPendingSection) ...[
          SliverToBoxAdapter(
            child: _InboxPendingSummary(
              pendingCount: widget.pendingCount,
              todayPendingCount: widget.todayPendingCount,
              overduePendingCount: widget.overduePendingCount,
              horizontalInset: widget.horizontalInset,
            ),
          ),
          for (final group in pendingGroups)
            SliverToBoxAdapter(
              child: _InboxPendingGroup(
                group: group,
                now: widget.now,
                outgoingTasks: _pendingOutgoingTasksFor(group.bucket),
                horizontalInset: widget.horizontalInset,
                onOutgoingChanged: (hasOutgoing) => _setPendingGroupOutgoing(
                  group.bucket,
                  hasOutgoing,
                ),
                onOutgoingComplete: _removePendingOutgoing,
                onTaskOpen: widget.onTaskOpen,
                onTaskComplete: _handleCompleteTap,
                onTaskDelete: widget.onTaskDelete,
                onTaskSendToSpace: widget.onTaskSendToSpace,
              ),
            ),
          if (showCompletedSection)
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md3)),
        ],
        if (showCompletedSection) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.horizontalInset + AppSpacing.xs2,
              ),
              child: InboxSectionHead(
                title: '已完成',
                titleStyle: (Theme.of(context).textTheme.titleLarge ??
                        AppTypography.titleLarge)
                    .copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                ),
                trailingWidget: _CompletedSectionToggle(
                  count: completedAll.length,
                  isExpanded: _showCompleted,
                  onTap: _toggleCompleted,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AppMotionReveal(
              visible: _showCompleted,
              child: const SizedBox(height: AppSpacing.sm),
            ),
          ),
          SliverToBoxAdapter(
            child: AppMotionReveal(
              visible: _showCompleted,
              child: AppDiffTaskListMotion<Task>(
                key: const ValueKey('completed-diff-list'),
                items: completedVisible,
                outgoingItems: _completedOutgoingTasks,
                itemKey: (task) => task.id,
                onOutgoingChanged: (hasOutgoing) {
                  if (_completedHasOutgoing == hasOutgoing) return;
                  setState(() => _completedHasOutgoing = hasOutgoing);
                },
                onOutgoingComplete: _removeCompletedOutgoing,
                builder: (context, task) {
                  return RepaintBoundary(
                    child: _InboxCompletedRow(
                      task: task,
                      onTap: () => widget.onTaskOpen(task),
                      onCompleteTap: (center) =>
                          _handleCompleteTap(task, center),
                      onDelete: () => widget.onTaskDelete(task),
                      horizontalInset: widget.horizontalInset,
                      showBottomDivider: task.id != lastCompletedVisibleId,
                    ),
                  );
                },
              ),
            ),
          ),
          if (_showCompleted && hasMore)
            SliverToBoxAdapter(
              child: _LoadMoreButton(
                onTap: () => setState(() {
                  _visibleCount += InboxPageTokens.completedLoadMoreStep;
                }),
              ),
            ),
        ],
      ],
    );
  }

  List<Task> _pendingOutgoingTasksFor(PendingTimeBucket bucket) {
    return [
      for (final task in _pendingOutgoingTasks)
        if (_bucketForPendingTask(task, widget.now) == bucket) task,
    ];
  }

  List<PendingTimeGroup> _pendingGroupsWithOutgoing() {
    final groups = [
      for (final group in widget.pendingGroups)
        PendingTimeGroup(
          bucket: group.bucket,
          label: group.label,
          tasks: group.tasks,
        ),
    ];
    final existingBuckets = groups.map((group) => group.bucket).toSet();
    for (final task in _pendingOutgoingTasks) {
      final bucket = _bucketForPendingTask(task, widget.now);
      if (existingBuckets.contains(bucket)) continue;
      groups.add(
        PendingTimeGroup(
          bucket: bucket,
          label: _pendingBucketLabel(bucket),
          tasks: const [],
        ),
      );
      existingBuckets.add(bucket);
    }
    groups.sort(
      (a, b) => PendingTimeBucket.values
          .indexOf(a.bucket)
          .compareTo(PendingTimeBucket.values.indexOf(b.bucket)),
    );
    return groups;
  }
}

class _InboxPendingSummary extends StatelessWidget {
  const _InboxPendingSummary({
    required this.pendingCount,
    required this.todayPendingCount,
    required this.overduePendingCount,
    required this.horizontalInset,
  });

  final int pendingCount;
  final int todayPendingCount;
  final int overduePendingCount;
  final double horizontalInset;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalInset + AppSpacing.xs2,
        AppSpacing.none,
        horizontalInset + AppSpacing.xs2,
        AppSpacing.sm,
      ),
      child: Text(
        _pendingSummaryText(
          pendingCount: pendingCount,
          todayPendingCount: todayPendingCount,
          overduePendingCount: overduePendingCount,
        ),
        style: AppTypography.caption.copyWith(
          color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _InboxPendingGroup extends StatefulWidget {
  const _InboxPendingGroup({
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

  @override
  State<_InboxPendingGroup> createState() => _InboxPendingGroupState();
}

class _InboxPendingGroupState extends State<_InboxPendingGroup> {
  bool _stackExpanded = false;

  @override
  void didUpdateWidget(covariant _InboxPendingGroup oldWidget) {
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
    return Column(
      key: ValueKey('inbox-pending-group-${widget.group.bucket.name}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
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
                  color: _pendingGroupColor(context, widget.group.bucket),
                ),
              ),
              if (stackable) ...[
                const Spacer(),
                _PendingStackToggle(
                  label: widget.group.label,
                  expanded: _stackExpanded,
                  onTap: () => setState(() {
                    _stackExpanded = !_stackExpanded;
                  }),
                ),
              ],
            ],
          ),
        ),
        _InboxPendingTaskList(
          group: widget.group,
          now: widget.now,
          outgoingTasks: widget.outgoingTasks,
          stackExpanded: _stackExpanded,
          onStackExpandedChanged: (value) =>
              setState(() => _stackExpanded = value),
          horizontalInset: widget.horizontalInset,
          onOutgoingChanged: widget.onOutgoingChanged,
          onOutgoingComplete: widget.onOutgoingComplete,
          onTaskOpen: widget.onTaskOpen,
          onTaskComplete: widget.onTaskComplete,
          onTaskDelete: widget.onTaskDelete,
          onTaskSendToSpace: widget.onTaskSendToSpace,
        ),
      ],
    );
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

class _InboxPendingTaskList extends StatelessWidget {
  const _InboxPendingTaskList({
    required this.group,
    required this.now,
    required this.outgoingTasks,
    required this.stackExpanded,
    required this.onStackExpandedChanged,
    required this.horizontalInset,
    required this.onOutgoingChanged,
    required this.onOutgoingComplete,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.onTaskDelete,
    this.onTaskSendToSpace,
  });

  final PendingTimeGroup group;
  final DateTime now;
  final List<Task> outgoingTasks;
  final bool stackExpanded;
  final ValueChanged<bool> onStackExpandedChanged;
  final double horizontalInset;
  final ValueChanged<bool> onOutgoingChanged;
  final void Function(Task task) onOutgoingComplete;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task, Offset checkboxCenter) onTaskComplete;
  final void Function(Task task) onTaskDelete;
  final void Function(Task task)? onTaskSendToSpace;

  @override
  Widget build(BuildContext context) {
    final taskCountWithOutgoing = group.tasks.length + outgoingTasks.length;
    if (taskCountWithOutgoing <= AppTaskStackTokens.maxCollapsedItems) {
      return AppDiffTaskListMotion<Task>(
        key: ValueKey('pending-diff-list-${group.bucket.name}'),
        items: group.tasks,
        outgoingItems: outgoingTasks,
        itemKey: (task) => task.id,
        onOutgoingChanged: onOutgoingChanged,
        onOutgoingComplete: onOutgoingComplete,
        builder: _buildRow,
      );
    }

    final pinnedTasks = group.tasks
        .take(AppTaskStackTokens.pinnedVisibleCount)
        .toList(growable: false);
    final stackedTasks = group.tasks
        .skip(AppTaskStackTokens.pinnedVisibleCount)
        .toList(growable: false);

    return Column(
      children: [
        AppDiffTaskListMotion<Task>(
          key: ValueKey('pending-diff-list-${group.bucket.name}-pinned'),
          items: pinnedTasks,
          outgoingItems: outgoingTasks,
          itemKey: (task) => task.id,
          onOutgoingChanged: onOutgoingChanged,
          onOutgoingComplete: onOutgoingComplete,
          builder: _buildRow,
        ),
        AppStackedTaskList<Task>(
          key: ValueKey('pending-stack-${group.bucket.name}'),
          items: stackedTasks,
          outgoingItems: outgoingTasks,
          expanded: stackExpanded,
          onExpandedChanged: onStackExpandedChanged,
          itemKey: (task) => task.id,
          onOutgoingChanged: onOutgoingChanged,
          onOutgoingComplete: onOutgoingComplete,
          builder: _buildRow,
        ),
      ],
    );
  }

  Widget _buildRow(BuildContext context, Task task) {
    return RepaintBoundary(
      child: _InboxPendingRow(
        task: task,
        now: now,
        onTap: () => onTaskOpen(task),
        onCompleteTap: (center) => onTaskComplete(task, center),
        onDelete: () => onTaskDelete(task),
        onSendToSpace:
            onTaskSendToSpace != null ? () => onTaskSendToSpace!(task) : null,
        horizontalInset: horizontalInset,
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
    this.onSendToSpace,
  });

  final Task task;
  final DateTime now;
  final VoidCallback onTap;
  final void Function(Offset checkboxCenter) onCompleteTap;
  final VoidCallback onDelete;
  final double horizontalInset;
  final VoidCallback? onSendToSpace;

  @override
  Widget build(BuildContext context) {
    final timeMeta = _buildPendingTimeMeta(task, now);

    return AppSlidableTaskRow(
      taskId: task.id,
      completed: false,
      onCompleteToggle: () => onCompleteTap(Offset.zero),
      onEdit: onTap,
      onDelete: onDelete,
      onSendToSpace: onSendToSpace,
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
        checkbox: const InboxTaskCheckbox(checked: false),
      ),
    );
  }
}

class _InboxCompletedRow extends StatelessWidget {
  const _InboxCompletedRow({
    required this.task,
    required this.onTap,
    required this.onCompleteTap,
    required this.onDelete,
    required this.horizontalInset,
    required this.showBottomDivider,
  });

  final Task task;
  final VoidCallback onTap;
  final void Function(Offset checkboxCenter) onCompleteTap;
  final VoidCallback onDelete;
  final double horizontalInset;
  final bool showBottomDivider;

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
      showBottomDivider: showBottomDivider,
      child: InboxTaskRow(
        title: task.title,
        timeLabel: formatTaskSubtitle(task.dueAt),
        onTap: onTap,
        onCheckboxTap: onCompleteTap,
        isCollaborative: task.isCollaborative,
        isImportant: task.isImportant,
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
          color: isDark
              ? AppColors.darkTextSecondary
              : AppColors.completedText.withValues(
                  alpha: InboxPageTokens.completedTitleAlpha,
                ),
          fontWeight: FontWeight.w500,
        ),
        timeColor: isDark
            ? AppColors.darkTextTertiary
            : AppColors.completedMeta.withValues(
                alpha: InboxPageTokens.completedTimeAlpha,
              ),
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

String _pendingSummaryText({
  required int pendingCount,
  required int todayPendingCount,
  required int overduePendingCount,
}) {
  final parts = <String>[
    if (overduePendingCount > 0) '$overduePendingCount 逾期',
    if (todayPendingCount > 0) '$todayPendingCount 今天',
    '$pendingCount 待完成',
  ];
  return parts.join(' · ');
}

Color _pendingGroupColor(BuildContext context, PendingTimeBucket bucket) {
  if (bucket == PendingTimeBucket.overdue) {
    return AppColors.error
        .withValues(alpha: InboxPageTokens.overdueAccentAlpha);
  }
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
}

PendingTimeBucket _bucketForPendingTask(Task task, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);
  if (dueDay.isBefore(today)) return PendingTimeBucket.overdue;
  if (dueDay == today) {
    return task.dueAt.isBefore(now)
        ? PendingTimeBucket.overdue
        : PendingTimeBucket.today;
  }
  if (dueDay == tomorrow) return PendingTimeBucket.tomorrow;
  return PendingTimeBucket.later;
}

String _pendingBucketLabel(PendingTimeBucket bucket) {
  return switch (bucket) {
    PendingTimeBucket.overdue => '逾期',
    PendingTimeBucket.today => '今天',
    PendingTimeBucket.tomorrow => '明天',
    PendingTimeBucket.later => '之后',
  };
}

class _CompletedSectionToggle extends StatelessWidget {
  const _CompletedSectionToggle({
    required this.count,
    required this.isExpanded,
    required this.onTap,
  });

  final int count;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel: isExpanded ? '收起已完成任务' : '展开已完成任务',
      clipBehavior: Clip.none,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.none,
        vertical: AppSpacing.none,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style:
                (textTheme.titleMedium ?? AppTypography.titleMedium).copyWith(
              color:
                  isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: AppSpacing.micro),
          Icon(
            isExpanded
                ? AppIcons.keyboard_arrow_up
                : AppIcons.keyboard_arrow_down,
            size: AppSpacing.md2,
            color:
                isDark ? AppColors.darkTextTertiary : AppColors.completedArrow,
          ),
        ],
      ),
    );
  }
}

_PendingTimeMeta _buildPendingTimeMeta(Task task, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);

  if (dueDay.isBefore(today) || (dueDay == today && task.dueAt.isBefore(now))) {
    return _PendingTimeMeta(
      label: formatTaskSubtitle(task.dueAt),
      color:
          AppColors.error.withValues(alpha: InboxPageTokens.overdueAccentAlpha),
      isOverdue: true,
    );
  }
  if (dueDay == today || dueDay == tomorrow) {
    return _PendingTimeMeta(
      label: formatTaskSubtitle(task.dueAt, now: now),
      color: AppColors.primary,
      isOverdue: false,
    );
  }
  return _PendingTimeMeta(
    label: formatTaskSubtitle(task.dueAt),
    color: AppColors.primary,
    isOverdue: false,
  );
}

class _PendingTimeMeta {
  const _PendingTimeMeta({
    required this.label,
    required this.color,
    required this.isOverdue,
  });

  final String label;
  final Color color;
  final bool isOverdue;
}

class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.onTap});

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
