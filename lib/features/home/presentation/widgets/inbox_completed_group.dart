import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:gap/gap.dart';

class InboxCompletedGroup extends StatelessWidget {
  const InboxCompletedGroup({
    super.key,
    required this.tasks,
    required this.now,
    required this.onTap,
    required this.onCompleteTap,
  });

  final List<Task> tasks;
  final DateTime now;
  final void Function(Task task) onTap;
  final void Function(Task task) onCompleteTap;

  String _dateLabel(Task task) {
    final markTime = task.completedAt ?? task.updatedAt;
    final today = DateTime(now.year, now.month, now.day);
    final taskDay = DateTime(markTime.year, markTime.month, markTime.day);
    final diff = today.difference(taskDay).inDays;
    if (diff == 0) return '今天';
    if (diff == 1) return '昨天';
    return '更早';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final groups = <String, List<Task>>{};
    for (final task in tasks) {
      final label = _dateLabel(task);
      (groups[label] ??= []).add(task);
    }
    final orderedKeys = ['今天', '昨天', '更早'].where(groups.containsKey).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final key in orderedKeys) ...[
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xs,
              bottom: AppSpacing.sm,
              top: AppSpacing.sm,
            ),
            child: Text(
              key,
              style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                color: AppColors.textTertiary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(
                  color: AppColors.borderSubtle.withValues(alpha: 0.7)),
            ),
            child: Column(
              children: List.generate(groups[key]!.length, (index) {
                final task = groups[key]![index];
                final isLast = index == groups[key]!.length - 1;
                return Column(
                  children: [
                    _InboxCompletedItem(
                      task: task,
                      onTap: () => onTap(task),
                      onCompleteTap: () => onCompleteTap(task),
                    ),
                    if (!isLast)
                      Divider(
                        height: 1,
                        color: AppColors.borderSubtle.withValues(alpha: 0.5),
                      ),
                  ],
                );
              }),
            ),
          ),
        ],
      ],
    );
  }
}

class _InboxCompletedItem extends StatelessWidget {
  const _InboxCompletedItem({
    required this.task,
    required this.onTap,
    required this.onCompleteTap,
  });

  final Task task;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    const completedColor = AppColors.taskCompletedFg;
    final doneButtonBg =
        isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceRaised;
    final doneButtonBorder =
        isDark ? AppColors.darkBorderStrong : AppColors.borderStrong;
    final doneIconColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md3,
      ),
      child: Row(
        children: [
          SizedBox(
            width: AppSpacing.xl + AppSpacing.md,
            height: AppSpacing.xl + AppSpacing.md,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onCompleteTap,
              child: Center(
                child: Container(
                  width: AppSpacing.xl,
                  height: AppSpacing.xl,
                  decoration: BoxDecoration(
                    color: doneButtonBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: doneButtonBorder, width: 1.8),
                  ),
                  child: Icon(
                    AppIcons.check_rounded,
                    color: doneIconColor,
                    size: AppSpacing.md3 + AppSpacing.xs,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (textTheme.bodyMedium ?? AppTypography.bodyMedium)
                        .copyWith(
                      color: completedColor,
                      decoration: TextDecoration.lineThrough,
                      decorationColor: completedColor.withValues(alpha: 0.7),
                    ),
                  ),
                ],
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
                  formatTaskSubtitle(task.dueAt),
                  style: (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                    color: completedColor,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const Gap(AppSpacing.xs),
                Icon(
                  AppIcons.chevron_right_rounded,
                  size: AppSpacing.md + AppSpacing.xs,
                  color: completedColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
