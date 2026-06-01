import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_completed_group.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_section_head.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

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
  int _visibleCount = InboxPageTokens.completedPageSize;

  void _toggleCompleted() {
    setState(() {
      _showCompleted = !_showCompleted;
      if (!_showCompleted) {
        _visibleCount = InboxPageTokens.completedPageSize;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasMore = widget.completed.length > _visibleCount;
    final visibleCompleted = widget.completed.take(_visibleCount).toList();

    return SliverMainAxisGroup(
      slivers: [
        if (widget.pending.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _InboxPendingListCard(
              tasks: widget.pending,
              now: widget.now,
              onTap: widget.onTaskOpen,
              onCompleteTap: widget.onTaskComplete,
            ),
          ),
          if (widget.completed.isNotEmpty)
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md3)),
        ],
        if (widget.completed.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _CompletedSectionCard(
              count: widget.completed.length,
              isExpanded: _showCompleted,
              onToggle: _toggleCompleted,
              body: _showCompleted
                  ? InboxCompletedGroup(
                      tasks: visibleCompleted,
                      onTap: widget.onTaskOpen,
                      onCompleteTap: widget.onTaskComplete,
                      useGroupCard: false,
                    )
                  : null,
            ),
          ),
          if (_showCompleted && hasMore)
            SliverToBoxAdapter(
              child: _LoadMoreButton(
                onTap: () => setState(() {
                  _visibleCount += InboxPageTokens.completedLoadMoreStep;
                }),
              ),
            ),
        ],
      ],
    );
  }
}

class _CompletedSectionCard extends StatelessWidget {
  const _CompletedSectionCard({
    required this.count,
    required this.isExpanded,
    required this.onToggle,
    required this.body,
  });

  final int count;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    return InboxCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: InboxSectionHead(
                title: '已完成',
                titleStyle: (Theme.of(context).textTheme.titleLarge ??
                        AppTypography.titleLarge)
                    .copyWith(
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                ),
                trailingWidget: _CompletedSectionToggle(
                  count: count,
                  isExpanded: isExpanded,
                  onTap: onToggle,
                ),
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: AppSpacing.sm),
              body!,
            ],
          ],
        ),
      ),
    );
  }
}

class _InboxPendingListCard extends StatelessWidget {
  const _InboxPendingListCard({
    required this.tasks,
    required this.now,
    required this.onTap,
    required this.onCompleteTap,
  });

  final List<Task> tasks;
  final DateTime now;
  final void Function(Task task) onTap;
  final void Function(Task task) onCompleteTap;

  @override
  Widget build(BuildContext context) {
    return InboxCard(
      child: InboxCard.separated(
        count: tasks.length,
        dividerIndent: AppSpacing.xl + AppSpacing.sm,
        showDivider: false,
        builder: (index) => _InboxPendingRow(
          task: tasks[index],
          now: now,
          onTap: () => onTap(tasks[index]),
          onCompleteTap: () => onCompleteTap(tasks[index]),
        ),
      ),
    );
  }
}

class _InboxPendingRow extends StatelessWidget {
  const _InboxPendingRow({
    required this.task,
    required this.now,
    required this.onTap,
    required this.onCompleteTap,
  });

  final Task task;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;

  @override
  Widget build(BuildContext context) {
    final timeMeta = _buildPendingTimeMeta(task, now);

    return InboxTaskRow(
      title: task.title,
      timeLabel: timeMeta.label,
      onTap: onTap,
      onCheckboxTap: onCompleteTap,
      timeColor: timeMeta.color,
      checkbox: const InboxTaskCheckbox(checked: false),
    );
  }
}

class _CompletedSectionToggle extends StatelessWidget {
  const _CompletedSectionToggle({
    required this.count,
    required this.isExpanded,
    required this.onTap,
  });

  final int count;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel: isExpanded ? '收起已完成任务' : '展开已完成任务',
      clipBehavior: Clip.none,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.none,
        vertical: AppSpacing.none,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$count',
            style:
                (textTheme.titleMedium ?? AppTypography.titleMedium).copyWith(
              color: AppColors.textTertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: AppSpacing.micro),
          Icon(
            isExpanded
                ? AppIcons.keyboard_arrow_up
                : AppIcons.keyboard_arrow_down,
            size: AppSpacing.md2,
            color: AppColors.completedArrow,
          ),
        ],
      ),
    );
  }
}

_PendingTimeMeta _buildPendingTimeMeta(Task task, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  final dueDay = DateTime(task.dueAt.year, task.dueAt.month, task.dueAt.day);

  if (dueDay.isBefore(today)) {
    return _PendingTimeMeta(
      label: '已逾期 · ${formatTaskSubtitle(task.dueAt)}',
      color:
          AppColors.error.withValues(alpha: InboxPageTokens.overdueAccentAlpha),
      isOverdue: true,
    );
  }
  if (dueDay == today || dueDay == tomorrow) {
    return _PendingTimeMeta(
      label: formatTimeOnly(task.dueAt),
      color: AppColors.primary,
      isOverdue: false,
    );
  }
  return _PendingTimeMeta(
    label: formatTaskSubtitle(task.dueAt),
    color: AppColors.primary,
    isOverdue: false,
  );
}

class _PendingTimeMeta {
  const _PendingTimeMeta({
    required this.label,
    required this.color,
    required this.isOverdue,
  });

  final String label;
  final Color color;
  final bool isOverdue;
}

class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Center(
        child: AppPressableSurface(
          onPressed: onTap,
          semanticLabel: '查看更多已完成任务',
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            '查看更多',
            style:
                (textTheme.titleMedium ?? AppTypography.titleMedium).copyWith(
              color: AppColors.completedMeta,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
