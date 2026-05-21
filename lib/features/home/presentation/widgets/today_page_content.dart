import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/today_entrance_fade_slide.dart';
import 'package:allflow/features/home/presentation/widgets/today_header_block.dart';
import 'package:allflow/features/home/presentation/widgets/today_shared_task_banner.dart';
import 'package:allflow/features/home/presentation/widgets/today_task_sections.dart';
import 'package:allflow/models/task.dart';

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
        TodayHeaderBlock(
          dateStr: dateStr,
          pendingCount: pendingCount,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        TodayEntranceFadeSlide(
          delay: const Duration(milliseconds: 40),
          child: TodaySharedTaskBanner(
            count: sharedPendingCount,
            onTap: onOpenSpaces,
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        TodayUpcomingSection(
          overdue: overdue,
          upcoming: upcoming,
          onTaskOpen: onTaskOpen,
          onTaskComplete: onTaskComplete,
          cardDelay: cardDelay,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        TodayCompletedSectionBlock(
          completed: completed,
          showCompleted: showCompleted,
          onCompletedToggle: onCompletedToggle,
          onTaskOpen: onTaskOpen,
          onTaskComplete: onTaskComplete,
          cardDelay: cardDelay,
        ),
      ],
    );
  }
}
