import 'package:flutter/material.dart';

abstract final class AppColors {
  const AppColors._();

  // Brand
  static const Color primary = Color(0xFF5B5BD6);
  static const Color primaryLight = Color(0xFFEEEAFE);
  static const Color primaryHover = Color(0xFF4F4FC4);
  static const Color primaryStrong = Color(0xFF4343B5);

  // Semantic chips
  static const Color aiBg = Color(0xFFE8E7FF);
  static const Color aiFg = Color(0xFF5D5FEF);
  static const Color sharedBg = Color(0xFFF7EBFA);
  static const Color sharedFg = Color(0xFF8E3E9D);
  static const Color deadlineBg = Color(0xFFFFF4E2);
  static const Color deadlineFg = Color(0xFFB26A00);

  // Text
  static const Color textPrimary = Color(0xFF181A20);
  static const Color textSecondary = Color(0xFF5F6675);
  static const Color textTertiary = Color(0xFF8D95A5);

  // Surface (light)
  static const Color surface = Color(0xFFFCFCFE);
  static const Color surfaceRaised = Colors.white;
  static const Color surfaceSecondary = Color(0xFFF5F6FA);
  static const Color surfaceMuted = Color(0xFFEEF1F5);
  static const Color surfaceOverlay = Colors.white;

  // Border (light)
  static const Color border = Color(0xFFE7EAF0);
  static const Color borderSubtle = Color(0xFFEEF1F5);
  static const Color borderStrong = Color(0xFFD5DAE4);
  static const Color borderFocus = Color(0xFF5B5BD6);

  // Status (light)
  static const Color success = Color(0xFF1F8F5F);
  static const Color successSoft = Color(0xFFE9F8F0);
  static const Color warning = Color(0xFFB26A00);
  static const Color warningSoft = Color(0xFFFFF4E2);
  static const Color error = Color(0xFFC43C3C);
  static const Color errorSoft = Color(0xFFFDECEC);
  static const Color info = Color(0xFF3566D6);
  static const Color infoSoft = Color(0xFFEAF1FF);

  // Interactive
  static const Color disabled = Color(0xFFD5DAE4);
  static const Color disabledText = Color(0xFF8D95A5);

  // Product semantic
  static const Color taskOverdueFg = Color(0xFFC43C3C);
  static const Color taskOverdueBg = Color(0xFFFDECEC);
  static const Color taskCompletedFg = Color(0xFF8D95A5);
  static const Color taskCompletedBg = Color(0xFFF5F6FA);
  static const Color aiAssistFg = Color(0xFF4D5BD1);
  static const Color aiAssistBg = Color(0xFFEEF1FF);

  // Dark surface
  static const Color darkSurface = Color(0xFF101218);
  static const Color darkSurfaceRaised = Color(0xFF171A22);
  static const Color darkSurfaceSecondary = Color(0xFF1E222C);
  static const Color darkSurfaceMuted = Color(0xFF252A35);
  static const Color darkBorder = Color(0xFF2A3040);
  static const Color darkBorderStrong = Color(0xFF394154);

  // Dark status
  static const Color darkSuccess = Color(0xFF68D39B);
  static const Color darkSuccessSoft = Color(0xFF173726);
  static const Color darkWarning = Color(0xFFF1B65B);
  static const Color darkWarningSoft = Color(0xFF3B2B14);
  static const Color darkError = Color(0xFFFF8F8F);
  static const Color darkErrorSoft = Color(0xFF402121);
  static const Color darkInfo = Color(0xFF8FB5FF);
  static const Color darkInfoSoft = Color(0xFF1D2D4A);

  // Dark brand
  static const Color darkPrimary = Color(0xFF8C8CFF);
  static const Color darkPrimaryLight = Color(0xFF2B2D4F);
  static const Color darkTextPrimary = Color(0xFFF4F6FA);
  static const Color darkTextSecondary = Color(0xFFBDC4D1);
  static const Color darkTextTertiary = Color(0xFF8E96A8);
}
