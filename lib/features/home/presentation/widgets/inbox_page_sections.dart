import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_completed_group.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_section_head.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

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
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Text(
              '${widget.pending.length} 个待办 · ${widget.completed.length} 个已完成',
              style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ),
        for (final group in widget.pendingGroups) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text(
                group.label,
                style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                  color: group.bucket == PendingTimeBucket.overdue
                      ? AppColors.error
                      : AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _InboxPendingGroupCard(
              tasks: group.tasks,
              isOverdue: group.bucket == PendingTimeBucket.overdue,
              onTap: widget.onTaskOpen,
              onCompleteTap: widget.onTaskComplete,
            ),
          ),
          const SliverToBoxAdapter(child: Gap(AppSpacing.md)),
        ],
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

class _InboxPendingGroupCard extends StatelessWidget {
  const _InboxPendingGroupCard({
    required this.tasks,
    required this.isOverdue,
    required this.onTap,
    required this.onCompleteTap,
  });

  final List<Task> tasks;
  final bool isOverdue;
  final void Function(Task task) onTap;
  final void Function(Task task) onCompleteTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.borderSubtle.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        children: List.generate(tasks.length, (index) {
          final task = tasks[index];
          final isLast = index == tasks.length - 1;
          return Column(
            children: [
              _InboxPendingRow(
                task: task,
                isOverdue: isOverdue,
                onTap: () => onTap(task),
                onCompleteTap: () => onCompleteTap(task),
              ),
              if (!isLast)
                Divider(
                  height: 1,
                  indent: AppSpacing.xl + AppSpacing.md + AppSpacing.sm,
                  color: AppColors.borderSubtle.withValues(alpha: 0.5),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _InboxPendingRow extends StatelessWidget {
  const _InboxPendingRow({
    required this.task,
    required this.isOverdue,
    required this.onTap,
    required this.onCompleteTap,
  });

  final Task task;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final circleBorderColor =
        isOverdue ? AppColors.error : AppColors.borderStrong;
    final timeLabel =
        isOverdue ? '已逾期 ${formatTimeOnly(task.dueAt)}' : formatTimeOnly(task.dueAt);
    final timeColor = isOverdue ? AppColors.error : AppColors.textTertiary;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md3,
      ),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: '标记为已完成',
            child: SizedBox(
              width: AppSpacing.xl + AppSpacing.md,
              height: AppSpacing.xl + AppSpacing.md,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onCompleteTap,
                child: Center(
                  child: Container(
                    width: AppSpacing.lg,
                    height: AppSpacing.lg,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: circleBorderColor,
                        width: 1.8,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Text(
                task.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (textTheme.bodyMedium ?? AppTypography.bodyMedium)
                    .copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const Gap(AppSpacing.sm),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Row(
              children: [
                Text(
                  timeLabel,
                  style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                    color: timeColor,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  AppIcons.chevron_right_rounded,
                  size: AppSpacing.md + AppSpacing.xs,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
        ],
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
