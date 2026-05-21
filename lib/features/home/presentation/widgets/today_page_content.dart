import 'dart:async';

import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/today_task_card.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final totalUpcoming = overdue.length + upcoming.length;
    var cardIndex = 0;

    Duration cardDelay() {
      if (cardIndex >= AppMotion.maxStaggerItems) {
        cardIndex++;
        return Duration.zero;
      }
      return Duration(milliseconds: 24 * cardIndex++);
    }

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
                          onImportantTap: () => onTaskImportant(task),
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
                                onImportantTap: () => onTaskImportant(task),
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
            _EntranceFadeSlide(
              delay: Duration.zero,
              child: Text(
                l10n.commonToday,
                style: AppTypography.headlineLarge.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: 6),
            _EntranceFadeSlide(
              delay: const Duration(milliseconds: 24),
              child: Text(
                '$dateStr · $pendingCount 待完成',
                style: AppTypography.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            _EntranceFadeSlide(
              delay: const Duration(milliseconds: 40),
              child: _SharedTaskBanner(
                count: sharedPendingCount,
                onTap: onOpenSpaces,
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            _EntranceFadeSlide(
              delay: const Duration(milliseconds: 64),
              child: AppSectionHeader(
                title: '即将到来',
                count: totalUpcoming,
              ),
            ),
            const SizedBox(height: AppSpacing.blockGap),
            if (totalUpcoming == 0)
              const _EmptyStateHint(text: '好好休息')
            else ...[
              ...overdue.map(
                (task) => TodayTaskCard(
                  key: ValueKey(task.id),
                  task: task,
                  isOverdue: true,
                  entranceDelay: cardDelay(),
                  onTap: () => onTaskOpen(task),
                  onCompleteTap: () => onTaskComplete(task),
                  onImportantTap: () => onTaskImportant(task),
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
                  onImportantTap: () => onTaskImportant(task),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sectionGap),
            if (completed.isNotEmpty) ...[
              _EntranceFadeSlide(
                delay: const Duration(milliseconds: 88),
                child: AppSectionHeader(
                  title: '已完成',
                  count: completed.length,
                  trailing: TextButton(
                    onPressed: onCompletedToggle,
                    child: Text(showCompleted ? '收起' : '展开'),
                  ),
                ),
              ),
              completedSection,
            ],
          ],
        );
  }
}

class _EntranceFadeSlide extends StatefulWidget {
  const _EntranceFadeSlide({
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration delay;

  @override
  State<_EntranceFadeSlide> createState() => _EntranceFadeSlideState();
}

class _EntranceFadeSlideState extends State<_EntranceFadeSlide> {
  Timer? _timer;
  bool _shown = false;
  bool? _reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextReduceMotion = AppMotion.reduced(context);
    if (_reduceMotion == nextReduceMotion) {
      return;
    }
    _reduceMotion = nextReduceMotion;
    if (_reduceMotion == true) {
      _timer?.cancel();
      _shown = true;
      return;
    }
    if (_shown) {
      return;
    }
    _timer?.cancel();
    _timer = Timer(widget.delay, () {
      if (mounted) {
        setState(() => _shown = true);
      }
    });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context) || _shown) {
      return widget.child;
    }
    return AnimatedOpacity(
      duration: AppMotion.taskEnter,
      curve: AppMotion.enter,
      opacity: 0,
      child: AnimatedSlide(
        duration: AppMotion.taskEnter,
        curve: AppMotion.enter,
        offset: const Offset(0, 0.06),
        child: widget.child,
      ),
      onEnd: () {
        if (mounted) {
          setState(() => _shown = true);
        }
      },
    );
  }
}

class _SharedTaskBanner extends StatelessWidget {
  const _SharedTaskBanner({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.bannerBackground,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.bannerBorder),
            boxShadow: AppShadows.cardSoft,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.groups_rounded, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '还有 $count 条共享任务待处理',
                      style: AppTypography.titleMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '来自班级与设计小组的新任务',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyStateHint extends StatelessWidget {
  const _EmptyStateHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Text(
        text,
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}
