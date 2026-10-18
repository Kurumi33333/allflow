import 'package:flutter/material.dart';
import 'app_theme_preset.dart';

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
  static const Color background = Color(0xFFF2F2F7);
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
  static const Color textSecondary = Color(0xFF626268);
  static const Color textTertiary = Color(0xFF6A6A70);
  static const Color textHint = textTertiary;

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
  static const Color completedText = textTertiary;
  static const Color completedMeta = textTertiary;
  static const Color completedArrow = textTertiary;
  static const Color completedIcon = textTertiary;

  // Status (light)
  static const Color success = Color(0xFF34C759);
  static const Color successSoft = Color(0xFFEAF8EF);
  static const Color holidayText = Color(0xFF2F7D52);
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
  static const Color taskCompletedFg = textTertiary;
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
  static const Color darkHolidayText = Color(0xFF77C59A);
  static const Color darkWarning = Color(0xFFFF9F0A);
  static const Color darkWarningSoft = Color(0xFF3B2B14);
  static const Color darkError = Color(0xFFFF6961);
  static const Color darkErrorSoft = Color(0xFF402121);
  static const Color darkInfo = Color(0xFF64B5F6);
  static const Color darkInfoSoft = Color(0xFF1D2D4A);

  // Dark brand
  static const Color darkPrimary = Color(0xFF0A84FF);
  static const Color darkPrimaryLight = Color(0xFF1D2D4A);
  static const Color darkTextPrimary = Color(0xFFF4F6FA);
  static const Color darkTextSecondary = Color(0xFFBDC4D1);
  static const Color darkTextTertiary = Color(0xFF8E96A8);

  static AppColorsExtension of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<AppColorsExtension>() ??
        (theme.brightness == Brightness.dark
            ? AppColorsExtension.dark
            : AppColorsExtension.light);
  }
}

