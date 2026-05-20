import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:allflow/features/home/presentation/widgets/today_task_card.dart';
import 'package:allflow/models/task.dart';

class TodayOverviewSections extends StatelessWidget {
  const TodayOverviewSections({
    super.key,
    required this.overdue,
    required this.upcoming,
    required this.onCardTap,
    required this.onCompleteTap,
    required this.onImportantTap,
    required this.completingIds,
    required this.exitingIds,
    required this.enteringIds,
  });

  final List<Task> overdue;
  final List<Task> upcoming;
  final void Function(Task task) onCardTap;
  final void Function(Task task) onCompleteTap;
  final void Function(Task task) onImportantTap;
  final Set<String> completingIds;
  final Set<String> exitingIds;
  final Set<String> enteringIds;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (overdue.isNotEmpty) ...[
          AppSectionHeader(
            title: l10n.todayOverdue,
            trailing: _countBadge(context, overdue.length),
          ),
          const SizedBox(height: AppSpacing.blockGap),
          ...overdue.map(
            (task) => TodayTaskCard(
              task: task,
              isOverdue: true,
              onTap: () => onCardTap(task),
              onCompleteTap: () => onCompleteTap(task),
              onImportantTap: () => onImportantTap(task),
              isCompleting: completingIds.contains(task.id),
              isExiting: exitingIds.contains(task.id),
              isEntering: enteringIds.contains(task.id),
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
        ],
        AppSectionHeader(
          title: l10n.todayUpcoming,
          trailing: _countBadge(context, upcoming.length),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        if (upcoming.isEmpty)
          const _EmptyUpcoming()
        else
          ...upcoming.map(
            (task) => TodayTaskCard(
              task: task,
              isOverdue: false,
              onTap: () => onCardTap(task),
              onCompleteTap: () => onCompleteTap(task),
              onImportantTap: () => onImportantTap(task),
              isCompleting: completingIds.contains(task.id),
              isExiting: exitingIds.contains(task.id),
              isEntering: enteringIds.contains(task.id),
            ),
          ),
      ],
    );
  }

  Widget _countBadge(BuildContext context, int count) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$count',
        style: AppTypography.captionBold.copyWith(
          color: isDark ? Colors.white : Colors.black,
        ),
      ),
    );
  }
}

class _EmptyUpcoming extends StatelessWidget {
  const _EmptyUpcoming();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Center(
        child: Text(
          '好好休息',
          style: AppTypography.bodyMedium.copyWith(
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ),
      ),
    );
  }
}
