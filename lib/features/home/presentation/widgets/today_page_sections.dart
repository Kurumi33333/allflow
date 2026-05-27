import 'package:allflow/features/home/presentation/widgets/today_page_cards.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

class TodayTasksSection extends StatefulWidget {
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
  State<TodayTasksSection> createState() => _TodayTasksSectionState();
}

class _TodayTasksSectionState extends State<TodayTasksSection> {
  bool _showCompleted = true;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: TodaySectionHead(title: '已逾期', trailing: '${widget.overdue.length}'),
        ),
        const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.sm + AppSpacing.xs)),
        if (widget.overdue.isNotEmpty)
          SuperSliverList.builder(
            itemCount: widget.overdue.length,
            itemBuilder: (context, index) {
              final task = widget.overdue[index];
              return TodayTaskCard(
                key: ValueKey('overdue_${task.id}'),
                task: task,
                isOverdue: true,
                onTap: () => widget.onTaskOpen(task),
                onCompleteTap: () => widget.onTaskComplete(task),
                isTransitioningOut: widget.isTaskTransitioningOut(task),
              );
            },
          )
        else
          SliverToBoxAdapter(
            child: Text(
              '暂无逾期任务',
              style: AppTypography.meta.copyWith(color: AppColors.textTertiary),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: TodaySectionHead(title: '即将到来', trailing: '${widget.upcoming.length}'),
        ),
        const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.sm + AppSpacing.xs)),
        if (widget.upcoming.isNotEmpty)
          SuperSliverList.builder(
            itemCount: widget.upcoming.length,
            itemBuilder: (context, index) {
              final task = widget.upcoming[index];
              return TodayTaskCard(
                key: ValueKey('upcoming_${task.id}'),
                task: task,
                isOverdue: false,
                onTap: () => widget.onTaskOpen(task),
                onCompleteTap: () => widget.onTaskComplete(task),
                isTransitioningOut: widget.isTaskTransitioningOut(task),
              );
            },
          )
        else
          SliverToBoxAdapter(
            child: Text(
              '暂无即将到来任务',
              style: AppTypography.meta.copyWith(color: AppColors.textTertiary),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: TodaySectionHead(
            title: '已完成',
            trailing: '查看全部 (${widget.completed.length})',
            trailingIcon: _showCompleted
                ? Icons.keyboard_arrow_up
                : Icons.keyboard_arrow_down,
            onTrailingTap: () =>
                setState(() => _showCompleted = !_showCompleted),
          ),
        ),
        const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.sm + AppSpacing.xs)),
        if (_showCompleted && widget.completed.isNotEmpty)
          SliverToBoxAdapter(
            child: TodayCompletedGroup(
              tasks: widget.completed,
              onTap: widget.onTaskOpen,
              onCompleteTap: widget.onTaskComplete,
              isTaskTransitioningOut: widget.isTaskTransitioningOut,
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
          child: TodaySectionHead(
              title: '共享任务', trailing: '${sharedTasks.length}'),
        ),
        const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.sm + AppSpacing.xs)),
        if (sharedTasks.isNotEmpty)
          SuperSliverList.builder(
            itemCount: sharedTasks.length,
            itemBuilder: (context, index) {
              final task = sharedTasks[index];
              return TodaySharedTaskCard(
                key: ValueKey('shared_${task.id}'),
                task: task,
                onAdd: () => onAdd(task),
                onIgnore: () => onIgnore(task),
              );
            },
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
      ],
    );
  }
}
