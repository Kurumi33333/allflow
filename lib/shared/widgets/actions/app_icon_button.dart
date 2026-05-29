import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/shared/widgets/actions/app_action_style.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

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
    this.iconSize,
    this.buttonSize,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.shadow,
  });

  final IconData icon;
  final String tooltip;
  final String? semanticLabel;
  final VoidCallback? onPressed;
  final AppActionVariant variant;
  final AppActionSize size;
  final AppIconButtonShape shape;
  final double? iconSize;
  final double? buttonSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEnabled = onPressed != null;
    final style = _resolveStyle(isDark, isEnabled);
    final side = buttonSize ?? AppActionTokens.iconButtonSize(size);
    final resolvedShadow = shadow ?? style.boxShadow;

    final inner = AppPressableSurface(
      onPressed: onPressed,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
      backgroundColor: backgroundColor ?? style.backgroundColor,
      borderRadius: AppActionTokens.radiusForShape(shape, size),
      borderSide:
          borderColor != null ? BorderSide(color: borderColor!) : style.borderSide,
      boxShadow: null,
      overlayColor: style.overlayColor,
      constraints: BoxConstraints.tight(Size(side, side)),
      child: Icon(
        icon,
        size: iconSize ?? AppActionTokens.iconSize(size),
        color: iconColor ?? style.foregroundColor,
      ),
    );

    final decorated = resolvedShadow == null
        ? inner
        : DecoratedBox(
            decoration: BoxDecoration(
              shape:
                  shape == AppIconButtonShape.circle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: shape == AppIconButtonShape.circle
                  ? null
                  : BorderRadius.circular(
                      size == AppActionSize.sm ? AppRadius.sm : AppRadius.button,
                    ),
              boxShadow: resolvedShadow,
            ),
            child: inner,
          );

    return SizedBox(
      width: side,
      height: side,
      child: decorated,
    );
  }

  AppActionStyle _resolveStyle(bool isDark, bool isEnabled) {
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
          backgroundColor: isDark ? AppColors.darkPrimary : AppColors.primary,
          foregroundColor: Colors.white,
          boxShadow: AppShadows.tinted(
            isDark ? Colors.black : AppColors.primary,
            alpha: isDark ? 0.28 : 0.14,
          ),
          overlayColor: overlay,
        ),
      AppActionVariant.secondary => AppActionStyle(
          backgroundColor: isDark
              ? AppColors.darkSurfaceSecondary
              : AppColors.surfaceSecondary,
          foregroundColor:
              isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          boxShadow: AppShadows.tinted(
            Colors.black,
            alpha: isDark ? 0.24 : 0.08,
            blur: 14,
            y: 4,
          ),
          overlayColor: overlay,
        ),
      AppActionVariant.tertiary => AppActionStyle(
          backgroundColor: Colors.transparent,
          foregroundColor:
              isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          boxShadow: AppShadows.cardSoft,
          overlayColor: overlay,
        ),
      AppActionVariant.danger => AppActionStyle(
          backgroundColor:
              isDark ? AppColors.darkErrorSoft : AppColors.errorSoft,
          foregroundColor: isDark ? AppColors.darkError : AppColors.error,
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
