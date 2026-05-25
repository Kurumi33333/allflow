import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';

enum AppCircleIconButtonVariant { primary, secondary }

class AppCircleIconButton extends StatelessWidget {
  const AppCircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.variant = AppCircleIconButtonVariant.secondary,
    this.semanticLabel,
    this.diameter = 34,
    this.iconSize = 18,
    this.minTapTargetSize = 48,
    this.showShadow = true,
    this.shadow,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.disabledBackgroundColor,
    this.disabledIconColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final AppCircleIconButtonVariant variant;
  final String? semanticLabel;
  final double diameter;
  final double iconSize;
  final double minTapTargetSize;
  final bool showShadow;
  final List<BoxShadow>? shadow;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final Color? disabledBackgroundColor;
  final Color? disabledIconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEnabled = onPressed != null;
    final tapTargetSize = minTapTargetSize < diameter ? diameter : minTapTargetSize;
    final resolvedBackgroundColor = _resolveBackgroundColor(isDark, isEnabled);
    final resolvedIconColor = _resolveIconColor(isDark, isEnabled);
    final resolvedBorderColor =
        borderColor ?? (isDark ? AppColors.darkBorder : AppColors.borderSubtle);
    final resolvedShadows = _resolveShadows(isDark, isEnabled);
    final animationDuration = AppMotion.duration(
      context,
      AppMotion.fast,
      reducedValue: Duration.zero,
    );

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: semanticLabel ?? tooltip,
      child: Tooltip(
        message: tooltip,
        child: SizedBox(
          width: tapTargetSize,
          height: tapTargetSize,
          child: Center(
            child: AppPressMotion(
              enabled: isEnabled,
              child: AnimatedContainer(
                duration: animationDuration,
                curve: Curves.easeOut,
                width: diameter,
                height: diameter,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: resolvedShadows,
                ),
                child: Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: Ink(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: resolvedBackgroundColor,
                      border: Border.all(color: resolvedBorderColor),
                    ),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onPressed,
                      child: Center(
                        child: Icon(icon, size: iconSize, color: resolvedIconColor),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _resolveBackgroundColor(bool isDark, bool isEnabled) {
    if (isEnabled) {
      if (backgroundColor != null) return backgroundColor!;
      return switch (variant) {
        AppCircleIconButtonVariant.primary =>
          isDark ? AppColors.darkPrimary : AppColors.primary,
        AppCircleIconButtonVariant.secondary =>
          isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary,
      };
    }
    if (disabledBackgroundColor != null) return disabledBackgroundColor!;
    return isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted;
  }

  Color _resolveIconColor(bool isDark, bool isEnabled) {
    if (isEnabled) {
      if (iconColor != null) return iconColor!;
      return switch (variant) {
        AppCircleIconButtonVariant.primary => Colors.white,
        AppCircleIconButtonVariant.secondary =>
          isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
      };
    }
    if (disabledIconColor != null) return disabledIconColor!;
    return isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
  }

  List<BoxShadow>? _resolveShadows(bool isDark, bool isEnabled) {
    if (!showShadow) return null;
    if (shadow != null) return shadow;

    final shadowColor = switch (variant) {
      AppCircleIconButtonVariant.primary => isEnabled
          ? (isDark
              ? Colors.black.withValues(alpha: 0.42)
              : Colors.black.withValues(alpha: 0.18))
          : (isDark
              ? Colors.black.withValues(alpha: 0.26)
              : Colors.black.withValues(alpha: 0.1)),
      AppCircleIconButtonVariant.secondary => isEnabled
          ? (isDark
              ? Colors.black.withValues(alpha: 0.28)
              : Colors.black.withValues(alpha: 0.12))
          : (isDark
              ? Colors.black.withValues(alpha: 0.18)
              : Colors.black.withValues(alpha: 0.08)),
    };
    final blurRadius = switch (variant) {
      AppCircleIconButtonVariant.primary => isEnabled ? 10.0 : 8.0,
      AppCircleIconButtonVariant.secondary => isEnabled ? 8.0 : 7.0,
    };
    final spreadRadius = switch (variant) {
      AppCircleIconButtonVariant.primary => isEnabled ? 0.6 : 0.2,
      AppCircleIconButtonVariant.secondary => isEnabled ? 0.0 : -0.2,
    };

    return [
      BoxShadow(
        color: shadowColor,
        blurRadius: blurRadius,
        spreadRadius: spreadRadius,
        offset: const Offset(0, 3),
      ),
    ];
  }
}
