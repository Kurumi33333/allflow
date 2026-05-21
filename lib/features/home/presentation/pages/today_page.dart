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
import 'package:allflow/shared/widgets/app_fade_visibility.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_pill_action_button.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  bool _showCompleted = true;
  bool _hasShownEntrance = false;

  List<Task> get _tasks => ref.watch(todayTasksProvider).value ?? const [];

  void _setComplete(Task task, bool isCompleted) {
    final currentTask = ref.read(todayTasksProvider).value?.firstWhere(
              (item) => item.id == task.id,
              orElse: () => task,
            ) ??
        task;
    ref.read(taskActionsProvider.notifier).setComplete(currentTask, isCompleted);
  }

  void _handleCompleteTap(Task task) {
    _setComplete(task, !task.isCompleted);
  }

  void _toggleImportant(Task task) {
    ref.read(taskActionsProvider.notifier).toggleImportant(task);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _hasShownEntrance = true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = DateFormat('M月d日 EEEE', 'zh_CN').format(now);
    final buckets = partitionTodayTasks(_tasks, now);

    final showEntrance = !_hasShownEntrance && !AppMotion.reduced(context, itemCount: _tasks.length);

    return AppPageScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      body: Stack(
        children: [
          AppFadeVisibility(
            visible: !showEntrance,
            duration: AppMotion.taskEnter,
            child: ListView(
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
                ),
              ],
            ),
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
