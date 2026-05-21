import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_heatmap_style.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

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
    required this.onTap,
  });

  final DateTime date;
  final String localeTag;
  final int count;
  final int maxCount;
  final bool isDark;
  final bool isInVisibleMonth;
  final bool isSelected;
  final bool isToday;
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
    final duration = AppMotion.duration(context, AppMotion.fast);
    final curve = AppMotion.curve(context, AppMotion.standard);

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${DateFormat.yMMMMd(localeTag).format(date)}, $count',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: AnimatedContainer(
            duration: duration,
            curve: curve,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(
                color: colors.border,
                width: isSelected || isToday ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${date.day}',
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.text,
                    fontWeight: isSelected || isToday
                        ? FontWeight.w700
                        : FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (isInVisibleMonth && count > 0)
                  Text(
                    '$count',
                    style: AppTypography.captionBold.copyWith(
                      color: colors.count,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
