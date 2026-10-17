import 'package:allflow/core/theme/app_calendar_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_holiday_label.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heatmap_style.dart';
import 'package:allflow/features/calendar/presentation/providers/calendar_tasks_provider.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lunar/lunar.dart';

class CalendarHeatDayCell extends StatelessWidget {
  const CalendarHeatDayCell({
    super.key,
    required this.date,
    required this.localeTag,
    required this.count,
    required this.maxCount,
    required this.isDark,
    required this.isInVisibleMonth,
    required this.isSelected,
    required this.isToday,
    required this.isExpanded,
    required this.onTap,
    this.holidayLabel,
    this.markers,
  });

  static const taskIndicatorDotKey = Key('calendar-task-indicator-dot');

  final DateTime date;
  final String localeTag;
  final int count;
  final int maxCount;
  final bool isDark;
  final bool isInVisibleMonth;
  final bool isSelected;
  final bool isToday;
  final bool isExpanded;
  final VoidCallback onTap;
  final CalendarHolidayLabel? holidayLabel;
  final CalendarDayTaskMarkers? markers;

  @override
  Widget build(BuildContext context) {
    final themeColors = AppColors.of(context);
    final colors = resolveCalendarHeatColors(
      themeColors: themeColors,
      isDark: isDark,
      isInVisibleMonth: isInVisibleMonth,
      isSelected: isSelected,
      isToday: isToday,
      count: count,
      maxCount: maxCount,
    );
    final hasCount = isInVisibleMonth && (markers?.totalCount ?? count) > 0;
    final showHoliday = isInVisibleMonth && holidayLabel != null;
    final lunarLabel = isInVisibleMonth && !showHoliday
        ? _lunarDateLabel(date, localeTag)
        : null;
    final secondaryLabel = showHoliday ? holidayLabel!.text : lunarLabel;
    final showSecondaryLabel = secondaryLabel != null;
    final secondaryTextColor = isSelected
        ? themeColors.primaryForeground
        : !showHoliday
            ? themeColors.textTertiary
            : switch (holidayLabel?.kind) {
                CalendarHolidayLabelKind.restDay =>
                  isDark ? AppColors.darkError : AppColors.error,
                CalendarHolidayLabelKind.makeUpWorkday =>
                  isDark ? AppColors.darkInfo : AppColors.info,
                _ => isDark ? AppColors.darkHolidayText : AppColors.holidayText,
              };

    return AppPressableSurface(
      onPressed: onTap,
      selected: isSelected,
      semanticLabel: [
        DateFormat.yMMMMd(localeTag).format(date),
        '${markers?.totalCount ?? count} 项任务',
        if (markers != null && markers!.pendingCount > 0)
          '待办 ${markers!.pendingCount} 项',
        if (markers != null && markers!.overdueCount > 0)
          '逾期 ${markers!.overdueCount} 项',
        if (markers != null && markers!.completedCount > 0)
          '已完成 ${markers!.completedCount} 项',
        if (showHoliday) holidayLabel!.text,
        if (lunarLabel != null) '农历 $lunarLabel',
      ].join(', '),
      backgroundColor: colors.background,
      customBorder: const CircleBorder(),
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Transform.translate(
              offset: showSecondaryLabel
                  ? Offset(0, -AppSpacing.xs / 2)
                  : Offset.zero,
              child: Text(
                '${date.day}',
                style: AppTypography.bodySmall.copyWith(
                  color: colors.text,
                  fontWeight:
                      isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
          if (showSecondaryLabel)
            Align(
              alignment: Alignment.bottomCenter,
              child: Text(
                secondaryLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: secondaryTextColor,
                  fontSize: AppCalendarTokens.holidayLabelFontSize,
                  height: AppCalendarTokens.holidayLabelHeight,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          if (hasCount)
            Align(
              alignment: showSecondaryLabel
                  ? Alignment.topRight
                  : Alignment.bottomCenter,
              child: markers == null
                  ? SizedBox.square(
                      key: taskIndicatorDotKey,
                      dimension: AppSpacing.xs,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.count,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : _CalendarTaskMarkers(markers: markers!),
            ),
        ],
      ),
    );
  }
}

// Lunar.fromDate recomputes solar terms on every call; the label depends only
// on the date, so it is memoized across month-grid rebuilds.
final _lunarLabelCache = <int, String>{};
const _lunarLabelCacheLimit = 512;

String? _lunarDateLabel(DateTime date, String localeTag) {
  final languageCode = localeTag.replaceAll('_', '-').split('-').first;
  if (languageCode.toLowerCase() != 'zh') return null;

  final key = date.year * 10000 + date.month * 100 + date.day;
  final cached = _lunarLabelCache[key];
  if (cached != null) return cached;
  if (_lunarLabelCache.length >= _lunarLabelCacheLimit) {
    _lunarLabelCache.clear();
  }
  return _lunarLabelCache[key] = _computeLunarDateLabel(date);
}

String _computeLunarDateLabel(DateTime date) {
  final lunarDate = Lunar.fromDate(date);
  final day = lunarDate.getDayInChinese();
  return day == '初一' ? '${lunarDate.getMonthInChinese()}月' : day;
}

class _CalendarTaskMarkers extends StatelessWidget {
  const _CalendarTaskMarkers({required this.markers});

  final CalendarDayTaskMarkers markers;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final markerColors = [
      if (markers.pendingCount > 0) colors.primary,
      if (markers.overdueCount > 0) colors.error,
      if (markers.completedCount > 0) colors.success,
    ];
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < markerColors.length; index++) ...[
            if (index > 0) const SizedBox(width: AppSpacing.xs),
            SizedBox.square(
              dimension: AppSpacing.xs,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: markerColors[index],
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
