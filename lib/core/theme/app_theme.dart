import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  const AppTheme._();

  static ThemeData get light => _buildTheme(Brightness.light);
  static ThemeData get dark => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final primary = isDark ? AppColors.darkPrimary : AppColors.primary;
    final primaryLight =
        isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final surfaceRaised =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;
    final surfaceSecondary =
        isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary;
    final surfaceMuted =
        isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted;
    final border = isDark ? AppColors.darkBorder : AppColors.border;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final textTertiary =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
    final errorColor = isDark ? AppColors.darkError : AppColors.error;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: isDark ? AppColors.darkSurface : Colors.white,
      primaryContainer: primaryLight,
      onPrimaryContainer: primary,
      secondary: textSecondary,
      onSecondary: isDark ? AppColors.darkSurface : Colors.white,
      secondaryContainer: isDark
          ? AppColors.darkSurfaceSecondary
          : AppColors.surfaceSecondary,
      surface: surface,
      surfaceContainerHighest:
          isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      error: errorColor,
      onError: isDark ? AppColors.darkSurface : Colors.white,
      errorContainer: isDark ? AppColors.darkErrorSoft : AppColors.errorSoft,
      onErrorContainer: errorColor,
      outline: border,
      outlineVariant: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
      tertiary: isDark ? AppColors.darkSuccess : AppColors.success,
      tertiaryContainer:
          isDark ? AppColors.darkSuccessSoft : AppColors.successSoft,
      onTertiary: isDark ? AppColors.darkSurface : Colors.white,
      onTertiaryContainer:
          isDark ? AppColors.darkSuccess : AppColors.success,
      inverseSurface: isDark ? AppColors.textPrimary : AppColors.darkSurface,
      onInverseSurface:
          isDark ? AppColors.darkSurface : AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: TextTheme(
        headlineLarge: AppTypography.headlineLarge.copyWith(
          color: textPrimary,
        ),
        headlineMedium: AppTypography.headlineMedium.copyWith(
          color: textPrimary,
        ),
        titleLarge: AppTypography.titleLarge.copyWith(color: textPrimary),
        titleMedium: AppTypography.titleMedium.copyWith(color: textPrimary),
        bodyLarge: AppTypography.bodyLarge.copyWith(color: textPrimary),
        bodyMedium: AppTypography.bodyMedium.copyWith(
          color: textSecondary,
        ),
        labelSmall: AppTypography.caption.copyWith(color: textTertiary),
        bodySmall: AppTypography.bodySmall.copyWith(color: textSecondary),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(
            color: isDark
                ? AppColors.darkBorder
                : AppColors.border.withValues(alpha: 0.7),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: surface,
        elevation: 0,
        titleTextStyle: AppTypography.pageTitle.copyWith(color: textPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.navBg,
        indicatorColor: primary,
        labelTextStyle: WidgetStateProperty.all(
          AppTypography.caption.copyWith(
            color: textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      scaffoldBackgroundColor: surface,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 52),
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          elevation: 0,
          textStyle: AppTypography.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          foregroundColor: textPrimary,
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          textStyle: AppTypography.button,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: AppTypography.button,
          foregroundColor: primary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceSecondary,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.input),
          borderSide: const BorderSide(color: AppColors.borderFocus, width: 1.5),
        ),
        hintStyle: AppTypography.bodyLarge.copyWith(color: textTertiary),
      ),
      dividerTheme: DividerThemeData(
        color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppColors.darkSurfaceMuted : surfaceMuted,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return null;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF007AFF);
          }
          return null;
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceSecondary,
        selectedColor: primaryLight,
        labelStyle: AppTypography.chipText.copyWith(color: textSecondary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.chip),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        side: BorderSide.none,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          TargetPlatform.fuchsia: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
