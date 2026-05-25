import 'package:flutter/material.dart';
import 'package:motor/motor.dart';
import 'app_colors.dart';
import 'app_button_motion.dart';
import 'app_motion.dart';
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
    final surface = isDark ? AppColors.darkSurface : AppColors.background;
    final surfaceRaised =
        isDark ? AppColors.darkSurfaceRaised : AppColors.card;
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
    final errorColor = isDark ? AppColors.darkError : AppColors.danger;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      secondary: textSecondary,
      tertiary: isDark ? AppColors.darkSuccess : AppColors.success,
      surface: surface,
      surfaceContainerHighest:
          isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
      error: errorColor,
      outline: border,
      primaryContainer: primaryLight,
      onPrimary: Colors.white,
      onPrimaryContainer: primary,
      onSecondary: isDark ? AppColors.darkSurface : Colors.white,
      secondaryContainer: isDark
          ? AppColors.darkSurfaceSecondary
          : AppColors.surfaceSecondary,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      onError: Colors.white,
      errorContainer: isDark ? AppColors.darkErrorSoft : AppColors.errorSoft,
      onErrorContainer: errorColor,
      outlineVariant: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
      tertiaryContainer:
          isDark ? AppColors.darkSuccessSoft : AppColors.successSoft,
      onTertiary: Colors.white,
      onTertiaryContainer: isDark ? AppColors.darkSuccess : AppColors.success,
      inverseSurface: isDark ? AppColors.textPrimary : AppColors.darkSurface,
      onInverseSurface:
          isDark ? AppColors.darkSurface : AppColors.textPrimary,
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
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      elevation: 0,
      textStyle: AppTypography.button,
    ).copyWith(
      foregroundBuilder: _buttonPressForegroundBuilder,
    );

    final outlinedStyle = OutlinedButton.styleFrom(
      minimumSize: const Size(0, 44),
      foregroundColor: textPrimary,
      side: BorderSide(color: border),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.button),
      ),
      textStyle: AppTypography.button,
    ).copyWith(
      foregroundBuilder: _buttonPressForegroundBuilder,
    );

    final textStyle = TextButton.styleFrom(
      textStyle: AppTypography.button,
      foregroundColor: primary,
    ).copyWith(
      foregroundBuilder: _buttonPressForegroundBuilder,
    );

    final iconStyle = IconButton.styleFrom(
      foregroundColor: textSecondary,
    ).copyWith(
      foregroundBuilder: _buttonPressForegroundBuilder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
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
        surfaceTintColor: Colors.transparent,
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
      scaffoldBackgroundColor: AppColors.background,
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
            return AppColors.primary;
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
          TargetPlatform.android: _FadePageTransitionsBuilder(),
          TargetPlatform.iOS: _FadePageTransitionsBuilder(),
          TargetPlatform.macOS: _FadePageTransitionsBuilder(),
          TargetPlatform.windows: _FadePageTransitionsBuilder(),
          TargetPlatform.linux: _FadePageTransitionsBuilder(),
          TargetPlatform.fuchsia: _FadePageTransitionsBuilder(),
        },
      ),
    );
  }

  static Widget _buttonPressForegroundBuilder(
    BuildContext context,
    Set<WidgetState> states,
    Widget? child,
  ) {
    final enabled = !states.contains(WidgetState.disabled);
    final reduced = AppMotion.reduced(context);
    final scale = enabled && !reduced && states.contains(WidgetState.pressed) ? 0.97 : 1.0;

    return SingleMotionBuilder(
      motion: AppButtonMotion.scale(AppButtonMotionPreset.lively),
      value: scale,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: child,
        );
      },
      child: child ?? const SizedBox.shrink(),
    );
  }
}

class _FadePageTransitionsBuilder extends PageTransitionsBuilder {
  const _FadePageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: child,
    );
  }
}
