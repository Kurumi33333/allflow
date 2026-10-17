import 'package:allflow/core/providers/active_now_provider.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

class WeeklyReviewSheet extends ConsumerWidget {
  const WeeklyReviewSheet({
    super.key,
    required this.initialNow,
    this.onOpenCalendarDate,
  });

  final DateTime initialNow;
  final ValueChanged<DateTime>? onOpenCalendarDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(activeNowProvider).value ?? initialNow;
    final start = _weekStart(now);
    final end = start.add(const Duration(days: 7));
    final tasks = {
      for (final task in ref.watch(todayTasksProvider).value ?? const <Task>[])
        task.id: task,
      for (final task in ref.watch(activityTasksProvider((start, end))).value ??
          const <Task>[])
        task.id: task,
    }.values;
    final completionsByDay = List<int>.filled(7, 0);
    var completedCount = 0;
    var createdCount = 0;
    var overdueCount = 0;

    for (final task in tasks) {
      final completionTime = task.completedAt ?? task.updatedAt;
      if (task.isCompleted && _inRange(completionTime, start, end)) {
        completedCount++;
        final localCompletion = completionTime.toLocal();
        final dayIndex = DateTime(
          localCompletion.year,
          localCompletion.month,
          localCompletion.day,
        ).difference(start).inDays;
        if (dayIndex >= 0 && dayIndex < completionsByDay.length) {
          completionsByDay[dayIndex]++;
        }
      }
      if (_inRange(task.createdAt, start, end)) createdCount++;
      if (!task.isCompleted && task.dueAt.isBefore(now)) overdueCount++;
    }

    final locale = Localizations.localeOf(context).toLanguageTag();
    final endLabel = DateFormat.MMMd(locale).format(end.subtract(
      const Duration(days: 1),
    ));
    final startLabel = DateFormat.MMMd(locale).format(start);
    final colors = AppColors.of(context);
    final hasCompletionHistory = completedCount > 0;

    return AppBottomSheetScaffold(
      height: MediaQuery.sizeOf(context).height *
          (hasCompletionHistory ? 0.6 : 0.46),
      backgroundColor: colors.surface,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '本周回顾',
              style: AppTypography.titleLarge.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '$startLabel — $endLabel',
              style: AppTypography.bodySmall.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _WeeklyMetrics(
              completed: completedCount,
              created: createdCount,
              overdue: overdueCount,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Text(
                  '每天完成',
                  style: AppTypography.titleMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                if (!hasCompletionHistory) ...[
                  const Spacer(),
                  Text(
                    '暂无记录',
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.surfaceRaised,
                shape: AppShapes.smoothRect(InboxPageTokens.groupRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: SizedBox(
                  height: hasCompletionHistory ? 174 : 100,
                  child: _WeeklyCompletionChart(
                    weekStart: start,
                    counts: completionsByDay,
                    locale: locale,
                    hasHistory: hasCompletionHistory,
                    today: now,
                    onDayTap: onOpenCalendarDate,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static DateTime _weekStart(DateTime date) {
    final local = date.toLocal();
    final day = DateTime(local.year, local.month, local.day);
    return day.subtract(Duration(days: day.weekday - DateTime.monday));
  }

  static bool _inRange(DateTime value, DateTime start, DateTime end) {
    final local = value.toLocal();
    return !local.isBefore(start) && local.isBefore(end);
  }
}

class _WeeklyMetrics extends StatelessWidget {
  const _WeeklyMetrics({
    required this.completed,
    required this.created,
    required this.overdue,
  });

  final int completed;
  final int created;
  final int overdue;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final metrics = [
      ('完成', completed, colors.success),
      ('新建', created, colors.primary),
      ('逾期待办', overdue, colors.error),
    ];

    return Row(
      children: [
        for (var index = 0; index < metrics.length; index++) ...[
          if (index > 0) const SizedBox(width: AppSpacing.sm2),
          Expanded(
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: colors.surfaceRaised,
                shape: AppShapes.smoothRect(InboxPageTokens.groupRadius),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${metrics[index].$2}',
                      style: AppTypography.titleLarge.copyWith(
                        color: metrics[index].$3,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      metrics[index].$1,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _WeeklyCompletionChart extends StatelessWidget {
  const _WeeklyCompletionChart({
    required this.weekStart,
    required this.counts,
    required this.locale,
    required this.hasHistory,
    required this.today,
    this.onDayTap,
  });

  final DateTime weekStart;
  final List<int> counts;
  final String locale;
  final bool hasHistory;
  final DateTime today;
  final ValueChanged<DateTime>? onDayTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final maxCount =
        counts.fold<int>(0, (max, count) => count > max ? count : max);

    return Column(
      children: [
        Expanded(
          child: hasHistory
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var index = 0; index < counts.length; index++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          child: Column(
                            children: [
                              SizedBox(
                                height: AppSpacing.lg,
                                child: Text(
                                  counts[index] == 0 ? '' : '${counts[index]}',
                                  style: AppTypography.caption.copyWith(
                                    color: colors.textTertiary,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: FractionallySizedBox(
                                    heightFactor: (counts[index] / maxCount)
                                        .clamp(0.04, 1.0),
                                    widthFactor: 0.62,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: counts[index] == 0
                                            ? colors.surfaceMuted
                                            : colors.primary.withValues(
                                                alpha: 0.78,
                                              ),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                          top: Radius.circular(5),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                )
              : Center(
                  child: Text(
                    '完成任务后，这里会显示每日进度。',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            for (var index = 0; index < counts.length; index++)
              Expanded(
                child: _buildDayButton(context, index, colors),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDayButton(
    BuildContext context,
    int index,
    AppColorsExtension colors,
  ) {
    final date = weekStart.add(Duration(days: index));
    final isToday = _isSameDay(date, today);
    final dateLabel = DateFormat.MMMEd(locale).format(date);

    return AppPressableSurface(
      key: ValueKey(
          'weekly-review-day-${date.toIso8601String().substring(0, 10)}'),
      onPressed: onDayTap == null ? null : () => onDayTap!(date),
      semanticLabel: dateLabel,
      tooltip: onDayTap == null ? null : dateLabel,
      customBorder: AppShapes.smoothRect(AppRadius.sm),
      constraints: const BoxConstraints(
        minHeight: AppActionTokens.iconBtnSizeMd,
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat.E(locale).format(date),
            maxLines: 1,
            style: AppTypography.caption.copyWith(
              color: isToday ? colors.primary : colors.textTertiary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs2),
          SizedBox.square(
            dimension: AppSpacing.lg2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isToday ? colors.primary : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  DateFormat.d(locale).format(date),
                  style: AppTypography.captionBold.copyWith(
                    color: isToday
                        ? Theme.of(context).colorScheme.onPrimary
                        : colors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
