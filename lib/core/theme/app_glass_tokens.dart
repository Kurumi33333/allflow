import 'package:allflow/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

abstract final class AppGlassTokens {
  const AppGlassTokens._();

  static const double blurSigma = 6;
  static const double darkBackgroundAlpha = 0.28;
  static const double lightBackgroundAlpha = 0.30;

  static Color backdropColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark
        ? Colors.black.withValues(alpha: darkBackgroundAlpha)
        : AppColors.background.withValues(alpha: lightBackgroundAlpha);
  }
}
