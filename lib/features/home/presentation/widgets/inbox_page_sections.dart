import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_completed_group.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_section_head.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

class InboxTasksSection extends StatefulWidget {
  const InboxTasksSection({
    super.key,
    required this.pending,
    required this.completed,
    required this.pendingGroups,
    required this.now,
    required this.onTaskOpen,
    required this.onTaskComplete,
  });

  final List<Task> pending;
  final List<Task> completed;
  final List<PendingTimeGroup> pendingGroups;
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
    final textTheme = Theme.of(context).textTheme;
    final hasMore = widget.completed.length > _visibleCount;
    final visibleCompleted = widget.completed.take(_visibleCount).toList();

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(
              top: AppSpacing.md2,
              bottom: AppSpacing.lg + AppSpacing.sm,
            ),
            child: Text(
              '${widget.pending.length} 个待办 · ${widget.completed.length} 个已完成',
              style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                fontSize: AppTypography.label.fontSize,
                color: AppColors.textHint,
              ),
            ),
          ),
        ),
        for (final group in widget.pendingGroups) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md3),
              child: Text(
                group.label,
                style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                  fontSize: AppTypography.label.fontSize,
                  color: group.bucket == PendingTimeBucket.overdue
                      ? AppColors.error.withValues(alpha: 0.9)
                      : AppColors.textHint,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _InboxPendingGroupCard(
              tasks: group.tasks,
              bucket: group.bucket,
              onTap: widget.onTaskOpen,
              onCompleteTap: widget.onTaskComplete,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        ],
        if (widget.pendingGroups.isNotEmpty && widget.completed.isNotEmpty)
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md3)),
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
              child: SizedBox(height: AppSpacing.md3)),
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

class _InboxPendingGroupCard extends StatelessWidget {
  const _InboxPendingGroupCard({
    required this.tasks,
    required this.bucket,
    required this.onTap,
    required this.onCompleteTap,
  });

  final List<Task> tasks;
  final PendingTimeBucket bucket;
  final void Function(Task task) onTap;
  final void Function(Task task) onCompleteTap;

  @override
  Widget build(BuildContext context) {
    return InboxCard(
      child: InboxCard.separated(
        count: tasks.length,
        dividerIndent: AppSpacing.xl + AppSpacing.sm,
        builder: (index) => _InboxPendingRow(
          task: tasks[index],
          bucket: bucket,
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
    required this.bucket,
    required this.onTap,
    required this.onCompleteTap,
  });

  final Task task;
  final PendingTimeBucket bucket;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;

  @override
  Widget build(BuildContext context) {
    final isOverdue = bucket == PendingTimeBucket.overdue;
    final circleBorderColor =
        isOverdue ? AppColors.error.withValues(alpha: 0.9) : AppColors.borderStrong;

    final timeLabel = switch (bucket) {
      PendingTimeBucket.overdue =>
        '已逾期 · ${formatTaskSubtitle(task.dueAt)}',
      PendingTimeBucket.today => formatTimeOnly(task.dueAt),
      PendingTimeBucket.tomorrow => formatTimeOnly(task.dueAt),
      PendingTimeBucket.later => formatTaskSubtitle(task.dueAt),
    };
    final timeColor = isOverdue
        ? AppColors.error.withValues(alpha: 0.9)
        : AppColors.textTertiary;

    return InboxTaskRow(
      title: task.title,
      timeLabel: timeLabel,
      onTap: onTap,
      onCheckboxTap: onCompleteTap,
      timeColor: timeColor,
      checkbox: Semantics(
        button: true,
        label: '标记为已完成',
        child: SizedBox(
          width: AppSpacing.xl,
          height: AppSpacing.xl,
          child: Center(
            child: Container(
              width: AppSpacing.lg,
              height: AppSpacing.lg,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: circleBorderColor,
                  width: AppSpacing.checkboxStroke,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadMoreButton extends StatelessWidget {
  const _LoadMoreButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Center(
        child: AppButton(
          label: '查看更多',
          onPressed: onTap,
          variant: AppActionVariant.neutral,
          size: AppActionSize.sm,
          trailing: Icon(AppIcons.keyboard_arrow_down),
          expand: false,
        ),
      ),
    );
  }
}
