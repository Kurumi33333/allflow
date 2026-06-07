import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heatmap_style.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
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

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${DateFormat.yMMMMd(localeTag).format(date)}, $count',
      child: Material(
        color: Colors.transparent,
        child: AppPressMotion(
          enabled: true,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: ShapeDecoration(
                color: colors.background,
                shape: AppShapes.smoothRect(
                  AppRadius.dayCell,
                  side: BorderSide(
                    color: colors.border,
                    width: isSelected
                        ? 0
                        : (isToday ? _borderWidthToday : _borderWidthNormal),
                  ),
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      '${date.day}',
                      style: AppTypography.bodySmall.copyWith(
                        color: colors.text,
                        fontWeight: isSelected || isToday
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (hasCount)
                    Align(
                      alignment: Alignment.bottomCenter,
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
            ),
          ),
        ),
      ),
    );
  }
}
