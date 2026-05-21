import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/today_task_card.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';

class TodayPageContent extends StatelessWidget {
  const TodayPageContent({
    super.key,
    required this.dateStr,
    required this.pendingCount,
    required this.sharedPendingCount,
    required this.overdue,
    required this.upcoming,
    required this.completed,
    required this.showCompleted,
    required this.onCompletedToggle,
    required this.onOpenSpaces,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.onTaskImportant,
    required this.completingIds,
    required this.exitingIds,
    required this.enteringIds,
  });

  final String dateStr;
  final int pendingCount;
  final int sharedPendingCount;
  final List<Task> overdue;
  final List<Task> upcoming;
  final List<Task> completed;
  final bool showCompleted;
  final VoidCallback onCompletedToggle;
  final VoidCallback onOpenSpaces;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task) onTaskComplete;
  final void Function(Task task) onTaskImportant;
  final Set<String> completingIds;
  final Set<String> exitingIds;
  final Set<String> enteringIds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final totalUpcoming = overdue.length + upcoming.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.commonToday,
          style: AppTypography.headlineLarge.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '$dateStr · $pendingCount 待完成',
          style: AppTypography.bodyLarge.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        _SharedTaskBanner(
          count: sharedPendingCount,
          onTap: onOpenSpaces,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        AppSectionHeader(
          title: '即将到来',
          count: totalUpcoming,
        ),
        const SizedBox(height: AppSpacing.blockGap),
        if (totalUpcoming == 0)
          const _EmptyStateHint(text: '好好休息')
        else ...[
          _AnimatedTaskList(
            key: const ValueKey('today-overdue-list'),
            tasks: overdue,
            itemBuilder: (task) => TodayTaskCard(
              key: ValueKey(task.id),
              task: task,
              isOverdue: true,
              onTap: () => onTaskOpen(task),
              onCompleteTap: () => onTaskComplete(task),
              onImportantTap: () => onTaskImportant(task),
              isCompleting: completingIds.contains(task.id),
              isExiting: exitingIds.contains(task.id),
              isEntering: enteringIds.contains(task.id),
            ),
          ),
          _AnimatedTaskList(
            key: const ValueKey('today-upcoming-list'),
            tasks: upcoming,
            itemBuilder: (task) => TodayTaskCard(
              key: ValueKey(task.id),
              task: task,
              isOverdue: false,
              onTap: () => onTaskOpen(task),
              onCompleteTap: () => onTaskComplete(task),
              onImportantTap: () => onTaskImportant(task),
              isCompleting: completingIds.contains(task.id),
              isExiting: exitingIds.contains(task.id),
              isEntering: enteringIds.contains(task.id),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sectionGap),
        if (completed.isNotEmpty) ...[
          AppSectionHeader(
            title: '已完成',
            count: completed.length,
            trailing: TextButton(
              onPressed: onCompletedToggle,
              child: Text(showCompleted ? '收起' : '展开'),
            ),
          ),
          if (showCompleted) ...[
            const SizedBox(height: AppSpacing.blockGap),
            _AnimatedTaskList(
              key: const ValueKey('today-completed-list'),
              tasks: completed,
              itemBuilder: (task) => TodayTaskCard(
                key: ValueKey(task.id),
                task: task,
                isOverdue: false,
                onTap: () => onTaskOpen(task),
                onCompleteTap: () => onTaskComplete(task),
                onImportantTap: () => onTaskImportant(task),
                isCompleting: completingIds.contains(task.id),
                isExiting: exitingIds.contains(task.id),
                isEntering: enteringIds.contains(task.id),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _AnimatedTaskList extends StatelessWidget {
  const _AnimatedTaskList({
    super.key,
    required this.tasks,
    required this.itemBuilder,
  });

  final List<Task> tasks;
  final Widget Function(Task task) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.normal,
      curve: AppMotion.standard,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.hardEdge,
      child: Column(
        key: ValueKey(tasks.map((task) => task.id).join('|')),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: tasks.map(itemBuilder).toList(),
      ),
    );
  }
}

class _SharedTaskBanner extends StatelessWidget {
  const _SharedTaskBanner({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.bannerBackground,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.bannerBorder),
            boxShadow: AppShadows.cardSoft,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.groups_rounded, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '还有 $count 条共享任务待处理',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '来自班级与设计小组的新任务',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyStateHint extends StatelessWidget {
  const _EmptyStateHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Text(
        text,
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
