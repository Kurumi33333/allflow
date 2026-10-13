import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class InboxWeekOverview extends StatefulWidget {
  const InboxWeekOverview({
    super.key,
    required this.tasks,
    required this.now,
    this.onDateTap,
    this.onWeeklyReview,
  });

  final List<Task> tasks;
  final DateTime now;
  final ValueChanged<DateTime>? onDateTap;
  final VoidCallback? onWeeklyReview;

  @override
  State<InboxWeekOverview> createState() => _InboxWeekOverviewState();
}

class _InboxWeekOverviewState extends State<InboxWeekOverview> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final today = _localDay(widget.now);
    final days = List.generate(
      7,
      (index) => DateTime(today.year, today.month, today.day + index),
      growable: false,
    );
    final counts = List<int>.filled(days.length, 0);
    final dayIndexes = {
      for (var index = 0; index < days.length; index++)
        _dateKey(days[index]): index,
    };

    for (final task in widget.tasks) {
      if (task.isCompleted) continue;
      final index = dayIndexes[_dateKey(_localDay(task.dueAt))];
      if (index != null) counts[index]++;
    }

    final locale = Localizations.localeOf(context).toLanguageTag();
    final totalCount = counts.fold<int>(0, (sum, count) => sum + count);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppPressableSurface(
                key: const ValueKey('inbox-week-overview-toggle'),
                onPressed: () => setState(() => _expanded = !_expanded),
                semanticLabel:
                    '${l10n.inboxWeekPlanTitle}, ${_expanded ? l10n.commonHide : l10n.commonShow}',
                selected: _expanded,
                customBorder: AppShapes.smoothRect(AppRadius.dayCell),
                constraints: const BoxConstraints(
                  minHeight: AppActionTokens.iconBtnSizeMd,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs2,
                ),
                alignment: Alignment.centerLeft,
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        l10n.inboxWeekPlanTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      l10n.calendarTaskCount(totalCount),
                      style: AppTypography.caption.copyWith(
                        color: colors.textTertiary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      _expanded
                          ? AppIcons.keyboard_arrow_up
                          : AppIcons.keyboard_arrow_down,
                      size: AppSpacing.md2,
                      color: colors.textTertiary,
                    ),
                  ],
                ),
              ),
            ),
            if (widget.onWeeklyReview != null)
              AppPressableSurface(
                key: const ValueKey('inbox-week-review-action'),
                onPressed: widget.onWeeklyReview,
                semanticLabel: l10n.inboxWeekReview,
                customBorder: AppShapes.smoothRect(AppRadius.dayCell),
                constraints: const BoxConstraints(
                  minHeight: AppActionTokens.iconBtnSizeMd,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.inboxWeekReview,
                      style: AppTypography.captionBold.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      AppIcons.chevron_right_rounded,
                      size: AppSpacing.md2,
                      color: colors.textTertiary,
                    ),
                  ],
                ),
              ),
          ],
        ),
        AppMotionReveal(
          visible: _expanded,
          preset: AppMotionPreset.spatial,
          child: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Row(
              children: [
                for (var index = 0; index < days.length; index++) ...[
                  if (index > 0) const SizedBox(width: AppSpacing.micro),
                  Expanded(
                    child: _WeekDayButton(
                      day: days[index],
                      count: counts[index],
                      isToday: index == 0,
                      locale: locale,
                      onTap: widget.onDateTap,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  static DateTime _localDay(DateTime value) {
    final local = value.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static int _dateKey(DateTime value) =>
      value.year * 10000 + value.month * 100 + value.day;
}

class _WeekDayButton extends StatelessWidget {
  const _WeekDayButton({
    required this.day,
    required this.count,
    required this.isToday,
    required this.locale,
    required this.onTap,
  });

  final DateTime day;
  final int count;
  final bool isToday;
  final String locale;
  final ValueChanged<DateTime>? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final dayColor = isToday ? colors.primary : colors.textSecondary;
    final countColor = isToday ? colors.primary : colors.textTertiary;
    final semanticLabel = '${DateFormat.yMMMMEEEEd(locale).format(day)}, '
        '${context.l10n.calendarTaskCount(count)}';

    return AppPressableSurface(
      key: ValueKey('inbox-week-day-${day.year}-${day.month}-${day.day}'),
      onPressed: onTap == null ? null : () => onTap!(day),
      semanticLabel: semanticLabel,
      selected: isToday,
      customBorder: AppShapes.smoothRect(AppRadius.dayCell),
      backgroundColor: isToday ? colors.primaryLight : Colors.transparent,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            DateFormat.E(locale).format(day),
            maxLines: 1,
            style: AppTypography.micro.copyWith(color: dayColor),
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            '${day.day}',
            style: AppTypography.titleMedium.copyWith(
              color: isToday ? colors.primary : colors.textPrimary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            key: ValueKey(
              'inbox-week-count-${day.year}-${day.month}-${day.day}',
            ),
            '$count',
            style: AppTypography.micro.copyWith(
              color: countColor,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
