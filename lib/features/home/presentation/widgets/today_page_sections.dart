import 'package:allflow/features/home/presentation/widgets/today_page_cards.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

class TodayTasksSection extends StatelessWidget {
  const TodayTasksSection({
    super.key,
    required this.overdue,
    required this.upcoming,
    required this.completed,
    required this.onAiCaptureTap,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.isTaskTransitioningOut,
  });

  final List<Task> overdue;
  final List<Task> upcoming;
  final List<Task> completed;
  final VoidCallback onAiCaptureTap;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task) onTaskComplete;
  final bool Function(Task task) isTaskTransitioningOut;

  @override
  Widget build(BuildContext context) {
    final showCompactEmptyState = overdue.isEmpty && upcoming.isEmpty;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: TodaySectionHead(
            title: '任务列表',
            trailingWidget: _AiCaptureAction(onTap: onAiCaptureTap),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
        if (showCompactEmptyState) ...[
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: AppSpacing.md,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '暂无逾期和即将到来的任务',
                    style: AppTypography.meta.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          SliverToBoxAdapter(
            child: TodaySectionHead(title: '已逾期', trailing: '${overdue.length}'),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm + AppSpacing.xs)),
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
            SliverToBoxAdapter(
              child: Text(
                '暂无逾期任务',
                style: AppTypography.meta.copyWith(color: AppColors.textTertiary),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
          SliverToBoxAdapter(
            child: TodaySectionHead(title: '即将到来', trailing: '${upcoming.length}'),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm + AppSpacing.xs)),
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
            SliverToBoxAdapter(
              child: Text(
                '暂无即将到来任务',
                style: AppTypography.meta.copyWith(color: AppColors.textTertiary),
              ),
            ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
        SliverToBoxAdapter(
          child: TodaySectionHead(
            title: '已完成',
            trailing: '查看全部 (${completed.length})',
            trailingIcon: Icons.keyboard_arrow_down,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm + AppSpacing.xs)),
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
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm + AppSpacing.xs)),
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
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
      ],
    );
  }
}

class _AiCaptureAction extends StatelessWidget {
  const _AiCaptureAction({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.button),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.auto_awesome_rounded,
              size: AppSpacing.md,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(
              'AI 捕获',
              style: AppTypography.meta.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
