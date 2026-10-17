import 'package:flutter/material.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_shapes.dart';
import 'app_spacing.dart';
import 'app_theme_preset.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  const AppTheme._();

  static ThemeData get light => lightFor(AppThemePreset.blue);
  static ThemeData get dark => darkFor(AppThemePreset.blue);

  static ThemeData lightFor(AppThemePreset preset) {
    return _buildTheme(Brightness.light, preset);
  }

  static ThemeData darkFor(AppThemePreset preset) {
    return _buildTheme(Brightness.dark, preset);
  }

  static ThemeData _buildTheme(
    Brightness brightness,
    AppThemePreset preset,
  ) {
    final isDark = brightness == Brightness.dark;
    final colors = isDark
        ? AppColorsExtension.darkFor(preset)
        : AppColorsExtension.lightFor(preset);
    final primary = colors.primary;
    final primaryLight = colors.primaryLight;
    final surface = colors.surface;
    final surfaceRaised = colors.surfaceRaised;
    final surfaceSecondary = colors.surfaceSecondary;
    final surfaceMuted = colors.surfaceMuted;
    final border = colors.border;
    final textPrimary = colors.textPrimary;
    final textSecondary = colors.textSecondary;
    final textTertiary = colors.textTertiary;
    final errorColor = isDark ? AppColors.darkError : AppColors.danger;
    final secondary = preset.isShadcn ? primaryLight : textSecondary;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: preset.seedColor,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      secondary: secondary,
      tertiary: isDark ? AppColors.darkSuccess : AppColors.success,
      surface: surface,
      surfaceContainerHighest: surfaceMuted,
      error: errorColor,
      outline: border,
      primaryContainer: primaryLight,
      onPrimary: colors.primaryForeground,
      onPrimaryContainer: primary,
      onSecondary: preset.isShadcn
          ? textPrimary
          : (isDark ? AppColors.darkSurface : Colors.white),
      secondaryContainer: surfaceSecondary,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      onError: Colors.white,
      errorContainer: isDark ? AppColors.darkErrorSoft : AppColors.errorSoft,
      onErrorContainer: errorColor,
      outlineVariant: colors.borderSubtle,
      tertiaryContainer:
          isDark ? AppColors.darkSuccessSoft : AppColors.successSoft,
      onTertiary: Colors.white,
      onTertiaryContainer: isDark ? AppColors.darkSuccess : AppColors.success,
      inverseSurface: isDark ? AppColors.textPrimary : AppColors.darkSurface,
      onInverseSurface: isDark ? AppColors.darkSurface : AppColors.textPrimary,
    );

    final baseTextTheme = ThemeData(brightness: brightness).textTheme;
    final textTheme = baseTextTheme.copyWith(
      displaySmall: AppTypography.headlineLarge.copyWith(color: textPrimary),
      headlineLarge: AppTypography.headlineLarge.copyWith(color: textPrimary),
      headlineMedium: AppTypography.headlineMedium.copyWith(
        color: textPrimary,
      ),
      headlineSmall: AppTypography.titleLarge.copyWith(color: textPrimary),
      titleLarge: AppTypography.titleLarge.copyWith(color: textPrimary),
      titleMedium: AppTypography.titleMedium.copyWith(color: textPrimary),
      titleSmall: AppTypography.titleMedium.copyWith(color: textPrimary),
      bodyLarge: AppTypography.bodyLarge.copyWith(color: textPrimary),
      bodyMedium: AppTypography.bodyLarge.copyWith(color: textSecondary),
      bodySmall: AppTypography.bodySmall.copyWith(color: textSecondary),
      labelLarge: AppTypography.button.copyWith(color: textPrimary),
      labelMedium: AppTypography.chipText.copyWith(color: textSecondary),
      labelSmall: AppTypography.caption.copyWith(color: textTertiary),
    );

    final elevatedStyle = ElevatedButton.styleFrom(
      minimumSize: const Size(0, 52),
      backgroundColor: primary,
      foregroundColor: colors.primaryForeground,
      shape: AppShapes.smoothRect(AppRadius.button),
      elevation: 0,
      textStyle: AppTypography.button,
    );

    final outlinedStyle = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      foregroundColor: textPrimary,
      side: BorderSide(color: border),
      shape: AppShapes.smoothRect(
        AppRadius.button,
        side: BorderSide(color: border),
      ),
      textStyle: AppTypography.button,
    );

    final textStyle = TextButton.styleFrom(
      textStyle: AppTypography.button,
      foregroundColor: primary,
    );

    final iconStyle = IconButton.styleFrom(
      foregroundColor: textSecondary,
    );

    final pickerShape = AppShapes.smoothRect(AppSpacing.lg);
    final pickerActionStyle = TextButton.styleFrom(
      textStyle: AppTypography.button,
      foregroundColor: primary,
    );
    final datePickerTheme = DatePickerThemeData(
      backgroundColor: surfaceRaised,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      elevation: 0,
      shape: pickerShape,
      headerBackgroundColor: surfaceRaised,
      headerForegroundColor: textPrimary,
      headerHeadlineStyle:
          AppTypography.titleLarge.copyWith(color: textPrimary),
      headerHelpStyle: AppTypography.bodySmall.copyWith(color: textSecondary),
      weekdayStyle: AppTypography.caption.copyWith(color: textTertiary),
      dayStyle: AppTypography.bodyMedium.copyWith(color: textPrimary),
      dayForegroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.primaryForeground;
        }
        if (states.contains(WidgetState.disabled)) return textTertiary;
        return textPrimary;
      }),
      dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? primary : null;
      }),
      dayOverlayColor: WidgetStatePropertyAll(primary.withValues(alpha: 0.08)),
      todayForegroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? colors.primaryForeground
            : primary;
      }),
      todayBackgroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? primary : null;
      }),
      todayBorder: BorderSide(color: primary),
      yearStyle: AppTypography.bodyMedium.copyWith(color: textPrimary),
      yearForegroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? colors.primaryForeground
            : textPrimary;
      }),
      yearBackgroundColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? primary : null;
      }),
      yearOverlayColor: WidgetStatePropertyAll(primary.withValues(alpha: 0.08)),
      dividerColor: colors.borderSubtle,
      cancelButtonStyle: pickerActionStyle,
      confirmButtonStyle: pickerActionStyle,
    );
    final timePickerTheme = TimePickerThemeData(
      backgroundColor: surfaceRaised,
      elevation: 0,
      shape: pickerShape,
      hourMinuteShape: AppShapes.smoothRect(AppRadius.md),
      hourMinuteColor: WidgetStateColor.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? primaryLight
            : surfaceSecondary;
      }),
      hourMinuteTextColor: WidgetStateColor.resolveWith((states) {
        return states.contains(WidgetState.selected) ? primary : textPrimary;
      }),
      dayPeriodShape: AppShapes.smoothRect(
        AppRadius.md,
        side: BorderSide(color: border),
      ),
      dayPeriodColor: WidgetStateColor.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? primaryLight
            : Colors.transparent;
      }),
      dayPeriodTextColor: WidgetStateColor.resolveWith((states) {
        return states.contains(WidgetState.selected) ? primary : textSecondary;
      }),
      dialBackgroundColor: surfaceSecondary,
      dialHandColor: primary,
      dialTextColor: WidgetStateColor.resolveWith((states) {
        return states.contains(WidgetState.selected)
            ? colors.primaryForeground
            : textPrimary;
      }),
      entryModeIconColor: textSecondary,
      helpTextStyle: AppTypography.bodySmall.copyWith(color: textSecondary),
      cancelButtonStyle: pickerActionStyle,
      confirmButtonStyle: pickerActionStyle,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      splashFactory: InkRipple.splashFactory,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        elevation: 0,
        color: surfaceRaised,
        shape: AppShapes.smoothRect(AppRadius.card),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: AppTypography.pageTitle.copyWith(color: textPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: preset.isShadcn
            ? surfaceRaised
            : (isDark ? AppColors.darkSurface : AppColors.navBg),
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
        style: elevatedStyle,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: outlinedStyle,
      ),
      textButtonTheme: TextButtonThemeData(
        style: textStyle,
      ),
      iconButtonTheme: IconButtonThemeData(
        style: iconStyle,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceSecondary,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: AppShapes.smoothInputBorder(
          AppRadius.input,
          side: BorderSide(color: border),
        ),
        enabledBorder: AppShapes.smoothInputBorder(
          AppRadius.input,
          side: BorderSide(color: border),
        ),
        focusedBorder: AppShapes.smoothInputBorder(
          AppRadius.input,
          side: BorderSide(color: primary, width: 1.5),
        ),
        hintStyle: AppTypography.bodyLarge.copyWith(color: textTertiary),
      ),
      datePickerTheme: datePickerTheme,
      timePickerTheme: timePickerTheme,
      dividerTheme: DividerThemeData(
        color: colors.borderSubtle,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceMuted,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: textPrimary,
        ),
        actionTextColor: primary,
        behavior: SnackBarBehavior.floating,
        shape: AppShapes.smoothRect(AppRadius.md),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.primaryForeground;
          }
          return null;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primary;
          }
          return null;
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceSecondary,
        selectedColor: primaryLight,
        labelStyle: AppTypography.chipText.copyWith(color: textSecondary),
        shape: AppShapes.smoothRect(AppRadius.chip),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        side: BorderSide.none,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
        },
      ),
      extensions: [colors],
    );
  }
}
