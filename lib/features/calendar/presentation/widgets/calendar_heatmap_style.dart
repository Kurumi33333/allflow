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

const _selectedCountAlpha = 0.82;

CalendarHeatColors resolveCalendarHeatColors({
  required AppColorsExtension themeColors,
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
      text: themeColors.textTertiary,
      count: Colors.transparent,
    );
  }

  if (isSelected) {
    return CalendarHeatColors(
      background: themeColors.primary,
      border: Colors.transparent,
      text: themeColors.primaryForeground,
      count: themeColors.primaryForeground.withValues(
        alpha: _selectedCountAlpha,
      ),
    );
  }

  if (count <= 0) {
    return CalendarHeatColors(
      background: Colors.transparent,
      border: isToday ? themeColors.primary : Colors.transparent,
      text: themeColors.textPrimary,
      count: themeColors.textTertiary,
    );
  }

  final intensity = resolveCalendarHeatIntensity(count, maxCount);
  final lightAlpha = _lightHeatAlphas[intensity];
  final darkAlpha = _darkHeatAlphas[intensity];
  return CalendarHeatColors(
    background:
        themeColors.primary.withValues(alpha: isDark ? darkAlpha : lightAlpha),
    border: isToday ? themeColors.primaryStrong : Colors.transparent,
    text: themeColors.primaryStrong,
    count: themeColors.primary,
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
