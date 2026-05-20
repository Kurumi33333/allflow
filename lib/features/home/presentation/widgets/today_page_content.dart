import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/today_completed_section.dart';
import 'package:allflow/features/home/presentation/widgets/today_overview_sections.dart';
import 'package:allflow/features/home/presentation/widgets/today_pending_banner.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppPageHeader(
          title: l10n.commonToday,
          subtitle: '$dateStr · ${l10n.todayPendingCount(pendingCount)}',
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        TodayPendingBanner(
          count: sharedPendingCount,
          onTap: onOpenSpaces,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        TodayOverviewSections(
          overdue: overdue,
          upcoming: upcoming,
          onCardTap: onTaskOpen,
          onCompleteTap: onTaskComplete,
          onImportantTap: onTaskImportant,
          completingIds: completingIds,
          exitingIds: exitingIds,
          enteringIds: enteringIds,
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        TodayCompletedSection(
          completed: completed,
          showCompleted: showCompleted,
          onToggle: onCompletedToggle,
          onCompleteTap: onTaskComplete,
          onImportantTap: onTaskImportant,
          onCardTap: onTaskOpen,
          completingIds: completingIds,
          exitingIds: exitingIds,
          enteringIds: enteringIds,
        ),
      ],
    );
  }
}
