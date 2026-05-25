import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/today_dashboard_card.dart';
import 'package:allflow/features/home/presentation/widgets/today_entrance_fade_slide.dart';
import 'package:allflow/features/home/presentation/widgets/today_task_sections.dart';
import 'package:allflow/models/task.dart';

class TodayPageContent extends StatelessWidget {
  const TodayPageContent({
    super.key,
    required this.displayName,
    required this.todayPendingCount,
    required this.sharedPendingCount,
    required this.overdue,
    required this.upcoming,
    required this.completed,
    required this.showCompleted,
    required this.onCompletedToggle,
    required this.onOpenSpaces,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.isTaskTransitioningOut,
    required this.keepCompletedSectionAlive,
  });

  final String displayName;
  final int todayPendingCount;
  final int sharedPendingCount;
  final List<Task> overdue;
  final List<Task> upcoming;
  final List<Task> completed;
  final bool showCompleted;
  final VoidCallback onCompletedToggle;
  final VoidCallback onOpenSpaces;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task) onTaskComplete;
  final bool Function(Task task) isTaskTransitioningOut;
  final bool keepCompletedSectionAlive;

  @override
  Widget build(BuildContext context) {
    var cardIndex = 0;

    Duration cardDelay() {
      if (cardIndex >= AppMotion.maxStaggerItems) {
        cardIndex++;
        return Duration.zero;
      }
      return Duration(milliseconds: 24 * cardIndex++);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TodayEntranceFadeSlide(
          delay: Duration.zero,
          child: TodayDashboardCard(
            displayName: displayName,
            todayPendingCount: todayPendingCount,
            sharedCount: sharedPendingCount,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        TodayUpcomingSection(
          overdue: overdue,
          upcoming: upcoming,
          onTaskOpen: onTaskOpen,
          onTaskComplete: onTaskComplete,
          isTaskTransitioningOut: isTaskTransitioningOut,
          cardDelay: cardDelay,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        TodayCompletedSectionBlock(
          completed: completed,
          showCompleted: showCompleted,
          onCompletedToggle: onCompletedToggle,
          onTaskOpen: onTaskOpen,
          onTaskComplete: onTaskComplete,
          isTaskTransitioningOut: isTaskTransitioningOut,
          keepSectionAlive: keepCompletedSectionAlive,
          cardDelay: cardDelay,
        ),
      ],
    );
  }
}