class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.primary,
    required this.primaryLight,
    required this.primaryStrong,
    required this.primaryForeground,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.surface,
    required this.surfaceRaised,
    required this.surfaceSecondary,
    required this.surfaceMuted,
    required this.border,
    required this.borderSubtle,
    required this.error,
    required this.errorSoft,
    required this.success,
    required this.successSoft,
    required this.warning,
    required this.warningSoft,
    required this.taskCardSurface,
    required this.canvas,
    required this.secondaryFill,
  });

  final Color primary;
  final Color primaryLight;
  final Color primaryStrong;
  final Color primaryForeground;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color surface;
  final Color surfaceRaised;
  final Color surfaceSecondary;
  final Color surfaceMuted;
  final Color border;
  final Color borderSubtle;
  final Color error;
  final Color errorSoft;
  final Color success;
  final Color successSoft;
  final Color warning;
  final Color warningSoft;
  final Color taskCardSurface;

  /// iOS systemBackground: the plain-list canvas of the main pages.
  final Color canvas;

  /// iOS secondarySystemBackground: quiet fill for tiles, chips and hints
  /// sitting on [canvas].
  final Color secondaryFill;

  static const light = AppColorsExtension(
    primary: AppColors.primary,
    primaryLight: AppColors.primaryLight,
    primaryStrong: AppColors.primaryStrong,
    primaryForeground: Colors.white,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textTertiary: AppColors.textTertiary,
    surface: AppColors.background,
    surfaceRaised: AppColors.card,
    surfaceSecondary: AppColors.surfaceSecondary,
    surfaceMuted: AppColors.surfaceMuted,
    border: AppColors.border,
    borderSubtle: AppColors.borderSubtle,
    error: AppColors.danger,
    errorSoft: AppColors.errorSoft,
    success: AppColors.success,
    successSoft: AppColors.successSoft,
    warning: AppColors.warning,
    warningSoft: AppColors.warningSoft,
    taskCardSurface: AppColors.card,
    canvas: AppColors.surfaceOverlay,
    secondaryFill: AppColors.background,
  );

  static const dark = AppColorsExtension(
    primary: AppColors.darkPrimary,
    primaryLight: AppColors.darkPrimaryLight,
    primaryStrong: AppColors.primaryStrong,
    primaryForeground: Colors.white,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textTertiary: AppColors.darkTextTertiary,
    surface: AppColors.darkSurface,
    surfaceRaised: AppColors.darkSurfaceRaised,
    surfaceSecondary: AppColors.darkSurfaceSecondary,
    surfaceMuted: AppColors.darkSurfaceMuted,
    border: AppColors.darkBorder,
    borderSubtle: AppColors.darkBorder,
    error: AppColors.darkError,
    errorSoft: AppColors.darkErrorSoft,
    success: AppColors.darkSuccess,
    successSoft: AppColors.darkSuccessSoft,
    warning: AppColors.darkWarning,
    warningSoft: AppColors.darkWarningSoft,
    taskCardSurface: AppColors.darkTaskCardSurface,
    canvas: AppColors.darkSurface,
    secondaryFill: AppColors.darkSurfaceRaised,
  );

  static AppColorsExtension lightFor(AppThemePreset preset) {
    final base = light.copyWith(
      primary: preset.lightPrimary,
      primaryLight: preset.lightPrimaryLight,
    );
    if (!preset.isShadcn) return base;
    return base.copyWith(
      primaryStrong: const Color(0xFF18181B),
      primaryForeground: const Color(0xFFFAFAFA),
      textPrimary: const Color(0xFF09090B),
      textSecondary: const Color(0xFF71717A),
      textTertiary: const Color(0xFF71717A),
      surface: const Color(0xFFFFFFFF),
      surfaceRaised: const Color(0xFFFFFFFF),
      surfaceSecondary: const Color(0xFFF4F4F5),
      surfaceMuted: const Color(0xFFF4F4F5),
      border: const Color(0xFFE4E4E7),
      borderSubtle: const Color(0xFFE4E4E7),
      taskCardSurface: const Color(0xFFFFFFFF),
    );
  }

  static AppColorsExtension darkFor(AppThemePreset preset) {
    final base = dark.copyWith(
      primary: preset.darkPrimary,
      primaryLight: preset.darkPrimaryLight,
    );
    if (!preset.isShadcn) return base;
    return base.copyWith(
      primaryStrong: const Color(0xFFFAFAFA),
      primaryForeground: const Color(0xFF18181B),
      textPrimary: const Color(0xFFFAFAFA),
      textSecondary: const Color(0xFFA1A1AA),
      textTertiary: const Color(0xFFA1A1AA),
      surface: const Color(0xFF09090B),
      surfaceRaised: const Color(0xFF09090B),
      surfaceSecondary: const Color(0xFF18181B),
      surfaceMuted: const Color(0xFF27272A),
      border: const Color(0xFF27272A),
      borderSubtle: const Color(0xFF27272A),
      taskCardSurface: const Color(0xFF18181B),
    );
  }

  @override
  AppColorsExtension copyWith({
    Color? primary,
    Color? primaryLight,
    Color? primaryStrong,
    Color? primaryForeground,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? surface,
    Color? surfaceRaised,
    Color? surfaceSecondary,
    Color? surfaceMuted,
    Color? border,
    Color? borderSubtle,
    Color? error,
    Color? errorSoft,
    Color? success,
    Color? successSoft,
    Color? warning,
    Color? warningSoft,
    Color? taskCardSurface,
    Color? canvas,
    Color? secondaryFill,
  }) {
    return AppColorsExtension(
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      primaryStrong: primaryStrong ?? this.primaryStrong,
      primaryForeground: primaryForeground ?? this.primaryForeground,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      surfaceSecondary: surfaceSecondary ?? this.surfaceSecondary,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      error: error ?? this.error,
      errorSoft: errorSoft ?? this.errorSoft,
      success: success ?? this.success,
      successSoft: successSoft ?? this.successSoft,
      warning: warning ?? this.warning,
      warningSoft: warningSoft ?? this.warningSoft,
      taskCardSurface: taskCardSurface ?? this.taskCardSurface,
      canvas: canvas ?? this.canvas,
      secondaryFill: secondaryFill ?? this.secondaryFill,
    );
  }

  @override
  AppColorsExtension lerp(
    covariant ThemeExtension<AppColorsExtension>? other,
    double t,
  ) {
    if (other is! AppColorsExtension) return this;
    return AppColorsExtension(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      primaryStrong: Color.lerp(primaryStrong, other.primaryStrong, t)!,
      primaryForeground:
          Color.lerp(primaryForeground, other.primaryForeground, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      surfaceSecondary:
          Color.lerp(surfaceSecondary, other.surfaceSecondary, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSoft: Color.lerp(errorSoft, other.errorSoft, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSoft: Color.lerp(successSoft, other.successSoft, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t)!,
      taskCardSurface: Color.lerp(taskCardSurface, other.taskCardSurface, t)!,
      canvas: Color.lerp(canvas, other.canvas, t)!,
      secondaryFill: Color.lerp(secondaryFill, other.secondaryFill, t)!,
    );
  }
}
