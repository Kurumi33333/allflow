import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/shared/widgets/actions/app_action_style.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.semanticLabel,
    this.onPressed,
    this.variant = AppActionVariant.secondary,
    this.size = AppActionSize.md,
    this.shape = AppIconButtonShape.circle,
    this.iconWidget,
    this.iconSize,
    this.buttonSize,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.shadow,
    this.shadowEnabled = true,
    this.pressScale,
    this.pressOpacity,
    this.pressMotionBuilder,
  });

  final IconData icon;
  final String tooltip;
  final String? semanticLabel;
  final VoidCallback? onPressed;
  final AppActionVariant variant;
  final AppActionSize size;
  final AppIconButtonShape shape;
  final Widget? iconWidget;
  final double? iconSize;
  final double? buttonSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final List<BoxShadow>? shadow;
  final bool shadowEnabled;
  final double? pressScale;
  final double? pressOpacity;
  final Motion Function(BuildContext context)? pressMotionBuilder;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEnabled = onPressed != null;
    final style = _resolveStyle(isDark, isEnabled, AppColors.of(context));
    final side = buttonSize ?? AppActionTokens.iconButtonSize(size);
    final resolvedShadow = shadow ??
        (shadowEnabled && shape == AppIconButtonShape.circle
            ? AppShadows.iconActionSurface(isDark)
            : style.boxShadow);
    final resolvedIconSize = iconSize ?? AppActionTokens.iconSize(size);
    final resolvedIconColor = iconColor ?? style.foregroundColor;
    final resolvedBorderSide = borderColor != null
        ? BorderSide(color: borderColor!)
        : style.borderSide ?? BorderSide.none;

    final iconContent = iconWidget != null
        ? ExcludeSemantics(child: iconWidget!)
        : Icon(
            icon,
            size: resolvedIconSize,
            color: resolvedIconColor,
          );

    final inner = AppPressableSurface(
      onPressed: onPressed,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
      backgroundColor: backgroundColor ?? style.backgroundColor,
      customBorder: AppActionTokens.borderForShape(
        shape,
        size,
        side: resolvedBorderSide,
      ),
      boxShadow: null,
      overlayColor: style.overlayColor,
      constraints: BoxConstraints.tight(Size(side, side)),
      pressScale: pressScale,
      pressOpacity: pressOpacity,
      pressMotionBuilder: pressMotionBuilder,
      child: IconTheme.merge(
        data: IconThemeData(
          size: resolvedIconSize,
          color: resolvedIconColor,
        ),
        child: DefaultTextStyle.merge(
          style: TextStyle(
            fontSize: resolvedIconSize,
            height: 1,
            color: resolvedIconColor,
          ),
          child: iconContent,
        ),
      ),
    );

    final decorated = resolvedShadow == null
        ? inner
        : DecoratedBox(
            decoration: ShapeDecoration(
              shape: shape == AppIconButtonShape.circle
                  ? AppShapes.circle()
                  : AppShapes.smoothRect(
                      size == AppActionSize.sm
                          ? AppRadius.sm
                          : AppRadius.button,
                    ),
              shadows: resolvedShadow,
            ),
            child: inner,
          );

    return SizedBox(
      width: side,
      height: side,
      child: decorated,
    );
  }

  AppActionStyle _resolveStyle(
    bool isDark,
    bool isEnabled,
    AppColorsExtension colors,
  ) {
    if (!isEnabled) {
      return AppActionStyle(
        backgroundColor:
            isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
        foregroundColor:
            isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
      );
    }

    final overlay = Colors.black.withValues(alpha: isDark ? 0.14 : 0.06);

    return switch (variant) {
      AppActionVariant.primary => AppActionStyle(
          backgroundColor: colors.primary,
          foregroundColor: Colors.white,
          overlayColor: overlay,
        ),
      AppActionVariant.secondary => AppActionStyle(
          backgroundColor: isDark
              ? AppColors.darkSurfaceSecondary
              : AppColors.surfaceSecondary,
          foregroundColor:
              isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          overlayColor: overlay,
        ),
      AppActionVariant.tertiary => AppActionStyle(
          backgroundColor: Colors.transparent,
          foregroundColor:
              isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          overlayColor: overlay,
        ),
      AppActionVariant.danger => AppActionStyle(
          backgroundColor: isDark
              ? AppColors.darkSurfaceSecondary
              : AppColors.surfaceSecondary,
          foregroundColor: colors.error,
          overlayColor: overlay,
        ),
      AppActionVariant.neutral => AppActionStyle(
          backgroundColor:
              isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted,
          foregroundColor:
              isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
          overlayColor: overlay,
        ),
    };
  }
}
