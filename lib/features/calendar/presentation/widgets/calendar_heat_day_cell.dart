import 'package:allflow/core/theme/app_calendar_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heatmap_style.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const _borderWidthToday = 1.0;
const _borderWidthNormal = 0.5;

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
  final String? holidayLabel;

  @override
  Widget build(BuildContext context) {
    final colors = resolveCalendarHeatColors(
      isDark: isDark,
      isInVisibleMonth: isInVisibleMonth,
      isSelected: isSelected,
      isToday: isToday,
      count: count,
      maxCount: maxCount,
    );
    final hasCount = isInVisibleMonth && count > 0;
    final showHoliday =
        isInVisibleMonth && !isSelected && (holidayLabel?.isNotEmpty ?? false);
    final holidayTextColor =
        isDark ? AppColors.darkHolidayText : AppColors.holidayText;

    return AppPressableSurface(
      onPressed: onTap,
      selected: isSelected,
      semanticLabel: '${DateFormat.yMMMMd(localeTag).format(date)}, $count',
      backgroundColor: colors.background,
      customBorder: CircleBorder(
        side: BorderSide(
          color: colors.border,
          width: isSelected
              ? 0
              : (isToday ? _borderWidthToday : _borderWidthNormal),
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Text(
              '${date.day}',
              style: AppTypography.bodySmall.copyWith(
                color: colors.text,
                fontWeight:
                    isSelected || isToday ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
          if (showHoliday)
            Align(
              alignment: Alignment.bottomCenter,
              child: Text(
                holidayLabel!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: holidayTextColor,
                  fontSize: AppCalendarTokens.holidayLabelFontSize,
                  height: AppCalendarTokens.holidayLabelHeight,
                ),
              ),
            ),
          if (hasCount)
            Align(
              alignment:
                  showHoliday ? Alignment.topRight : Alignment.bottomCenter,
              child: SizedBox.square(
                key: taskIndicatorDotKey,
                dimension: AppSpacing.xs,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.count,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            )
        ],
      ),
    );
  }
}
