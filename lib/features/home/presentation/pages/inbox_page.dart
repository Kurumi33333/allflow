import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_cards.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_time_logic.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:motor/motor.dart';

class InboxPage extends ConsumerStatefulWidget {
  const InboxPage({super.key});

  @override
  ConsumerState<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends ConsumerState<InboxPage> {
  int _segment = 0;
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

  void _ignoreSharedTask(SharedTask task) {
    unawaited(ref.read(sharedTasksProvider.notifier).ignoreTask(task.id));
  }

  void _pullSharedTask(SharedTask task) {
    unawaited(ref.read(sharedTasksProvider.notifier).pullTask(task));
  }

  void _openTask(Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EditTaskPage(task: task)),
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
    final buckets = partitionInboxTasks(_tasks, now);
    final pending = buckets.pending;
    final completed = [...buckets.completed];
    sortCompletedTasksByLatestAction(completed);

    final sharedTasks =
        ref.watch(sharedTasksProvider).value ?? const <SharedTask>[];
    final sharedPendingCount = sharedTasks.length;

    final completedToday = completedTodayCount(completed, now);
    final progressTotal = (buckets.overduePendingCount +
            buckets.todayPendingCount +
            completedToday)
        .clamp(1, 99);
    final progressDone = completedToday.clamp(0, 99);
    final progress = (progressDone / progressTotal).clamp(0.0, 1.0);

    final showTodaySegment = _segment == 0;
    final topInset = MediaQuery.paddingOf(context).top +
        kToolbarHeight -
        AppSpacing.todayTopContentOverlap;
    final bottomPadding = MediaQuery.paddingOf(context).bottom +
        AppSpacing.todayCaptureScrollBottom;

    return AppPageScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          MediaQuery.removePadding(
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
                        child: _SpringEntry(
                          delay: const Duration(milliseconds: 28),
                          child: InboxTwoSegmentSwitch(
                            selectedIndex: _segment,
                            sharedBadgeCount: sharedPendingCount,
                            onChanged: (value) =>
                                setState(() => _segment = value),
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: Gap(AppSpacing.sm)),
                      SliverToBoxAdapter(
                        child: _SpringEntry(
                          delay: const Duration(milliseconds: 52),
                          child: InboxProgressPanel(
                            done: progressDone,
                            total: progressTotal,
                            progress: progress,
                            todayPending: buckets.todayPendingCount,
                            sharedPending: sharedPendingCount,
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: Gap(AppSpacing.md)),
                      if (showTodaySegment)
                        InboxTasksSection(
                          pending: pending,
                          completed: completed,
                          now: now,
                          onTaskOpen: _openTask,
                          onTaskComplete: _handleCompleteTap,
                        )
                      else
                        InboxSharedSection(
                          sharedTasks: sharedTasks,
                          onAdd: _pullSharedTask,
                          onIgnore: _ignoreSharedTask,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpringEntry extends StatefulWidget {
  const _SpringEntry({
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration delay;

  @override
  State<_SpringEntry> createState() => _SpringEntryState();
}

class _SpringEntryState extends State<_SpringEntry> {
  bool _visible = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _visible = true;
      return;
    }
    _timer = Timer(widget.delay, () {
      if (!mounted) return;
      setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) return widget.child;
    return SingleMotionBuilder(
      value: _visible ? 1.0 : 0.0,
      from: 0.0,
      motion: const MaterialSpringMotion.expressiveSpatialDefault(),
      builder: (context, value, child) {
        return Opacity(
          opacity: value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 12),
            child: Transform.scale(
              scale: 0.988 + value * 0.012,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
