import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_stack_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_completed_section.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_pending_group.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_pending_time_logic.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_section_head.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_diff_task_list_motion.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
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
    this.onTaskReschedule,
    this.onChecklistItemToggle,
    this.pendingFooter,
    this.categoryAnalyzingTaskIds = const {},
    this.horizontalInset = AppSpacing.none,
    this.searchQuery = '',
    this.selectionMode = false,
    this.selectedTaskIds = const {},
    this.onTaskSelect,
    this.completedTotal,
    this.onCompletedVisibleCountChanged,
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
  final void Function(Task task)? onTaskReschedule;
  final Future<void> Function(Task task, String itemId)? onChecklistItemToggle;
  final Widget? pendingFooter;
  final Set<String> categoryAnalyzingTaskIds;
  final double horizontalInset;
  final String searchQuery;
  final bool selectionMode;
  final Set<String> selectedTaskIds;
  final ValueChanged<String>? onTaskSelect;

  /// Total completed tasks when [completed] holds only the newest of them.
  final int? completedTotal;

  /// Reports how many completed rows the section wants shown, so the owner
  /// can load that many.
  final ValueChanged<int>? onCompletedVisibleCountChanged;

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
  final _completingTaskIds = <String>{};
  final _uncompletingTaskIds = <String>{};

  @override
  void initState() {
    super.initState();
    _showCompleted = widget.pendingCount == 0;
  }

  @override
  void didUpdateWidget(covariant InboxTasksSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    _dropReturnedOutgoing(oldWidget);
    if (oldWidget.pendingCount == 0 && widget.pendingCount > 0) {
      _showCompleted = false;
    } else if (oldWidget.pendingCount > 0 &&
        widget.pendingCount == 0 &&
        widget.completed.isNotEmpty) {
      _showCompleted = true;
    }
  }

  /// A task undone (or redone) while its exit motion is still running comes
  /// back into the live list; its outgoing copy must go, or the same id sits
  /// in both lists and the exit never finishes.
  void _dropReturnedOutgoing(InboxTasksSection oldWidget) {
    Set<String> pendingIdsOf(InboxTasksSection section) => {
          for (final group in section.pendingGroups)
            for (final task in group.tasks) task.id,
        };
    Set<String> completedIdsOf(InboxTasksSection section) =>
        {for (final task in section.completed) task.id};

    // Only ids that were gone and are now back; a task whose data update
    // has not landed yet is still in both and keeps its exit motion.
    final oldPendingIds = pendingIdsOf(oldWidget);
    final returnedPending = pendingIdsOf(widget).difference(oldPendingIds);
    final oldCompletedIds = completedIdsOf(oldWidget);
    final returnedCompleted =
        completedIdsOf(widget).difference(oldCompletedIds);

    final hadPendingOutgoing = _pendingOutgoingTasks.length;
    _pendingOutgoingTasks.removeWhere((task) {
      final returned = returnedPending.contains(task.id);
      if (returned) _completingTaskIds.remove(task.id);
      return returned;
    });
    if (_pendingOutgoingTasks.length != hadPendingOutgoing) {
      for (final bucket in _pendingOutgoingByBucket.keys.toList()) {
        _pendingOutgoingByBucket[bucket] = _pendingOutgoingTasks
            .any((task) => bucketForPendingTask(task, widget.now) == bucket);
      }
      _pendingHasOutgoing =
          _pendingOutgoingByBucket.values.any((value) => value);
    }
    _completedOutgoingTasks.removeWhere((task) {
      final returned = returnedCompleted.contains(task.id);
      if (returned) _uncompletingTaskIds.remove(task.id);
      return returned;
    });
  }

  void _toggleCompleted() {
    setState(() {
      _showCompleted = !_showCompleted;
      if (!_showCompleted) {
        _visibleCount = InboxPageTokens.completedPageSize;
      }
    });
    if (!_showCompleted) {
      widget.onCompletedVisibleCountChanged?.call(_visibleCount);
    }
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
    if (task.isCompleted) {
      if (!AppMotion.reduced(context)) {
        setState(() {
          if (_completedOutgoingTasks.every((item) => item.id != task.id)) {
            _completedOutgoingTasks.add(task);
          }
          _uncompletingTaskIds.add(task.id);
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
        _completingTaskIds.add(task.id);
      });
    }
    widget.onTaskComplete(task, checkboxCenter);
  }

  void _removePendingOutgoing(Task task) {
    if (_pendingOutgoingTasks.every((item) => item.id != task.id)) return;
    final bucket = bucketForPendingTask(task, widget.now);
    setState(() {
      _pendingOutgoingTasks.removeWhere((item) => item.id == task.id);
      _completingTaskIds.remove(task.id);
      _pendingOutgoingByBucket[bucket] = _pendingOutgoingTasks
          .any((item) => bucketForPendingTask(item, widget.now) == bucket);
      _pendingHasOutgoing =
          _pendingOutgoingByBucket.values.any((value) => value);
    });
  }

  void _removeCompletedOutgoing(Task task) {
    if (_completedOutgoingTasks.every((item) => item.id != task.id)) return;
    setState(() {
      _completedOutgoingTasks.removeWhere((item) => item.id == task.id);
      _uncompletingTaskIds.remove(task.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pendingGroups = _pendingGroupsWithOutgoing();
    final completedAll = widget.completed
        .where((task) => !_completingTaskIds.contains(task.id))
        .toList(growable: false);
    final completedTotal = (widget.completedTotal ?? 0) > completedAll.length
        ? widget.completedTotal!
        : completedAll.length;
    final completedCount = completedTotal +
        _completedOutgoingTasks
            .where(
              (task) =>
                  _uncompletingTaskIds.contains(task.id) &&
                  completedAll.every((item) => item.id != task.id),
            )
            .length;
    final visibleEnd = _visibleCount.clamp(0, completedAll.length);
    final hasMore = completedTotal > visibleEnd;
    final completedVisible = completedAll.take(visibleEnd).toList();
    final completedMotionItems =
        _showCompleted ? completedVisible : const <Task>[];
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
          for (final group in pendingGroups)
            InboxPendingGroup(
              group: group,
              now: widget.now,
              outgoingTasks: _pendingOutgoingTasksFor(group.bucket),
              horizontalInset: widget.horizontalInset,
              onOutgoingChanged: (hasOutgoing) => _setPendingGroupOutgoing(
                group.bucket,
                hasOutgoing,
              ),
              onOutgoingComplete: _removePendingOutgoing,
              completingTaskIds: _completingTaskIds,
              uncompletingTaskIds: _uncompletingTaskIds,
              onTaskOpen: widget.onTaskOpen,
              onTaskComplete: _handleCompleteTap,
              onTaskDelete: widget.onTaskDelete,
              onTaskSendToSpace: widget.onTaskSendToSpace,
              onTaskReschedule: widget.onTaskReschedule,
              onChecklistItemToggle: widget.onChecklistItemToggle,
              categoryAnalyzingTaskIds: widget.categoryAnalyzingTaskIds,
              searchQuery: widget.searchQuery,
              selectionMode: widget.selectionMode,
              selectedTaskIds: widget.selectedTaskIds,
              onTaskSelect: widget.onTaskSelect,
            ),
        ],
        if (widget.pendingFooter != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                widget.horizontalInset,
                AppSpacing.sm,
                widget.horizontalInset,
                AppSpacing.none,
              ),
              child: widget.pendingFooter!,
            ),
          ),
        if (showPendingSection && showCompletedSection)
          const SliverToBoxAdapter(
            child: SizedBox(height: InboxPageTokens.groupHeaderTopGap),
          ),
        if (showCompletedSection) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.horizontalInset + AppSpacing.xs2,
              ),
              child: AppPressableSurface(
                onPressed: _toggleCompleted,
                semanticLabel: _showCompleted ? '收起已完成任务' : '展开已完成任务',
                child: SizedBox(
                  width: double.infinity,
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
                    trailingWidget: InboxCompletedSectionIndicator(
                      count: completedCount,
                      isExpanded: _showCompleted,
                    ),
                  ),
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
          AppDiffTaskSliverListMotion<Task>(
            key: const ValueKey('completed-diff-list'),
            items: completedMotionItems,
            outgoingItems: _completedOutgoingTasks,
            itemKey: (task) => task.id,
            outgoingHoldDurationFor: (task) =>
                _uncompletingTaskIds.contains(task.id)
                    ? AppMotion.checkboxUncheck
                    : null,
            estimatedExtent: AppTaskStackTokens.expandedItemStride,
            onOutgoingChanged: (hasOutgoing) {
              if (_completedHasOutgoing == hasOutgoing) return;
              setState(() => _completedHasOutgoing = hasOutgoing);
            },
            onOutgoingComplete: _removeCompletedOutgoing,
            builder: (context, task) {
              return InboxCompletedRow(
                task: task,
                completionMotion: _uncompletingTaskIds.contains(task.id)
                    ? InboxTaskCompletionMotion.uncompleting
                    : InboxTaskCompletionMotion.none,
                onTap: () => widget.onTaskOpen(task),
                onCompleteTap: (center) => _handleCompleteTap(task, center),
                onDelete: () => widget.onTaskDelete(task),
                horizontalInset: widget.horizontalInset,
                dividerIndent: InboxPageTokens.rowDividerIndent,
                showBottomDivider: task.id != lastCompletedVisibleId,
                categoryAnalyzing:
                    widget.categoryAnalyzingTaskIds.contains(task.id),
                searchQuery: widget.searchQuery,
              );
            },
          ),
          if (_showCompleted && hasMore)
            SliverToBoxAdapter(
              child: InboxLoadMoreButton(
                onTap: () {
                  setState(() {
                    _visibleCount += InboxPageTokens.completedLoadMoreStep;
                  });
                  widget.onCompletedVisibleCountChanged?.call(_visibleCount);
                },
              ),
            ),
        ],
      ],
    );
  }

  List<Task> _pendingOutgoingTasksFor(PendingTimeBucket bucket) {
    return [
      for (final task in _pendingOutgoingTasks)
        if (bucketForPendingTask(task, widget.now) == bucket) task,
    ];
  }

  List<PendingTimeGroup> _pendingGroupsWithOutgoing() {
    final groups = [
      for (final group in widget.pendingGroups)
        if (group.tasks.any((task) => !_uncompletingTaskIds.contains(task.id)))
          PendingTimeGroup(
            bucket: group.bucket,
            label: group.label,
            tasks: group.tasks
                .where((task) => !_uncompletingTaskIds.contains(task.id))
                .toList(growable: false),
          ),
    ];
    final existingBuckets = groups.map((group) => group.bucket).toSet();
    for (final task in _pendingOutgoingTasks) {
      final bucket = bucketForPendingTask(task, widget.now);
      if (existingBuckets.contains(bucket)) continue;
      groups.add(
        PendingTimeGroup(
          bucket: bucket,
          label: pendingBucketLabel(bucket),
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
