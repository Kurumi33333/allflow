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

// Heatmap intensity alpha levels — index 0..3 maps to low→high task density.
const _lightHeatAlphas = [0.08, 0.14, 0.20, 0.28];
const _darkHeatAlphas = [0.14, 0.20, 0.28, 0.36];

const _outOfMonthLightAlpha = 0.48;
const _outOfMonthDarkAlpha = 0.38;
const _selectedCountAlpha = 0.82;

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
          ? AppColors.darkTextTertiary.withValues(alpha: _outOfMonthDarkAlpha)
          : AppColors.textTertiary.withValues(alpha: _outOfMonthLightAlpha),
      count: Colors.transparent,
    );
  }

  if (isSelected) {
    return CalendarHeatColors(
      background: isDark ? AppColors.darkPrimary : AppColors.primary,
      border: Colors.transparent,
      text: AppColors.surfaceOverlay,
      count: AppColors.surfaceOverlay.withValues(alpha: _selectedCountAlpha),
    );
  }

  if (count <= 0) {
    return CalendarHeatColors(
      background:
          isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary,
      border: isToday
          ? (isDark ? AppColors.darkPrimary : AppColors.primary)
          : Colors.transparent,
      text: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
      count: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
    );
  }

  final intensity = resolveCalendarHeatIntensity(count, maxCount);
  final lightAlpha = _lightHeatAlphas[intensity];
  final darkAlpha = _darkHeatAlphas[intensity];
  return CalendarHeatColors(
    background: (isDark ? AppColors.darkPrimary : AppColors.primary)
        .withValues(alpha: isDark ? darkAlpha : lightAlpha),
    border: isToday
        ? (isDark ? AppColors.darkPrimary : AppColors.primaryStrong)
        : Colors.transparent,
    text: isDark ? AppColors.darkPrimary : AppColors.primaryStrong,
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
