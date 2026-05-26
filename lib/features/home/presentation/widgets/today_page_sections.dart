import 'package:allflow/features/home/presentation/widgets/today_page_cards.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';

class TodayTasksSection extends StatelessWidget {
  const TodayTasksSection({
    super.key,
    required this.overdue,
    required this.upcoming,
    required this.completed,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.isTaskTransitioningOut,
  });

  final List<Task> overdue;
  final List<Task> upcoming;
  final List<Task> completed;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task) onTaskComplete;
  final bool Function(Task task) isTaskTransitioningOut;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: TodaySectionHead(title: '已逾期', trailing: '${overdue.length}'),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        if (overdue.isNotEmpty)
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final task = overdue[index];
                return TodayUpcomingCard(
                  key: ValueKey('overdue_${task.id}'),
                  task: task,
                  onTap: () => onTaskOpen(task),
                  onCompleteTap: () => onTaskComplete(task),
                  isTransitioningOut: isTaskTransitioningOut(task),
                );
              },
              childCount: overdue.length,
            ),
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
        const SliverToBoxAdapter(child: SizedBox(height: 26)),
        SliverToBoxAdapter(
          child: TodaySectionHead(title: '即将到来', trailing: '${upcoming.length}'),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        if (upcoming.isNotEmpty)
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final task = upcoming[index];
                return TodayUpcomingCard(
                  key: ValueKey('upcoming_${task.id}'),
                  task: task,
                  onTap: () => onTaskOpen(task),
                  onCompleteTap: () => onTaskComplete(task),
                  isTransitioningOut: isTaskTransitioningOut(task),
                );
              },
              childCount: upcoming.length,
            ),
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
        const SliverToBoxAdapter(child: SizedBox(height: 26)),
        SliverToBoxAdapter(
          child: TodaySectionHead(
            title: '已完成',
            trailing: '查看全部 (${completed.length})',
            trailingIcon: Icons.keyboard_arrow_down,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        if (completed.isNotEmpty)
          SliverToBoxAdapter(
            child: TodayCompletedGroup(
              tasks: completed,
              onTap: onTaskOpen,
              onCompleteTap: onTaskComplete,
              isTaskTransitioningOut: isTaskTransitioningOut,
            ),
          ),
      ],
    );
  }
}

class TodaySharedSection extends StatelessWidget {
  const TodaySharedSection({
    super.key,
    required this.sharedTasks,
    required this.onAdd,
    required this.onIgnore,
  });

  final List<SharedTask> sharedTasks;
  final void Function(SharedTask task) onAdd;
  final void Function(SharedTask task) onIgnore;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: TodaySectionHead(title: '共享任务', trailing: '${sharedTasks.length}'),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        if (sharedTasks.isNotEmpty)
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final task = sharedTasks[index];
                return TodaySharedTaskCard(
                  key: ValueKey('shared_${task.id}'),
                  task: task,
                  onAdd: () => onAdd(task),
                  onIgnore: () => onIgnore(task),
                );
              },
              childCount: sharedTasks.length,
            ),
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
      ],
    );
  }
}
