import 'package:allflow/features/home/presentation/widgets/inbox_page_cards.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/task_card.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

class InboxTasksSection extends StatefulWidget {
  const InboxTasksSection({
    super.key,
    required this.pending,
    required this.completed,
    required this.now,
    required this.onTaskOpen,
    required this.onTaskComplete,
  });

  final List<Task> pending;
  final List<Task> completed;
  final DateTime now;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task) onTaskComplete;

  @override
  State<InboxTasksSection> createState() => _InboxTasksSectionState();
}

class _InboxTasksSectionState extends State<InboxTasksSection> {
  bool _showCompleted = true;
  int _visibleCount = 5;
  static const _pageSize = 5;

  bool _isOverdue(Task task) {
    final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);
    final today = DateTime(widget.now.year, widget.now.month, widget.now.day);
    return dueDay.isBefore(today);
  }

  void _toggleCompleted() {
    setState(() {
      _showCompleted = !_showCompleted;
      if (!_showCompleted) {
        _visibleCount = _pageSize;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasMore = widget.completed.length > _visibleCount;
    final visibleCompleted =
        widget.completed.take(_visibleCount).toList();

    return SliverMainAxisGroup(
      slivers: [
        if (widget.pending.isNotEmpty)
          SuperSliverList.builder(
            itemCount: widget.pending.length,
            itemBuilder: (context, index) {
              final task = widget.pending[index];
              return TaskCard.fromTask(
                key: ValueKey('pending_${task.id}'),
                task: task,
                isOverdue: _isOverdue(task),
                onTap: () => widget.onTaskOpen(task),
                onCompleteTap: () => widget.onTaskComplete(task),
              );
            },
          ),
        if (widget.pending.isNotEmpty && widget.completed.isNotEmpty)
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        if (widget.completed.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: InboxSectionHead(
              title: '已完成',
              trailing: _showCompleted ? '收起' : '展开',
              trailingIcon: _showCompleted
                  ? AppIcons.keyboard_arrow_up
                  : AppIcons.keyboard_arrow_down,
              onTrailingTap: _toggleCompleted,
            ),
          ),
          const SliverToBoxAdapter(
              child: SizedBox(height: AppSpacing.sm + AppSpacing.xs)),
          if (_showCompleted)
            SliverToBoxAdapter(
              child: InboxCompletedGroup(
                tasks: visibleCompleted,
                now: widget.now,
                onTap: widget.onTaskOpen,
                onCompleteTap: widget.onTaskComplete,
              ),
            ),
          if (_showCompleted && hasMore)
            SliverToBoxAdapter(
              child: _LoadMoreButton(
                onTap: () => setState(() => _visibleCount += _pageSize),
              ),
            ),
        ],
      ],
    );
  }
}

class InboxSharedSection extends StatelessWidget {
  const InboxSharedSection({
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
          child: InboxSectionHead(
              title: '共享任务', trailing: '${sharedTasks.length}'),
        ),
        const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.sm + AppSpacing.xs)),
        if (sharedTasks.isNotEmpty)
          SuperSliverList.builder(
            itemCount: sharedTasks.length,
            itemBuilder: (context, index) {
              final task = sharedTasks[index];
              return InboxSharedTaskCard(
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

class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Center(
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppSpacing.sm,
              horizontal: AppSpacing.md,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '查看更多',
                  style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  AppIcons.keyboard_arrow_down,
                  size: AppSpacing.md,
                  color: colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
