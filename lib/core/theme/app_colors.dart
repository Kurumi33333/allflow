import 'package:flutter/material.dart';

abstract final class AppColors {
  const AppColors._();

  // Brand
  static const Color primary = Color(0xFF007AFF);
  static const Color primaryLight = Color(0xFFE8F2FF);
  static const Color primaryHover = Color(0xFF0A84FF);
  static const Color primaryStrong = Color(0xFF0066D6);
  static const Color primarySoft2 = Color(0xFFD7EAFF);
  static const Color bannerBackground = Color(0xFFE8F2FF);
  static const Color bannerBorder = Color(0xFFBBD9FF);

  // Core light tokens
  static const Color background = Color(0xFFF4F4F8);
  static const Color card = Colors.white;

  // Semantic chips
  static const Color aiBg = Color(0xFFE8F2FF);
  static const Color aiFg = Color(0xFF007AFF);
  static const Color sharedBg = Color(0xFFF7EBFA);
  static const Color sharedFg = Color(0xFF8E3E9D);
  static const Color deadlineBg = Color(0xFFFFF3E0);
  static const Color deadlineFg = Color(0xFFFF9500);

  // Text
  static const Color textPrimary = Color(0xFF1F1F26);
  static const Color textSecondary = Color(0xFF6E6E73);
  static const Color textTertiary = Color(0xFF9B9BA1);
  static const Color textHint = Color(0xFF8E8E93);

  // Surface (light)
  static const Color surface = background;
  static const Color surfaceRaised = card;
  static const Color surfaceSecondary = Color(0xFFF8F8FB);
  static const Color surfaceMuted = Color(0xFFF1F1F4);
  static const Color surfaceOverlay = Colors.white;

  // Border (light)
  static const Color border = Color(0xFFE5E5EA);
  static const Color borderSubtle = Color(0xFFECECF0);
  static const Color borderStrong = Color(0xFFD1D1D6);
  static const Color borderFocus = Color(0xFF007AFF);
  static const Color divider = Color(0xFFF0F0F3);

  // Icon tertiary
  static const Color iconTertiary = Color(0xFFC7C7CC);

  // Completed task
  static const Color completedText = Color(0xFF8A8A90);
  static const Color completedMeta = Color(0xFFB0B0B8);
  static const Color completedArrow = Color(0xFFC2C2C8);
  static const Color completedIcon = Color(0xFFA8A8AF);

  // Status (light)
  static const Color success = Color(0xFF34C759);
  static const Color successSoft = Color(0xFFEAF8EF);
  static const Color warning = Color(0xFFFF9500);
  static const Color warningSoft = Color(0xFFFFF3E0);
  static const Color danger = Color(0xFFFF3B30);
  static const Color error = danger;
  static const Color errorSoft = Color(0xFFFFECEC);
  static const Color info = Color(0xFF007AFF);
  static const Color infoSoft = Color(0xFFE8F2FF);

  // Interactive
  static const Color disabled = Color(0xFFD1D1D6);
  static const Color disabledText = Color(0xFF9B9BA1);

  // Product semantic
  static const Color taskOverdueFg = danger;
  static const Color taskOverdueBg = Color(0xFFFFECEC);
  static const Color taskCompletedFg = Color(0xFF9B9BA1);
  static const Color taskCompletedBg = Color(0xFFF1F1F4);
  static const Color aiAssistFg = primary;
  static const Color aiAssistBg = aiBg;

  // Navigation
  static const Color navBg = Color(0xFF1C1C1E);
  static const Color navIcon = Color(0xFFA1A1AA);
  static const Color navIconActive = Color(0xFFFFFFFF);

  // Dark surface
  static const Color darkSurface = Colors.black;
  static const Color darkSurfaceRaised = Color(0xFF1C1C1E);
  static const Color darkSurfaceSecondary = Color(0xFF252A35);
  static const Color darkSurfaceMuted = Color(0xFF2A3040);
  static const Color darkBorder = Color(0xFF394154);
  static const Color darkBorderStrong = Color(0xFF4A5568);
  static const Color darkTaskCardSurface = Color(0xFF2C2C2E);

  // Dark status
  static const Color darkSuccess = Color(0xFF34C759);
  static const Color darkSuccessSoft = Color(0xFF173726);
  static const Color darkWarning = Color(0xFFFF9F0A);
  static const Color darkWarningSoft = Color(0xFF3B2B14);
  static const Color darkError = Color(0xFFFF6961);
  static const Color darkErrorSoft = Color(0xFF402121);
  static const Color darkInfo = Color(0xFF64B5F6);
  static const Color darkInfoSoft = Color(0xFF1D2D4A);

  // Dark brand
  static const Color darkPrimary = Color(0xFF64B5F6);
  static const Color darkPrimaryLight = Color(0xFF1D2D4A);
  static const Color darkTextPrimary = Color(0xFFF4F6FA);
  static const Color darkTextSecondary = Color(0xFFBDC4D1);
  static const Color darkTextTertiary = Color(0xFF8E96A8);
}
