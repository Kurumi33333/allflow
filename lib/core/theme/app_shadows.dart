import 'package:flutter/material.dart';

abstract final class AppShadows {
  const AppShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0F1F1F26),
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> cardSoft = [
    BoxShadow(
      color: Color(0x081F1F26),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> nav = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> pillAction = [
    BoxShadow(
      color: Color(0x0D1F1F26),
      blurRadius: 20,
      offset: Offset(0, 8),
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
}
