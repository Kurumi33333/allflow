import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/task_card_tokens.dart';
import 'package:flutter/material.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.title,
    required this.timeLabel,
    required this.isCompleted,
    required this.isOverdue,
    required this.onTap,
    required this.onCompleteTap,
    this.margin,
  });

  final String title;
  final String timeLabel;
  final bool isCompleted;
  final bool isOverdue;
  final VoidCallback onTap;
  final VoidCallback onCompleteTap;
  final EdgeInsetsGeometry? margin;

  factory TaskCard.fromTask({
    Key? key,
    required Task task,
    required bool isOverdue,
    required VoidCallback onTap,
    required VoidCallback onCompleteTap,
    EdgeInsetsGeometry? margin,
  }) {
    final timeLabel = isOverdue
        ? '逾期 · ${formatTaskSubtitle(task.dueAt)}'
        : formatTaskSubtitle(task.dueAt);
    return TaskCard(
      key: key,
      title: task.title,
      timeLabel: timeLabel,
      isCompleted: task.isCompleted,
      isOverdue: isOverdue,
      onTap: onTap,
      onCompleteTap: onCompleteTap,
      margin: margin,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final done = isCompleted;
    final overdueVisual = isOverdue && !done;
    final textTheme = Theme.of(context).textTheme;
    final titleColor = done ? AppColors.taskCompletedFg : AppColors.textPrimary;
    final metaColor = done ? AppColors.taskCompletedFg : AppColors.textTertiary;
    final timeColor = done
        ? AppColors.taskCompletedFg
        : (isOverdue ? AppColors.error : AppColors.textTertiary);
    final doneButtonBg =
        isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceRaised;
    final doneButtonBorder =
        isDark ? AppColors.darkBorderStrong : AppColors.borderStrong;
    final doneIconColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Container(
      margin:
          margin ?? const EdgeInsets.only(bottom: TaskCardTokens.marginBottom),
      decoration: BoxDecoration(
        color: overdueVisual ? AppColors.taskOverdueBg : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.card),
        boxShadow: done
            ? null
            : (overdueVisual
                ? AppShadows.surfaceCard(isDark)
                : AppShadows.taskPendingFocusFor(isDark)),
        border: overdueVisual
            ? null
            : Border.all(
                color: AppColors.borderSubtle.withValues(alpha: 0.7),
              ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: TaskCardTokens.paddingHorizontal,
          vertical: TaskCardTokens.paddingVertical,
        ),
        child: Row(
          children: [
            Semantics(
              button: true,
              label: done ? '标记为未完成' : '标记为已完成',
              child: SizedBox(
                width: TaskCardTokens.buttonTouchTarget,
                height: TaskCardTokens.buttonTouchTarget,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onCompleteTap,
                  child: Center(
                    child: Container(
                      width: TaskCardTokens.buttonSize,
                      height: TaskCardTokens.buttonSize,
                      decoration: BoxDecoration(
                        color: done ? doneButtonBg : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: done ? doneButtonBorder : AppColors.border,
                          width: done
                              ? TaskCardTokens.buttonDoneBorderWidth
                              : TaskCardTokens.buttonBorderWidth,
                        ),
                      ),
                      child: done
                          ? Icon(
                              AppIcons.check_rounded,
                              color: doneIconColor,
                              size: TaskCardTokens.buttonIconSize,
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: TaskCardTokens.titleSpacing),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.bodyMedium ?? AppTypography.bodyMedium)
                          .copyWith(
                        color: titleColor,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: titleColor.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: TaskCardTokens.titleSpacing),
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
                  const SizedBox(width: TaskCardTokens.chevronSpacing),
                  Icon(
                    AppIcons.chevron_right_rounded,
                    size: TaskCardTokens.chevronSize,
                    color: metaColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
