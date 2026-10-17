import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/active_now_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_time_logic.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_today_overview_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_week_overview.dart';
import 'package:allflow/features/home/presentation/widgets/overdue_review_sheet.dart';
import 'package:allflow/features/home/presentation/widgets/weekly_review_sheet.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/features/tasks/presentation/actions/task_space_actions.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/presentation/providers/task_category_analysis_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/actions/task_reschedule_undo.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_reschedule_sheet.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_category_filter_chips.dart';
import 'package:allflow/features/tasks/utils/task_search.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_inline_header_search.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/shared/widgets/app_skeleton.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 把 partition + completed 排序结果缓存到 provider 层。
/// 任务列表不变时 build() 不再重复 O(n log n) 排序分组。
final inboxBucketsProvider = Provider.autoDispose<InboxTaskBuckets>((ref) {
  final tasks = ref.watch(todayTasksProvider).valueOrNull ?? const <Task>[];
  final now = ref.watch(activeNowProvider).value ?? DateTime.now();
  final raw = partitionInboxTasks(tasks, now);
  final completed = [...raw.completed];
  sortCompletedTasksByLatestAction(completed);
  return InboxTaskBuckets(
    pending: raw.pending,
    completed: completed,
    todayPendingCount: raw.todayPendingCount,
    overduePendingCount: raw.overduePendingCount,
    pendingGroups: raw.pendingGroups,
  );
});

Task? _taskWithId(Iterable<Task> tasks, String id) {
  for (final task in tasks) {
    if (task.id == id) return task;
  }
  return null;
}

class InboxPage extends ConsumerStatefulWidget {
  const InboxPage({
    super.key,
    this.onOpenCalendarDate,
    this.onSelectionModeChanged,
  });

  final ValueChanged<DateTime>? onOpenCalendarDate;
  final ValueChanged<bool>? onSelectionModeChanged;

  @override
  ConsumerState<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends ConsumerState<InboxPage> {
  static const _overdueFirstUseHintKey =
      'inbox.overdue-review.first-use-hint.seen';
  final _completionQueue = <String, Future<void>>{};
  final _queuedCompletionStates = <String, bool>{};
  final _selectedTaskIds = <String>{};
  Timer? _snackBarDismissTimer;
  var _searchQuery = '';
  var _selectedCategoryKey = TaskCategoryPresets.allKey;
  var _selectionMode = false;
  var _batchBusy = false;
  var _overdueHintPreferenceLoaded = false;
  var _overdueHintSeen = false;
  var _showOverdueFirstUseHint = false;
  var _overdueHintEligible = false;
  var _overdueHintCheckScheduled = false;
  var _selectionPruneScheduled = false;

  static const _completionSnackBarDuration = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    unawaited(_loadOverdueHintPreference());
  }

  Future<void> _loadOverdueHintPreference() async {
    var seen = false;
    try {
      seen = ref
              .read(sharedPreferencesProvider)
              .getBool(_overdueFirstUseHintKey) ??
          false;
    } catch (error, stackTrace) {
      AppLog.error(
        'inbox',
        'load overdue hint preference failed',
        error,
        stackTrace,
      );
    }
    if (!mounted) return;
    setState(() {
      _overdueHintPreferenceLoaded = true;
      _overdueHintSeen = seen;
    });
    _scheduleOverdueHintIfEligible();
  }

  void _setOverdueHintEligibility(bool eligible) {
    _overdueHintEligible = eligible;
    _scheduleOverdueHintIfEligible();
  }

