import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';

abstract final class AppShadows {
  const AppShadows._();

  static const List<BoxShadow> cardSoft = [
    BoxShadow(
      color: Color(0x081F1F26),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];

  // Focus shadow for pending task cards.
  static const List<BoxShadow> taskPendingFocus = [
    BoxShadow(
      color: Color(0x1F007AFF),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x14007AFF),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];


  // Borderless surface spec: use shadow tokens to express edge depth.
  static const List<BoxShadow> surfaceCardLight = [
    BoxShadow(
      color: Color(0x0D1F1F26),
      blurRadius: 20,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x081F1F26),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> surfaceCardDark = [
    BoxShadow(
      color: Color(0x52000000),
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static List<BoxShadow> surfaceCard(bool isDark) {
    return isDark ? surfaceCardDark : surfaceCardLight;
  }

  static List<BoxShadow> tinted(Color color,
      {double blur = 18, double y = 8, double alpha = 0.08}) {
    return [
      BoxShadow(
        color: color.withValues(alpha: alpha),
        blurRadius: blur,
        offset: Offset(0, y),
      ),
    ];
  }

  static List<BoxShadow> iconActionSurface(bool isDark) {
    return tinted(
      Colors.black,
      alpha: isDark ? 0.30 : 0.12,
      blur: 14,
      y: 4,
    );
  }

  static List<BoxShadow> taskPendingFocusFor(bool isDark) {
    if (!isDark) return taskPendingFocus;
    return tinted(
      AppColors.darkPrimary,
      blur: 18,
      y: 8,
      alpha: 0.22,
    );
  }

  // Audit-filling presets for inline shadow replacement.
  static const List<BoxShadow> surfaceCardInline = [
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 20,
      offset: Offset(0, 6),
    ),
  ];

  static const List<BoxShadow> focusCard = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 20,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> bottomBar = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 16,
      offset: Offset(0, -4),
    ),
  ];

}
