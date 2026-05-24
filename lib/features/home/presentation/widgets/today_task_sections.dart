import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/today_entrance_fade_slide.dart';
import 'package:allflow/features/home/presentation/widgets/today_task_card.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:flutter/material.dart';

class TodayUpcomingSection extends StatelessWidget {
  const TodayUpcomingSection({
    super.key,
    required this.overdue,
    required this.upcoming,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.cardDelay,
  });

  final List<Task> overdue;
  final List<Task> upcoming;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task) onTaskComplete;
  final Duration Function() cardDelay;

  @override
  Widget build(BuildContext context) {
    final totalUpcoming = overdue.length + upcoming.length;
    if (totalUpcoming == 0) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TodayEntranceFadeSlide(
          delay: const Duration(milliseconds: 64),
          child: AppSectionHeader(
            title: '即将到来',
            count: totalUpcoming,
            prominent: true,
          ),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        ...overdue.map(
          (task) => TodayTaskCard(
            key: ValueKey(task.id),
            task: task,
            isOverdue: true,
            entranceDelay: cardDelay(),
            onTap: () => onTaskOpen(task),
            onCompleteTap: () => onTaskComplete(task),
          ),
        ),
        ...upcoming.map(
          (task) => TodayTaskCard(
            key: ValueKey(task.id),
            task: task,
            isOverdue: false,
            entranceDelay: cardDelay(),
            onTap: () => onTaskOpen(task),
            onCompleteTap: () => onTaskComplete(task),
          ),
        ),
      ],
    );
  }
}

class TodayCompletedSectionBlock extends StatelessWidget {
  const TodayCompletedSectionBlock({
    super.key,
    required this.completed,
    required this.showCompleted,
    required this.onCompletedToggle,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.cardDelay,
  });

  final List<Task> completed;
  final bool showCompleted;
  final VoidCallback onCompletedToggle;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task) onTaskComplete;
  final Duration Function() cardDelay;

  @override
  Widget build(BuildContext context) {
    if (completed.isEmpty) {
      return const SizedBox.shrink();
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final completedSection = AppMotion.reduced(context)
        ? (showCompleted
            ? Column(
                children: [
                  const SizedBox(height: AppSpacing.blockGap),
                  ...completed.map(
                    (task) => TodayTaskCard(
                      key: ValueKey(task.id),
                      task: task,
                      isOverdue: false,
                      onTap: () => onTaskOpen(task),
                      onCompleteTap: () => onTaskComplete(task),
                    ),
                  ),
                ],
              )
            : const SizedBox.shrink())
        : AnimatedSize(
            duration: AppMotion.sectionExpand,
            curve: AppMotion.standard,
            alignment: Alignment.topCenter,
            child: ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: showCompleted ? 1 : 0,
                child: AnimatedOpacity(
                  duration: AppMotion.fast,
                  curve: AppMotion.standard,
                  opacity: showCompleted ? 1 : 0,
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.blockGap),
                    child: Column(
                      children: [
                        ...completed.map(
                          (task) => TodayTaskCard(
                            key: ValueKey(task.id),
                            task: task,
                            isOverdue: false,
                            entranceDelay: cardDelay(),
                            onTap: () => onTaskOpen(task),
                            onCompleteTap: () => onTaskComplete(task),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TodayEntranceFadeSlide(
          delay: const Duration(milliseconds: 88),
          child: AppSectionHeader(
            title: '已完成',
            count: completed.length,
            prominent: true,
            trailing: TextButton.icon(
              onPressed: onCompletedToggle,
              icon: Icon(
                showCompleted
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                size: 18,
              ),
              label: Text(showCompleted ? '收起' : '展开'),
              style: TextButton.styleFrom(
                backgroundColor: isDark
                    ? AppColors.darkSurfaceSecondary
                    : AppColors.surfaceSecondary,
                foregroundColor:
                    isDark ? AppColors.darkInfo : AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  side: BorderSide(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.borderSubtle,
                  ),
                ),
              ),
            ),
          ),
        ),
        completedSection,
      ],
    );
  }
}