  void _scheduleOverdueHintIfEligible() {
    if (!_overdueHintPreferenceLoaded ||
        _overdueHintSeen ||
        !_overdueHintEligible ||
        _showOverdueFirstUseHint ||
        _overdueHintCheckScheduled) {
      return;
    }
    _overdueHintCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _overdueHintCheckScheduled = false;
      if (!mounted ||
          !_overdueHintEligible ||
          _overdueHintSeen ||
          _showOverdueFirstUseHint) {
        return;
      }
      setState(() => _showOverdueFirstUseHint = true);
    });
  }

  void _markOverdueHintSeen() {
    if (!_overdueHintSeen || _showOverdueFirstUseHint) {
      setState(() {
        _overdueHintSeen = true;
        _showOverdueFirstUseHint = false;
      });
    }
    unawaited(_persistOverdueHintSeen());
  }

  Future<void> _persistOverdueHintSeen() async {
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setBool(_overdueFirstUseHintKey, true);
    } catch (error, stackTrace) {
      AppLog.error(
        'inbox',
        'save overdue hint preference failed',
        error,
        stackTrace,
      );
    }
  }

  void _enterSelectionMode() {
    if (_selectionMode || _batchBusy) return;
    setState(() {
      _selectedTaskIds.clear();
      _selectionMode = true;
    });
    widget.onSelectionModeChanged?.call(true);
  }

  void _exitSelectionMode() {
    if (!_selectionMode && _selectedTaskIds.isEmpty) return;
    setState(() {
      _selectionMode = false;
      _selectedTaskIds.clear();
    });
    widget.onSelectionModeChanged?.call(false);
  }

  void _changeFilters(VoidCallback updateFilter) {
    final wasSelecting = _selectionMode;
    setState(() {
      _selectedTaskIds.clear();
      _selectionMode = false;
      updateFilter();
    });
    if (wasSelecting) widget.onSelectionModeChanged?.call(false);
  }

  void _toggleTaskSelection(String taskId) {
    if (_batchBusy) return;
    setState(() {
      if (!_selectedTaskIds.add(taskId)) {
        _selectedTaskIds.remove(taskId);
      }
    });
  }

  void _toggleAllTasks(List<Task> pendingTasks) {
    if (_batchBusy) return;
    final taskIds = pendingTasks.map((task) => task.id).toSet();
    final allSelected =
        taskIds.isNotEmpty && taskIds.every(_selectedTaskIds.contains);
    setState(() {
      if (allSelected) {
        _selectedTaskIds.removeAll(taskIds);
      } else {
        _selectedTaskIds.addAll(taskIds);
      }
    });
  }

  void _pruneSelection(Set<String> visiblePendingIds) {
    if (!_selectionMode ||
        _batchBusy ||
        _selectedTaskIds.every(visiblePendingIds.contains) ||
        _selectionPruneScheduled) {
      return;
    }
    _selectionPruneScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _selectionPruneScheduled = false;
      if (!mounted || !_selectionMode || _batchBusy) return;
      final tasks = ref.read(todayTasksProvider).valueOrNull ?? const <Task>[];
      final filteredTasks = filterTasksByCategory(
        tasks,
        _selectedCategoryKey,
      );
      final query = _searchQuery.trim();
      final currentPendingTasks = partitionInboxTasks(
        query.isEmpty ? filteredTasks : searchTasks(filteredTasks, query),
        ref.read(activeNowProvider).value ?? DateTime.now(),
      ).pendingGroups.expand((group) => group.tasks);
      final currentIds = currentPendingTasks.map((task) => task.id).toSet();
      final wasSelecting = _selectionMode;
      setState(() {
        _selectedTaskIds.removeWhere((id) => !currentIds.contains(id));
        if (_selectedTaskIds.isEmpty) _selectionMode = false;
      });
      if (wasSelecting && !_selectionMode) {
        widget.onSelectionModeChanged?.call(false);
      }
    });
  }

  Future<void> _setComplete(Task task, bool isCompleted) async {
    final id = task.id;
    final existing = _completionQueue[id];
    if (existing != null) {
      _queuedCompletionStates[id] = isCompleted;
      return existing;
    }
    final pending = Future<void>(() async {
      var requestedState = isCompleted;
      while (true) {
        final currentTask = ref.read(todayTasksProvider).value?.firstWhere(
                  (item) => item.id == id,
                  orElse: () => task,
                ) ??
            task;
        await ref
            .read(taskActionsProvider.notifier)
            .setComplete(currentTask, requestedState);
        final queuedState = _queuedCompletionStates.remove(id);
        if (queuedState == null || queuedState == requestedState) break;
        requestedState = queuedState;
      }
    });
    _completionQueue[id] = pending;
    try {
      await pending;
    } finally {
      _completionQueue.remove(id);
      _queuedCompletionStates.remove(id);
    }
  }

  void _openPendingDrafts() {
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => const ReviewDraftsPage(),
      ),
    );
  }

  void _handleCompleteTap(Task task, Offset checkboxCenter) {
    final newState = !task.isCompleted;
    AppLog.fireAndReport(
      _setComplete(task, newState),
      module: 'inbox',
      operation: 'toggle task complete failed',
    );
    if (!newState) return;
    final messenger = ScaffoldMessenger.of(context);
    final accessibleNavigation = MediaQuery.accessibleNavigationOf(context);
    _snackBarDismissTimer?.cancel();
    _snackBarDismissTimer = null;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(context.l10n.taskCompletedMessage(task.title)),
        duration: _completionSnackBarDuration,
        persist: accessibleNavigation,
        action: SnackBarAction(
          label: context.l10n.taskUndo,
          onPressed: () {
            _snackBarDismissTimer?.cancel();
            _snackBarDismissTimer = null;
            AppLog.fireAndReport(
              _setComplete(task, false),
              module: 'inbox',
              operation: 'undo task complete failed',
            );
          },
        ),
      ),
    );
    if (accessibleNavigation) {
      _snackBarDismissTimer = Timer(_completionSnackBarDuration, () {
        _snackBarDismissTimer = null;
        messenger.hideCurrentSnackBar();
      });
    }
  }

  Future<void> _handleChecklistItemToggle(
    Task task,
    String itemId,
  ) async {
    try {
      await ref.read(taskActionsProvider.notifier).toggleChecklistItem(
            task: task,
            itemId: itemId,
          );
    } catch (error, stackTrace) {
      AppLog.error('task', 'toggle checklist item failed', error, stackTrace);
      if (mounted) {
        showAppFeedbackSnackBar(context, context.l10n.authUnknownError);
      }
    }
  }

  void _openTask(Task task) {
    Future<void>.delayed(AppMotion.pressMinVisible, () {
      if (!mounted) return;
      Navigator.of(context).push(
        appSecondaryPageRoute(builder: (_) => EditTaskPage(task: task)),
      );
    });
  }

  Future<void> _handleSendToSpace(Task task) =>
      sendTaskToSpace(context: context, ref: ref, task: task);

  Future<void> _handleDeleteTap(Task task) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.editTaskDeleteTitle,
      message: l10n.editTaskDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(taskActionsProvider.notifier).deleteTask(task.id);
  }

  Task? _currentTask(String id) => _taskWithId(
        ref.read(todayTasksProvider).valueOrNull ?? const <Task>[],
        id,
      );

  List<Task> _selectedPendingTasks(List<Task> pendingTasks) => pendingTasks
      .where((task) => _selectedTaskIds.contains(task.id))
      .toList(growable: false);

  void _finishBatch(Set<String> resolvedTaskIds) {
    final wasSelecting = _selectionMode;
    setState(() {
      _batchBusy = false;
      _selectedTaskIds.removeAll(resolvedTaskIds);
      if (_selectedTaskIds.isEmpty) _selectionMode = false;
    });
    if (wasSelecting && !_selectionMode) {
      widget.onSelectionModeChanged?.call(false);
    }
  }

  Future<void> _completeSelectedTasks(List<Task> selectedTasks) async {
    if (_batchBusy || selectedTasks.isEmpty) return;
    setState(() => _batchBusy = true);
    var successCount = 0;
    var failedCount = 0;
    final resolvedTaskIds = <String>{};
    final undoEntries = <TaskCompletionUndoReceipt>[];
    final actions = ref.read(taskActionsProvider.notifier);
    try {
      for (final selectedTask in selectedTasks) {
        final task = _currentTask(selectedTask.id);
        if (task == null || task.isCompleted) {
          resolvedTaskIds.add(selectedTask.id);
          continue;
        }

        TaskCompletionUndoReceipt? receipt;
        try {
          receipt = await actions.completePendingTask(task);
        } catch (error, stackTrace) {
          AppLog.error(
            'inbox',
            'batch complete task failed',
            error,
            stackTrace,
          );
        }
        final currentTask = _currentTask(task.id);
        if (receipt != null) {
          successCount++;
          resolvedTaskIds.add(task.id);
          undoEntries.add(receipt);
        } else if (currentTask == null || currentTask.isCompleted) {
          resolvedTaskIds.add(task.id);
        } else {
          failedCount++;
        }
      }
    } finally {
      if (mounted) _finishBatch(resolvedTaskIds);
    }

    if (!mounted || (successCount == 0 && failedCount == 0)) return;
    final l10n = context.l10n;
    final message = failedCount > 0
        ? l10n.inboxBatchPartial(successCount, failedCount)
        : l10n.inboxBatchCompleteSuccess(successCount);
    final container = ProviderScope.containerOf(context, listen: false);
    showAppFeedbackSnackBar(
      context,
      message,
      duration: const Duration(seconds: 5),
      action: undoEntries.isEmpty
          ? null
          : SnackBarAction(
              label: l10n.taskUndo,
              onPressed: () => unawaited(
                _undoBatchCompletions(container, undoEntries),
              ),
            ),
    );
  }

  Future<void> _undoBatchCompletions(
    ProviderContainer container,
    List<TaskCompletionUndoReceipt> entries,
  ) async {
    if (_batchBusy || entries.isEmpty) return;
    if (mounted) setState(() => _batchBusy = true);
    var restoredCount = 0;
    var failedCount = 0;
    final actions = container.read(taskActionsProvider.notifier);
    try {
      for (final entry in entries) {
        try {
          final result = await actions.undoTaskCompletion(entry);
          if (result.completed) {
            restoredCount++;
          } else {
            failedCount++;
          }
        } catch (error, stackTrace) {
          failedCount++;
          AppLog.error(
            'inbox',
            'undo batch complete failed',
            error,
            stackTrace,
          );
        }
      }
    } finally {
      if (mounted) setState(() => _batchBusy = false);
    }
    if (!mounted || (restoredCount == 0 && failedCount == 0)) return;
    final l10n = context.l10n;
    final message = failedCount == 0
        ? l10n.inboxBatchUndoSuccess(restoredCount)
        : l10n.inboxBatchUndoPartial(restoredCount, failedCount);
    showAppFeedbackSnackBar(context, message);
  }

  Future<void> _rescheduleSelectedTasks(
    List<Task> selectedTasks,
    DateTime now,
  ) async {
    if (_batchBusy || selectedTasks.isEmpty) return;
    setState(() => _batchBusy = true);
    var successCount = 0;
    var failedCount = 0;
    final resolvedTaskIds = <String>{};
    final targetDueAtByTaskId = <String, DateTime>{};
    try {
      final l10n = context.l10n;
      final selectedDate = await showTaskRescheduleDatePicker(
        context: context,
        taskTitle: l10n.inboxSelectedCount(selectedTasks.length),
        dueAt: selectedTasks.first.dueAt,
        now: now,
      );
      if (selectedDate == null || !mounted) return;
      final selectedLocalDate = selectedDate.toLocal();
      for (final selectedTask in selectedTasks) {
        final task = _currentTask(selectedTask.id);
        if (task == null || task.isCompleted) {
          resolvedTaskIds.add(selectedTask.id);
          continue;
        }
        final localDueAt = task.dueAt.toLocal();
        final targetDueAt = DateTime(
          selectedLocalDate.year,
          selectedLocalDate.month,
          selectedLocalDate.day,
          localDueAt.hour,
          localDueAt.minute,
          localDueAt.second,
          localDueAt.millisecond,
          localDueAt.microsecond,
        );
        if (targetDueAt.isAtSameMomentAs(localDueAt)) {
          resolvedTaskIds.add(task.id);
          continue;
        }
        var rescheduled = false;
        try {
          rescheduled = await ref
              .read(taskActionsProvider.notifier)
              .reschedulePendingTask(task, targetDueAt);
        } catch (error, stackTrace) {
          AppLog.error(
            'inbox',
            'batch reschedule task failed',
            error,
            stackTrace,
          );
        }
        final currentTask = _currentTask(task.id);
        if (rescheduled ||
            currentTask?.dueAt.isAtSameMomentAs(targetDueAt) == true) {
          successCount++;
          resolvedTaskIds.add(task.id);
          targetDueAtByTaskId[task.id] = targetDueAt;
        } else if (currentTask == null || currentTask.isCompleted) {
          resolvedTaskIds.add(task.id);
        } else {
          failedCount++;
        }
      }
    } finally {
      if (mounted) _finishBatch(resolvedTaskIds);
    }

    if (!mounted || (successCount == 0 && failedCount == 0)) return;
    final l10n = context.l10n;
    final movedEntries = taskRescheduleUndoEntries(
      originalTasks: selectedTasks,
      targetDueAtByTaskId: targetDueAtByTaskId,
      currentTasks: ref.read(todayTasksProvider).valueOrNull ?? const <Task>[],
    );
    final container = ProviderScope.containerOf(context, listen: false);
    showAppFeedbackSnackBar(
      context,
      failedCount > 0
          ? l10n.inboxBatchPartial(successCount, failedCount)
          : l10n.inboxBatchRescheduleSuccess(successCount),
      duration: const Duration(seconds: 5),
      action: movedEntries.isEmpty
          ? null
          : SnackBarAction(
              label: l10n.taskUndo,
              onPressed: () => unawaited(
                _undoBatchReschedules(container, movedEntries),
              ),
            ),
    );
  }

  Future<void> _undoBatchReschedules(
    ProviderContainer container,
    List<TaskRescheduleUndoEntry> entries,
  ) async {
    final actions = container.read(taskActionsProvider.notifier);
    final result = await undoTaskReschedules(
      entries: entries,
      currentTaskForId: (taskId) => _taskWithId(
        container.read(todayTasksProvider).valueOrNull ?? const <Task>[],
        taskId,
      ),
      rescheduleTask: actions.rescheduleTask,
    );
    if (!mounted) return;
    final l10n = context.l10n;
    final message = result.failedCount == 0
        ? l10n.taskRescheduleUndoSuccess(result.restoredCount)
        : result.restoredCount == 0
            ? l10n.taskRescheduleUndoFailed
            : l10n.taskRescheduleUndoPartial(
                result.restoredCount,
                result.failedCount,
              );
    showAppFeedbackSnackBar(context, message);
  }

  Future<void> _deleteSelectedTasks(List<Task> selectedTasks) async {
    if (_batchBusy || selectedTasks.isEmpty) return;
    setState(() => _batchBusy = true);
    var successCount = 0;
    var failedCount = 0;
    final resolvedTaskIds = <String>{};
    try {
      final l10n = context.l10n;
      final confirmed = await showAppConfirmDialog(
        context: context,
        title: l10n.inboxBatchDeleteConfirmTitle,
        message: l10n.inboxBatchDeleteConfirmMessage(selectedTasks.length),
        destructive: true,
      );
      if (!confirmed || !mounted) return;
      for (final selectedTask in selectedTasks) {
        final task = _currentTask(selectedTask.id);
        if (task == null || task.isCompleted) {
          resolvedTaskIds.add(selectedTask.id);
          continue;
        }
        var deleted = false;
        try {
          deleted = await ref
              .read(taskActionsProvider.notifier)
              .deletePendingTask(task);
        } catch (error, stackTrace) {
          AppLog.error(
            'inbox',
            'batch delete task failed',
            error,
            stackTrace,
          );
        }
        final currentTask = _currentTask(task.id);
        if (deleted) {
          successCount++;
          resolvedTaskIds.add(task.id);
        } else if (currentTask == null || currentTask.isCompleted) {
          resolvedTaskIds.add(task.id);
        } else {
          failedCount++;
        }
      }
    } finally {
      if (mounted) _finishBatch(resolvedTaskIds);
    }

    if (!mounted || (successCount == 0 && failedCount == 0)) return;
    final l10n = context.l10n;
    showAppFeedbackSnackBar(
      context,
      failedCount > 0
          ? l10n.inboxBatchPartial(successCount, failedCount)
          : l10n.inboxBatchDeleteSuccess(successCount),
    );
  }

  @override
  void dispose() {
    _snackBarDismissTimer?.cancel();
    if (_selectionMode) widget.onSelectionModeChanged?.call(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = ref.watch(activeNowProvider).value ?? DateTime.now();
    final categoryAnalyzingTaskIds = ref.watch(taskCategoryAnalysisProvider);
    final baseBuckets = ref.watch(inboxBucketsProvider);
    final normalizedQuery = _searchQuery.trim();
    final hasCategoryFilter =
        _selectedCategoryKey != TaskCategoryPresets.allKey;
    final taskState = ref.watch(todayTasksProvider);
    final hasTaskData = taskState.hasValue;
    final allTasks = taskState.valueOrNull ?? const <Task>[];
    final categoryFilteredTasks =
        filterTasksByCategory(allTasks, _selectedCategoryKey);
    final filteredTasks = normalizedQuery.isEmpty
        ? categoryFilteredTasks
        : searchTasks(categoryFilteredTasks, normalizedQuery);
    final buckets = normalizedQuery.isEmpty && !hasCategoryFilter
        ? baseBuckets
        : partitionInboxTasks(filteredTasks, now);
    final pendingTasks = buckets.pendingGroups
        .expand((group) => group.tasks)
        .toList(growable: false);
    final pendingTaskIds = pendingTasks.map((task) => task.id).toSet();
    _pruneSelection(pendingTaskIds);
    final selectedPendingTasks = _selectedPendingTasks(pendingTasks);
    final selectedTaskIds = selectedPendingTasks.map((task) => task.id).toSet();
    final allPendingTasksSelected = pendingTasks.isNotEmpty &&
        pendingTasks.every((task) => selectedTaskIds.contains(task.id));
    final completed = normalizedQuery.isEmpty && !hasCategoryFilter
        ? buckets.completed
        : _sortedCompletedTasks(buckets.completed);
    final l10n = context.l10n;
    final pendingDraftCount = ref.watch(
      captureDraftsProvider.select((state) => state.drafts.length),
    );
    final emptyMessage = normalizedQuery.isNotEmpty
        ? l10n.inboxSearchEmpty
        : hasCategoryFilter
            ? l10n.inboxCategoryEmpty
            : l10n.inboxTasksEmpty;
    final bottomPadding = MediaQuery.viewPaddingOf(context).bottom +
        AppSpacing.todayCaptureScrollBottom;
    final showTodayOverview = hasTaskData &&
        normalizedQuery.isEmpty &&
        !hasCategoryFilter &&
        !_selectionMode;
    final subtitle = hasTaskData
        ? '${baseBuckets.overduePendingCount} 逾期 · '
            '${baseBuckets.todayPendingCount} 今天 · '
            '${baseBuckets.pendingCount} 待完成'
        : null;
    final showOverdueReview =
        normalizedQuery.isEmpty && buckets.overduePendingCount > 0;
    _setOverdueHintEligibility(showOverdueReview);

    return AppSlidableActionScope(
      child: AppLargeTitlePageScaffold(
        title: '收集箱',
        subtitle: subtitle,
        backgroundColor: AppColors.of(context).surface,
        actions: [
          if (_selectionMode || pendingTasks.isNotEmpty)
            AppPressableSurface(
              onPressed: _batchBusy
                  ? null
                  : _selectionMode
                      ? _exitSelectionMode
                      : _enterSelectionMode,
              tooltip:
                  _selectionMode ? l10n.commonCancel : l10n.inboxSelectTasks,
              semanticLabel:
                  _selectionMode ? l10n.commonCancel : l10n.inboxSelectTasks,
              constraints: const BoxConstraints(minHeight: AppSpacing.xxl),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text(
                _selectionMode ? l10n.commonCancel : l10n.inboxSelectTasks,
                style: AppTypography.bodyMedium.copyWith(
                  color: _batchBusy
                      ? AppColors.of(context).textTertiary
                      : AppColors.of(context).primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          AppInlineHeaderSearch(
            query: _searchQuery,
            hintText: context.l10n.commonSearch,
            tooltip: context.l10n.commonSearch,
            onQueryChanged: (value) {
              if (_batchBusy || value == _searchQuery) return;
              _changeFilters(() => _searchQuery = value);
            },
          ),
        ],
        slivers: [
          if (pendingDraftCount > 0)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.none,
                AppSpacing.sm,
                AppSpacing.none,
                AppSpacing.xs,
              ),
              sliver: SliverToBoxAdapter(
                child: AppActionRow(
                  key: const ValueKey('inbox-pending-capture-drafts'),
                  leading: Icon(
                    AppIcons.description_outlined,
                    color: AppColors.of(context).primary,
                  ),
                  title: l10n.draftsTitle,
                  trailingValue: '$pendingDraftCount',
                  trailing: Icon(
                    AppIcons.chevron_right,
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.pageOptionCard),
                  onTap: _openPendingDrafts,
                ),
              ),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.none,
              AppSpacing.sm,
              AppSpacing.none,
              bottomPadding,
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                if (!hasTaskData)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageHorizontal,
                        AppSpacing.md,
                        AppSpacing.pageHorizontal,
                        AppSpacing.sm,
                      ),
                      child: taskState.hasError
                          ? AppEmptyState(
                              icon: AppIcons.error_outline,
                              message: l10n.inboxTasksLoadError,
                              actionLabel: l10n.inboxTasksRetry,
                              onAction: () =>
                                  ref.invalidate(todayTasksProvider),
                              variant: AppEmptyStateVariant.quiet,
                            )
                          : Semantics(
                              container: true,
                              liveRegion: true,
                              label: l10n.inboxTasksLoading,
                              child: const AppSkeletonTaskList(),
                            ),
                    ),
                  ),
                if (hasTaskData) ...[
                  if (showTodayOverview)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageHorizontal,
                          AppSpacing.xs,
                          AppSpacing.pageHorizontal,
                          AppSpacing.md,
                        ),
                        child: InboxTodayOverviewCard(
                          now: now,
                          completed: baseBuckets.completed,
                          todayPendingCount: baseBuckets.todayPendingCount,
                          overdueCount: baseBuckets.overduePendingCount,
                          onOverdueReview: () {
                            _markOverdueHintSeen();
                            _openOverdueReview(now);
                          },
                        ),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageHorizontal,
                        AppSpacing.none,
                        AppSpacing.pageHorizontal,
                        AppSpacing.sm,
                      ),
                      child: IgnorePointer(
                        ignoring: _batchBusy,
                        child: TaskCategoryFilterChips(
                          selectedKey: _selectedCategoryKey,
                          onChanged: (value) {
                            if (value == _selectedCategoryKey) return;
                            _changeFilters(
                              () => _selectedCategoryKey = value,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  if (_selectionMode)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageHorizontal,
                          AppSpacing.xs,
                          AppSpacing.pageHorizontal,
                          AppSpacing.xs,
                        ),
                        child: _InboxBatchToolbar(
                          selectedCount: selectedPendingTasks.length,
                          allSelected: allPendingTasksSelected,
                          busy: _batchBusy,
                          onToggleAll: () => _toggleAllTasks(pendingTasks),
                          onComplete: () => unawaited(
                              _completeSelectedTasks(selectedPendingTasks)),
                          onReschedule: () => unawaited(
                            _rescheduleSelectedTasks(selectedPendingTasks, now),
                          ),
                          onDelete: () => unawaited(
                              _deleteSelectedTasks(selectedPendingTasks)),
                        ),
                      ),
                    ),
                  if (showOverdueReview &&
                      (!showTodayOverview || _showOverdueFirstUseHint))
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageHorizontal,
                          AppSpacing.xs,
                          AppSpacing.pageHorizontal,
                          AppSpacing.xs,
                        ),
                        child: _InboxOverdueReviewAction(
                          showAction: !showTodayOverview,
                          overdueCount: buckets.overduePendingCount,
                          firstUseHint: _showOverdueFirstUseHint,
                          onDismissHint: _markOverdueHintSeen,
                          onPressed: () {
                            _markOverdueHintSeen();
                            _openOverdueReview(now);
                          },
                        ),
                      ),
                    ),
                  InboxTasksSection(
                    pendingGroups: buckets.pendingGroups,
                    pendingCount: buckets.pendingCount,
                    todayPendingCount: buckets.todayPendingCount,
                    overduePendingCount: buckets.overduePendingCount,
                    completed: completed,
                    now: now,
                    emptyMessage: emptyMessage,
                    onTaskOpen: _openTask,
                    onTaskComplete: _handleCompleteTap,
                    onChecklistItemToggle: _handleChecklistItemToggle,
                    onTaskDelete: _handleDeleteTap,
                    onTaskSendToSpace: _handleSendToSpace,
                    onTaskReschedule: (task) => rescheduleTaskWithPicker(
                      context: context,
                      ref: ref,
                      task: task,
                      now: now,
                    ),
                    categoryAnalyzingTaskIds: categoryAnalyzingTaskIds,
                    horizontalInset: AppSpacing.pageHorizontal,
                    searchQuery: normalizedQuery,
                    selectionMode: _selectionMode,
                    selectedTaskIds: selectedTaskIds,
                    onTaskSelect: _toggleTaskSelection,
                    pendingFooter: normalizedQuery.isEmpty && !hasCategoryFilter
                        ? InboxWeekOverview(
                            tasks: allTasks,
                            now: now,
                            onDateTap: widget.onOpenCalendarDate,
                            onWeeklyReview: () => _openWeeklyReview(now),
                          )
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Task> _sortedCompletedTasks(List<Task> tasks) {
    final sorted = [...tasks];
    sortCompletedTasksByLatestAction(sorted);
    return sorted;
  }

  void _openOverdueReview(DateTime now) {
    showAppBottomSheet<void>(
      context: context,
      builder: (_) => OverdueReviewSheet(
        initialNow: now,
        onTaskTap: _openTask,
        onReschedule: (task, dueAt) =>
            ref.read(taskActionsProvider.notifier).rescheduleTask(task, dueAt),
      ),
    );
  }

  void _openWeeklyReview(DateTime now) {
    showAppBottomSheet<void>(
      context: context,
      builder: (sheetContext) => WeeklyReviewSheet(
        initialNow: now,
        onOpenCalendarDate: widget.onOpenCalendarDate == null
            ? null
            : (date) {
                Navigator.of(sheetContext).pop();
                widget.onOpenCalendarDate!(date);
              },
      ),
    );
  }
}

class _InboxOverdueReviewAction extends StatelessWidget {
  const _InboxOverdueReviewAction({
    required this.showAction,
    required this.overdueCount,
    required this.firstUseHint,
    required this.onDismissHint,
    required this.onPressed,
  });

  /// 今日概览卡片已提供逾期入口时，只保留首次使用提示。
  final bool showAction;
  final int overdueCount;
  final bool firstUseHint;
  final VoidCallback onDismissHint;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showAction)
          AppPressableSurface(
            onPressed: onPressed,
            tooltip: l10n.inboxOverdueReviewTooltip,
            semanticLabel:
                '${l10n.inboxOverdueReviewTooltip}, ${l10n.calendarTaskCount(overdueCount)}',
            customBorder: AppShapes.smoothRect(AppSpacing.sm),
            constraints: const BoxConstraints(minHeight: AppSpacing.xxl),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  AppIcons.warning_amber,
                  size: AppSpacing.md2,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  l10n.inboxOverdueReview,
                  style: AppTypography.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  l10n.calendarTaskCount(overdueCount),
                  style: AppTypography.captionBold.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  AppIcons.chevron_right_rounded,
                  size: AppSpacing.md2,
                  color: colors.textTertiary,
                ),
              ],
            ),
          ),
        if (firstUseHint)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.surfaceSecondary,
                shape: AppShapes.smoothRect(AppRadius.md),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.xs,
                  AppSpacing.xs,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    Icon(
                      AppIcons.info_outline,
                      size: AppSpacing.md2,
                      color: colors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        l10n.inboxOverdueReviewFirstUseHint,
                        style: AppTypography.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    AppIconButton(
                      icon: AppIcons.close,
                      tooltip: l10n.commonClose,
                      semanticLabel: l10n.commonClose,
                      size: AppActionSize.sm,
                      shape: AppIconButtonShape.roundedRect,
                      shadowEnabled: false,
                      onPressed: onDismissHint,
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

class _InboxBatchToolbar extends StatelessWidget {
  const _InboxBatchToolbar({
    required this.selectedCount,
    required this.allSelected,
    required this.busy,
    required this.onToggleAll,
    required this.onComplete,
    required this.onReschedule,
    required this.onDelete,
  });

  final int selectedCount;
  final bool allSelected;
  final bool busy;
  final VoidCallback onToggleAll;
  final VoidCallback onComplete;
  final VoidCallback onReschedule;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.inboxSelectedCount(selectedCount),
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.of(context).textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            AppPressableSurface(
              onPressed: busy ? null : onToggleAll,
              tooltip: allSelected
                  ? l10n.inboxClearTaskSelection
                  : l10n.inboxSelectAllTasks,
              semanticLabel: allSelected
                  ? l10n.inboxClearTaskSelection
                  : l10n.inboxSelectAllTasks,
              constraints: const BoxConstraints(minHeight: AppSpacing.xxl),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              child: Text(
                allSelected
                    ? l10n.inboxClearTaskSelection
                    : l10n.inboxSelectAllTasks,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.of(context).primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.inboxBatchComplete,
                onPressed: busy || selectedCount == 0 ? null : onComplete,
                size: AppActionSize.sm,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppButton(
                label: l10n.inboxBatchReschedule,
                onPressed: busy || selectedCount == 0 ? null : onReschedule,
                variant: AppActionVariant.secondary,
                size: AppActionSize.sm,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: AppButton(
                label: l10n.inboxBatchDelete,
                onPressed: busy || selectedCount == 0 ? null : onDelete,
                variant: AppActionVariant.danger,
                size: AppActionSize.sm,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
