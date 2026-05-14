import 'package:flutter/material.dart';

abstract final class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFF5D5FEF);
  static const Color primaryLight = Color(0xFFF0EFFF);

  static const Color aiBg = Color(0xFFE8E7FF);
  static const Color aiFg = Color(0xFF5D5FEF);
  static const Color sharedBg = Color(0xFFFFE8E8);
  static const Color sharedFg = Color(0xFFFF5D5D);
  static const Color deadlineBg = Color(0xFFE8F9F1);
  static const Color deadlineFg = Color(0xFF4CAF50);

  static const Color textPrimary = Color(0xFF1C1B1F);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFFBDBDBD);

  static const Color surface = Colors.white;
  static const Color surfaceSecondary = Color(0xFFFAFAFA);
  static const Color border = Color(0xFFF0F0F0);

  static const Color error = Color(0xFFB3261E);

  static const Color darkSurface = Color(0xFF1C1B1F);
  static const Color darkSurfaceSecondary = Color(0xFF2C2B2F);
  static const Color darkBorder = Color(0xFF3C3B3F);
}
