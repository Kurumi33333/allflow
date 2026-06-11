import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_time_logic.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/features/tasks/utils/task_search.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_inline_header_search.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 把 partition + completed 排序结果缓存到 provider 层。
/// 任务列表不变时 build() 不再重复 O(n log n) 排序分组。
final inboxBucketsProvider = Provider<InboxTaskBuckets>((ref) {
  final tasks = ref.watch(todayTasksProvider).value ?? const <Task>[];
  final raw = partitionInboxTasks(tasks, DateTime.now());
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
  const InboxPage({super.key});

  @override
  ConsumerState<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends ConsumerState<InboxPage> {
  final _completionQueue = <String, Future<void>>{};
  Timer? _snackBarDismissTimer;
  var _searchQuery = '';

  List<Task> get _tasks => ref.watch(todayTasksProvider).value ?? const [];

  Future<void> _setComplete(Task task, bool isCompleted) async {
    final id = task.id;
    if (_completionQueue.containsKey(id)) return;
    final pending = Future<void>(() async {
      final currentTask = ref.read(todayTasksProvider).value?.firstWhere(
                (item) => item.id == id,
                orElse: () => task,
              ) ??
          task;
      await ref
          .read(taskActionsProvider.notifier)
          .setComplete(currentTask, isCompleted);
    });
    _completionQueue[id] = pending;
    try {
      await pending;
    } finally {
      _completionQueue.remove(id);
    }
  }

  void _handleCompleteTap(Task task, Offset checkboxCenter) {
    final newState = !task.isCompleted;
    unawaited(_setComplete(task, newState));
    if (!newState) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(context.l10n.taskCompletedMessage(task.title)),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: context.l10n.taskUndo,
          onPressed: () => unawaited(_setComplete(task, false)),
        ),
      ),
    );
    _snackBarDismissTimer?.cancel();
    _snackBarDismissTimer = Timer(
      const Duration(seconds: 2),
      () => messenger.hideCurrentSnackBar(),
    );
  }

  void _openTask(Task task) {
    Navigator.of(context).push(
      appSecondaryPageRoute(builder: (_) => EditTaskPage(task: task)),
    );
  }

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
    final now = DateTime.now();
    final baseBuckets = ref.watch(inboxBucketsProvider);
    final normalizedQuery = _searchQuery.trim();
    final buckets = normalizedQuery.isEmpty
        ? baseBuckets
        : partitionInboxTasks(searchTasks(_tasks, normalizedQuery), now);
    final completed = normalizedQuery.isEmpty
        ? buckets.completed
        : _sortedCompletedTasks(buckets.completed);
    final emptyMessage = normalizedQuery.isEmpty ? '暂无待办' : '没有找到相关任务';
    final bottomPadding = MediaQuery.paddingOf(context).bottom +
        AppSpacing.todayCaptureScrollBottom;

    return AppPageScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.background,
      // Stack 仅有单 child，且 scaffold 已是渲染边界——直接去掉 Stack 并加
      // RepaintBoundary 隔离滚动重绘，避免溢出到外部装饰层。
      body: AppSlidableActionScope(
        child: RepaintBoundary(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.none,
                    AppPageLayoutTokens.headerActionContentInset(context),
                    AppSpacing.none,
                    bottomPadding,
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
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
                        onTaskDelete: _handleDeleteTap,
                        horizontalInset: AppSpacing.pageHorizontal,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        AppInlineHeaderSearch(
          query: _searchQuery,
          hintText: context.l10n.commonSearch,
          tooltip: context.l10n.commonSearch,
          onQueryChanged: (value) => setState(() => _searchQuery = value),
        ),
      ],
    );
  }

  List<Task> _sortedCompletedTasks(List<Task> tasks) {
    final sorted = [...tasks];
    sortCompletedTasksByLatestAction(sorted);
    return sorted;
  }
}
