import 'package:allflow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

class CalendarHeatColors {
  const CalendarHeatColors({
    required this.background,
    required this.border,
    required this.text,
    required this.count,
  });

  final Color background;
  final Color border;
  final Color text;
  final Color count;
}

CalendarHeatColors resolveCalendarHeatColors({
  required bool isDark,
  required bool isInVisibleMonth,
  required bool isSelected,
  required bool isToday,
  required int count,
  required int maxCount,
}) {
  if (!isInVisibleMonth) {
    return CalendarHeatColors(
      background: Colors.transparent,
      border: Colors.transparent,
      text: isDark
          ? AppColors.darkTextTertiary.withValues(alpha: 0.58)
          : AppColors.textTertiary.withValues(alpha: 0.72),
      count: Colors.transparent,
    );
  }

  if (isSelected) {
    return CalendarHeatColors(
      background: isDark ? AppColors.darkPrimary : AppColors.primary,
      border: isDark ? AppColors.darkPrimary : AppColors.primaryStrong,
      text: Colors.white,
      count: Colors.white.withValues(alpha: 0.82),
    );
  }

  if (count <= 0) {
    return CalendarHeatColors(
      background:
          isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary,
      border: isToday
          ? (isDark ? AppColors.darkPrimary : AppColors.primary)
          : (isDark ? AppColors.darkBorder : AppColors.borderSubtle),
      text: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
      count: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
    );
  }

  final intensity = resolveCalendarHeatIntensity(count, maxCount);
  final lightAlpha = [0.12, 0.18, 0.26, 0.36][intensity];
  final darkAlpha = [0.18, 0.24, 0.32, 0.42][intensity];
  return CalendarHeatColors(
    background: (isDark ? AppColors.darkPrimary : AppColors.primary)
        .withValues(alpha: isDark ? darkAlpha : lightAlpha),
    border: isToday
        ? (isDark ? AppColors.darkPrimary : AppColors.primaryStrong)
        : Colors.transparent,
    text: isDark ? AppColors.darkTextPrimary : AppColors.primaryStrong,
    count: isDark ? AppColors.darkPrimary : AppColors.primaryStrong,
  );
}

int resolveCalendarHeatIntensity(int count, int maxCount) {
  if (maxCount <= 1) {
    return 3;
  }
  final ratio = count / maxCount;
  if (ratio <= 0.25) {
    return 0;
  }
  if (ratio <= 0.5) {
    return 1;
  }
  if (ratio <= 0.75) {
    return 2;
  }
  return 3;
}
