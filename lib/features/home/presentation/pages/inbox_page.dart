import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/active_now_provider.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_time_logic.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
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

class InboxPage extends ConsumerStatefulWidget {
  const InboxPage({super.key, this.onOpenCalendarDate});

  final ValueChanged<DateTime>? onOpenCalendarDate;

  @override
  ConsumerState<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends ConsumerState<InboxPage> {
  final _completionQueue = <String, Future<void>>{};
  final _queuedCompletionStates = <String, bool>{};
  Timer? _snackBarDismissTimer;
  var _searchQuery = '';
  var _selectedCategoryKey = TaskCategoryPresets.allKey;

  static const _completionSnackBarDuration = Duration(seconds: 3);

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

  @override
  void dispose() {
    _snackBarDismissTimer?.cancel();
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
    final subtitle = hasTaskData
        ? '${baseBuckets.overduePendingCount} 逾期 · '
            '${baseBuckets.todayPendingCount} 今天 · '
            '${baseBuckets.pendingCount} 待完成'
        : null;

    return AppSlidableActionScope(
      child: AppLargeTitlePageScaffold(
        title: '收集箱',
        subtitle: subtitle,
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.background,
        actions: [
          AppInlineHeaderSearch(
            query: _searchQuery,
            hintText: context.l10n.commonSearch,
            tooltip: context.l10n.commonSearch,
            onQueryChanged: (value) => setState(() => _searchQuery = value),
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
                    color: isDark ? AppColors.darkPrimary : AppColors.primary,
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
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageHorizontal,
                        AppSpacing.none,
                        AppSpacing.pageHorizontal,
                        AppSpacing.sm,
                      ),
                      child: TaskCategoryFilterChips(
                        selectedKey: _selectedCategoryKey,
                        onChanged: (value) =>
                            setState(() => _selectedCategoryKey = value),
                      ),
                    ),
                  ),
                  if (normalizedQuery.isEmpty &&
                      buckets.overduePendingCount > 0)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageHorizontal,
                          AppSpacing.xs,
                          AppSpacing.pageHorizontal,
                          AppSpacing.xs,
                        ),
                        child: _InboxOverdueReviewAction(
                          overdueCount: buckets.overduePendingCount,
                          onPressed: () => _openOverdueReview(now),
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
    required this.overdueCount,
    required this.onPressed,
  });

  final int overdueCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    return AppPressableSurface(
      onPressed: onPressed,
      semanticLabel:
          '${l10n.inboxOverdueReview}, ${l10n.calendarTaskCount(overdueCount)}',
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
            color: colors.error,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            l10n.inboxOverdueReview,
            style: AppTypography.caption.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            l10n.calendarTaskCount(overdueCount),
            style: AppTypography.captionBold.copyWith(color: colors.error),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(
            AppIcons.chevron_right_rounded,
            size: AppSpacing.md2,
            color: colors.textTertiary,
          ),
        ],
      ),
    );
  }
}
