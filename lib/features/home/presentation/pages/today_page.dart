import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_task_card_motion.dart';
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
  final Map<String, bool> _pendingCompletionTargets = <String, bool>{};
  final Map<String, bool> _optimisticCompletionTargets = <String, bool>{};

  List<Task> get _tasks => ref.watch(todayTasksProvider).value ?? const [];

  Future<void> _setComplete(Task task, bool isCompleted) async {
    final currentTask = ref.read(todayTasksProvider).value?.firstWhere(
              (item) => item.id == task.id,
              orElse: () => task,
            ) ??
        task;
    await ref
        .read(taskActionsProvider.notifier)
        .setComplete(currentTask, isCompleted);
  }

  void _handleCompleteTap(Task task) {
    unawaited(_runTaskCategoryTransition(task));
  }

  Future<void> _runTaskCategoryTransition(Task task) async {
    final taskId = task.id;
    final targetCompleted = !task.isCompleted;
    if (_pendingCompletionTargets.containsKey(taskId)) {
      return;
    }

    setState(() {
      _pendingCompletionTargets[taskId] = targetCompleted;
    });

    final transitionDelay = AppMotion.duration(
      context,
      AppTaskCardMotion.transferDuration,
      reducedValue: Duration.zero,
    );

    try {
      if (transitionDelay > Duration.zero) {
        await Future<void>.delayed(transitionDelay);
      }
      if (!mounted) return;
      setState(() {
        _optimisticCompletionTargets[taskId] = targetCompleted;
      });
      await _setComplete(task, targetCompleted);
    } finally {
      if (transitionDelay > Duration.zero) {
        await Future<void>.delayed(transitionDelay);
      }
      if (mounted) {
        setState(() {
          _pendingCompletionTargets.remove(taskId);
          _optimisticCompletionTargets.remove(taskId);
        });
      }
    }
  }

  bool _isTaskTransitioningOut(Task task) {
    final targetCompleted = _pendingCompletionTargets[task.id];
    if (targetCompleted == null) {
      return false;
    }
    return task.isCompleted != targetCompleted;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final displayedTasks = _tasks.map((task) {
      final optimisticCompleted = _optimisticCompletionTargets[task.id];
      if (optimisticCompleted == null || optimisticCompleted == task.isCompleted) {
        return task;
      }
      return _taskWithCompleted(task, optimisticCompleted);
    }).toList(growable: false);
    final buckets = partitionTodayTasks(displayedTasks, now);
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
                isTaskTransitioningOut: _isTaskTransitioningOut,
                keepCompletedSectionAlive: _pendingCompletionTargets.values.any(
                  (targetCompleted) => !targetCompleted,
                ),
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

  Task _taskWithCompleted(Task task, bool isCompleted) {
    return Task(
      id: task.id,
      userId: task.userId,
      title: task.title,
      dueAt: task.dueAt,
      courseId: task.courseId,
      courseName: task.courseName,
      isImportant: task.isImportant,
      isCompleted: isCompleted,
      status: isCompleted ? TaskStatus.completed : TaskStatus.pending,
      completedAt: isCompleted ? DateTime.now() : null,
      note: task.note,
      sourceId: task.sourceId,
      sourceText: task.sourceText,
      sharedTaskId: task.sharedTaskId,
      spaceId: task.spaceId,
      deletedAt: task.deletedAt,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    );
  }

}
