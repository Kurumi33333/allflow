import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/home/presentation/widgets/today_page_content.dart';
import 'package:allflow/features/home/presentation/widgets/today_task_buckets.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_pill_action_button.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  bool _showCompleted = true;
  final Set<String> _completingIds = {};
  final Set<String> _exitingIds = {};
  final Set<String> _enteringIds = {};
  final Map<String, int> _toggleSeqByTaskId = {};
  final Map<String, bool> _pendingCompleteStateByTaskId = {};

  List<Task> get _tasks => ref.watch(todayTasksProvider).value ?? const [];

  bool _displayedCompleted(Task task) {
    return _pendingCompleteStateByTaskId[task.id] ?? task.isCompleted;
  }

  void _setComplete(Task task, bool isCompleted) {
    final currentTask = ref.read(todayTasksProvider).value?.firstWhere(
              (item) => item.id == task.id,
              orElse: () => task,
            ) ??
        task;
    ref
        .read(taskActionsProvider.notifier)
        .setComplete(currentTask, isCompleted);
  }

  void _handleCompleteTap(Task task) {
    final nextSeq = (_toggleSeqByTaskId[task.id] ?? 0) + 1;
    final desiredCompleted = !_displayedCompleted(task);
    _toggleSeqByTaskId[task.id] = nextSeq;
    _pendingCompleteStateByTaskId[task.id] = desiredCompleted;
    setState(() {
      if (desiredCompleted) {
        _completingIds.add(task.id);
      } else {
        _completingIds.remove(task.id);
      }
      _exitingIds.add(task.id);
      _enteringIds.remove(task.id);
    });
    Future.delayed(AppMotion.checkComplete, () async {
      if (!mounted || _toggleSeqByTaskId[task.id] != nextSeq) return;
      _setComplete(task, desiredCompleted);
      if (!mounted || _toggleSeqByTaskId[task.id] != nextSeq) return;
      setState(() {
        _completingIds.remove(task.id);
        _exitingIds.remove(task.id);
        _enteringIds.add(task.id);
        _pendingCompleteStateByTaskId.remove(task.id);
      });
      Future.delayed(AppMotion.taskEnter, () {
        if (!mounted || _toggleSeqByTaskId[task.id] != nextSeq) return;
        setState(() => _enteringIds.remove(task.id));
      });
    });
  }

  void _toggleImportant(Task task) {
    ref.read(taskActionsProvider.notifier).toggleImportant(task);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = DateFormat('M月d日 EEEE', 'zh_CN').format(now);
    final buckets = partitionTodayTasks(_tasks, now);

    return AppPageScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 140),
            children: [
              TodayPageContent(
                dateStr: dateStr,
                pendingCount: buckets.pendingCount,
                sharedPendingCount:
                    ref.watch(sharedTasksProvider).value?.length ?? 0,
                overdue: buckets.overdue,
                upcoming: buckets.upcoming,
                completed: buckets.completed,
                showCompleted: _showCompleted,
                onCompletedToggle: () =>
                    setState(() => _showCompleted = !_showCompleted),
                onOpenSpaces: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SpacesPage()),
                ),
                onTaskOpen: _openTask,
                onTaskComplete: _handleCompleteTap,
                onTaskImportant: _toggleImportant,
                completingIds: _completingIds,
                exitingIds: _exitingIds,
                enteringIds: _enteringIds,
              ),
            ],
          ),
          Positioned(
            right: 20,
            bottom: AppSpacing.floatingActionBottom,
            child: AppPillActionButton(
              label: '捕获任务',
              icon: const Icon(Icons.add),
              variant: AppPillActionButtonVariant.secondary,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CapturePage()),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openTask(Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EditTaskPage(task: task)),
    );
  }
}
