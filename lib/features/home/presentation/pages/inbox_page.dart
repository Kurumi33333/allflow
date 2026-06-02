import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_time_logic.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_search_dialog.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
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

  List<Task> get _tasks => ref.watch(todayTasksProvider).value ?? const [];

  Future<void> _setComplete(Task task, bool isCompleted) async {
    final id = task.id;
    final previous = _completionQueue[id] ?? Future.value();
    _completionQueue[id] = previous.then((_) async {
      final currentTask = ref.read(todayTasksProvider).value?.firstWhere(
                (item) => item.id == id,
                orElse: () => task,
              ) ??
          task;
      await ref
          .read(taskActionsProvider.notifier)
          .setComplete(currentTask, isCompleted);
    });
    try {
      await _completionQueue[id];
    } finally {
      _completionQueue.remove(id);
    }
  }

  void _handleCompleteTap(Task task) {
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
      MaterialPageRoute(builder: (_) => EditTaskPage(task: task)),
    );
  }

  void _showSearch() {
    unawaited(
      showInboxSearchDialog(
        context: context,
        tasks: _tasks,
        onTaskSelected: _openTask,
      ),
    );
  }

  @override
  void dispose() {
    _snackBarDismissTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final buckets = ref.watch(inboxBucketsProvider);
    final pending = buckets.pending;
    final completed = buckets.completed;

    final topInset = MediaQuery.paddingOf(context).top +
        kToolbarHeight -
        AppSpacing.todayTopContentOverlap;
    final bottomPadding = MediaQuery.paddingOf(context).bottom +
        AppSpacing.todayCaptureScrollBottom;

    return AppPageScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      backgroundColor: AppColors.background,
      // Stack 仅有单 child，且 scaffold 已是渲染边界——直接去掉 Stack 并加
      // RepaintBoundary 隔离滚动重绘，避免溢出到外部装饰层。
      body: RepaintBoundary(
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  topInset,
                  AppSpacing.pageHorizontal,
                  bottomPadding,
                ),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: AppHeaderRoundIconAction(
                          icon: AppIcons.search_outlined,
                          tooltip: context.l10n.commonSearch,
                          onPressed: _showSearch,
                        ),
                      ),
                    ),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSpacing.md),
                    ),
                    InboxTasksSection(
                      pending: pending,
                      completed: completed,
                      now: now,
                      onTaskOpen: _openTask,
                      onTaskComplete: _handleCompleteTap,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
