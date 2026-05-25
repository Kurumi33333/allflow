import 'dart:async';

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_card_motion.dart';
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
    required this.isTaskTransitioningOut,
    required this.cardDelay,
  });

  final List<Task> overdue;
  final List<Task> upcoming;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task) onTaskComplete;
  final bool Function(Task task) isTaskTransitioningOut;
  final Duration Function() cardDelay;

  @override
  Widget build(BuildContext context) {
    final totalUpcoming = overdue.length + upcoming.length;
    final sectionCount = totalUpcoming;
    const showSection = true;

    final sectionBody = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TodayEntranceFadeSlide(
          delay: const Duration(milliseconds: 64),
          child: AppSectionHeader(
            title: '即将到来',
            count: sectionCount,
            prominent: true,
          ),
        ),
        if (sectionCount > 0) ...[
          const SizedBox(height: AppSpacing.blockGap),
          ...overdue.map(
            (task) => TodayTaskCard(
              key: ValueKey(task.id),
              task: task,
              isOverdue: true,
              entranceDelay: cardDelay(),
              isTransitioningOut: isTaskTransitioningOut(task),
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
              isTransitioningOut: isTaskTransitioningOut(task),
              onTap: () => onTaskOpen(task),
              onCompleteTap: () => onTaskComplete(task),
            ),
          ),
        ],
        if (sectionCount == 0)
          const SizedBox(
            height: AppSpacing.blockGap,
          ),
      ],
    );

    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      tween: Tween<double>(end: showSection ? 1.0 : 0.0),
      builder: (context, value, child) {
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: value,
            child: child,
          ),
        );
      },
      child: sectionBody,
    );
  }
}

class TodayCompletedSectionBlock extends StatefulWidget {
  const TodayCompletedSectionBlock({
    super.key,
    required this.completed,
    required this.showCompleted,
    required this.onCompletedToggle,
    required this.onTaskOpen,
    required this.onTaskComplete,
    required this.isTaskTransitioningOut,
    required this.keepSectionAlive,
    required this.cardDelay,
  });

  final List<Task> completed;
  final bool showCompleted;
  final VoidCallback onCompletedToggle;
  final void Function(Task task) onTaskOpen;
  final void Function(Task task) onTaskComplete;
  final bool Function(Task task) isTaskTransitioningOut;
  final bool keepSectionAlive;
  final Duration Function() cardDelay;

  @override
  State<TodayCompletedSectionBlock> createState() =>
      _TodayCompletedSectionBlockState();
}

class _TodayCompletedSectionBlockState extends State<TodayCompletedSectionBlock> {
  Timer? _hideCompletedCardsTimer;
  late bool _renderCompletedCards =
      widget.showCompleted && widget.completed.isNotEmpty;

  @override
  void didUpdateWidget(TodayCompletedSectionBlock oldWidget) {
    super.didUpdateWidget(oldWidget);

    final shouldShowCards = widget.showCompleted && widget.completed.isNotEmpty;
    if (shouldShowCards) {
      _hideCompletedCardsTimer?.cancel();
      _renderCompletedCards = true;
      return;
    }

    if (_renderCompletedCards &&
        (oldWidget.showCompleted || oldWidget.completed.isNotEmpty)) {
      _hideCompletedCardsTimer?.cancel();
      _hideCompletedCardsTimer = Timer(AppTaskCardMotion.transferDuration, () {
        if (mounted) {
          setState(() => _renderCompletedCards = false);
        }
      });
    }
  }

  @override
  void dispose() {
    _hideCompletedCardsTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sectionCount = widget.completed.length;
    final showSection = sectionCount > 0 || widget.keepSectionAlive;
    final isCollapsingCompletedCards = !widget.showCompleted;

    final completedCards = _renderCompletedCards
        ? Column(
            children: [
              const SizedBox(height: AppSpacing.blockGap),
              ...widget.completed.map(
                (task) => TodayTaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  isOverdue: false,
                  entranceDelay: widget.cardDelay(),
                  isTransitioningOut: isCollapsingCompletedCards ||
                      widget.isTaskTransitioningOut(task),
                  onTap: () => widget.onTaskOpen(task),
                  onCompleteTap: () => widget.onTaskComplete(task),
                ),
              ),
            ],
          )
        : const SizedBox.shrink();

    final sectionBody = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TodayEntranceFadeSlide(
          delay: const Duration(milliseconds: 88),
          child: AppSectionHeader(
            title: '已完成',
            count: sectionCount,
            prominent: true,
            trailing: TextButton.icon(
              onPressed: widget.onCompletedToggle,
              icon: Icon(
                widget.showCompleted
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                size: 18,
              ),
              label: Text(widget.showCompleted ? '收起' : '展开'),
              style: TextButton.styleFrom(
                backgroundColor: isDark
                    ? AppColors.darkSurfaceSecondary
                    : AppColors.surfaceSecondary,
                foregroundColor: isDark ? AppColors.darkInfo : AppColors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  side: BorderSide(
                    color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                  ),
                ),
              ),
            ),
          ),
        ),
        IgnorePointer(
          ignoring: !widget.showCompleted,
          child: completedCards,
        ),
        if (sectionCount == 0)
          const SizedBox(
            height: AppSpacing.blockGap,
          ),
      ],
    );

    return TweenAnimationBuilder<double>(
      duration: AppTaskCardMotion.transferDuration,
      curve: Curves.easeOutCubic,
      tween: Tween<double>(end: showSection ? 1.0 : 0.0),
      builder: (context, value, child) {
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: value,
            child: child,
          ),
        );
      },
      child: sectionBody,
    );
  }
}
