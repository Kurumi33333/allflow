import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/core/theme/app_colors.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key, this.onCaptureTap});

  final VoidCallback? onCaptureTap;

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  bool _showCompleted = true;

  List<Task> get _tasks => ref.watch(todayTasksProvider).value ?? const [];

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
    _setComplete(task, !task.isCompleted);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final buckets = partitionTodayTasks(_tasks, now);
    final displayName = ref.watch(
      settingsProvider.select((value) => value.displayName),
    );
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppPageScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? const [
                            AppColors.darkSurface,
                            AppColors.darkSurface,
                          ]
                        : const [
                            Color(0xFFF8FAFF),
                            AppColors.background,
                          ],
                  ),
                ),
              ),
            ),
          ),
          ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.pageTop,
              AppSpacing.pageHorizontal,
              132,
            ),
            children: [
              TodayPageContent(
                displayName: displayName,
                todayPendingCount: buckets.todayPendingCount,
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
              onPressed: () {
                final onCaptureTap = widget.onCaptureTap;
                if (onCaptureTap != null) {
                  onCaptureTap();
                  return;
                }
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CapturePage()),
                );
              },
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
