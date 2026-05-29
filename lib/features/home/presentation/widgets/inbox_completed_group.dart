import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';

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
            padding: EdgeInsets.only(
              left: AppSpacing.xs,
              bottom: AppSpacing.sm,
              top: key == orderedKeys.first ? 0 : AppSpacing.md,
            ),
            child: Text(
              key,
              style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                fontSize: AppTypography.bodySmall.fontSize,
                color: AppColors.textHint.withValues(alpha: 0.85),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          InboxCard(
            child: InboxCard.separated(
              count: groups[key]!.length,
              builder: (index) {
                final task = groups[key]![index];
                return InboxTaskRow(
                  title: task.title,
                  timeLabel: formatTaskSubtitle(task.dueAt),
                  onTap: () => onTap(task),
                  onCheckboxTap: () => onCompleteTap(task),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.md3,
                  ),
                  titleStyle: (textTheme.bodyMedium ?? AppTypography.bodyMedium)
                      .copyWith(
                    color: AppColors.completedText,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppColors.completedText.withValues(alpha: 0.7),
                  ),
                  timeColor: AppColors.completedMeta,
                  chevronColor: AppColors.completedArrow,
                  checkbox: SizedBox(
                    width: AppSpacing.xl,
                    height: AppSpacing.xl,
                    child: Center(
                      child: Container(
                        width: AppSpacing.xl,
                        height: AppSpacing.xl,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.borderStrong,
                            width: AppSpacing.checkboxStroke,
                          ),
                        ),
                        child: Icon(
                          AppIcons.check_rounded,
                          color: AppColors.completedIcon,
                          size: AppSpacing.md3 + AppSpacing.xs,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
