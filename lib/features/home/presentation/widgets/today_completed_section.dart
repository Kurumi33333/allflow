import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/shared/widgets/app_fade_visibility.dart';
import 'package:allflow/features/home/presentation/widgets/today_task_card.dart';
import 'package:allflow/models/task.dart';

class TodayCompletedSection extends StatelessWidget {
  const TodayCompletedSection({
    super.key,
    required this.completed,
    required this.showCompleted,
    required this.onToggle,
    required this.onCompleteTap,
    required this.onImportantTap,
    required this.onCardTap,
    required this.completingIds,
    required this.exitingIds,
    required this.enteringIds,
  });

  final List<Task> completed;
  final bool showCompleted;
  final VoidCallback onToggle;
  final void Function(Task task) onCompleteTap;
  final void Function(Task task) onImportantTap;
  final void Function(Task task) onCardTap;
  final Set<String> completingIds;
  final Set<String> exitingIds;
  final Set<String> enteringIds;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;

    return AppFadeVisibility(
      visible: completed.isNotEmpty,
      duration: AppMotion.normal,
      curve: AppMotion.standard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: onToggle,
            child: Row(
              children: [
                Icon(
                  showCompleted
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color:
                      isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.todayCompletedCount(completed.length),
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (showCompleted) ...[
            const SizedBox(height: AppSpacing.blockGap),
            ...completed.map(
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
        ],
      ),
    );
  }
}
