import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_action_style.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppActionVariant.primary,
    this.size = AppActionSize.lg,
    this.leading,
    this.trailing,
    this.expand = true,
    this.loading = false,
    this.backgroundColor,
    this.radius,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppActionVariant variant;
  final AppActionSize size;
  final Widget? leading;
  final Widget? trailing;
  final bool expand;
  final bool loading;
  final Color? backgroundColor;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors.of(context);
    final style = _resolveStyle(
      isDark,
      onPressed != null && !loading,
      colors,
    );
    final height = AppActionTokens.buttonHeight(size);

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(style.foregroundColor),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (leading != null) ...[
          IconTheme(
            data: IconThemeData(
              color: style.foregroundColor,
              size: AppActionTokens.iconSize(size),
            ),
            child: leading!,
          ),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.button.copyWith(color: style.foregroundColor),
          ),
        ),
        if (!loading && trailing != null) ...[
          const SizedBox(width: 8),
          IconTheme(
            data: IconThemeData(
              color: style.foregroundColor,
              size: AppActionTokens.iconSize(size),
            ),
            child: trailing!,
          ),
        ],
      ],
    );

    final button = AppPressableSurface(
      onPressed: loading ? null : onPressed,
      backgroundColor: backgroundColor ?? style.backgroundColor,
      customBorder: AppShapes.smoothRect(
        radius ?? AppActionTokens.buttonRadius(size),
        side: style.borderSide ?? BorderSide.none,
      ),
      overlayColor: style.overlayColor,
      constraints: BoxConstraints(minHeight: height),
      padding: AppActionTokens.buttonPadding(size),
      clipBehavior: Clip.antiAlias,
      pressScale: AppMotion.actionPressScale,
      pressMotionBuilder: AppMotion.actionPressMotion,
      child: content,
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  AppActionStyle _resolveStyle(
    bool isDark,
    bool isEnabled,
    AppColorsExtension colors,
  ) {
    if (!isEnabled) {
      return AppActionStyle(
        backgroundColor: AppColors.disabled,
        foregroundColor: AppColors.disabledText,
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
          backgroundColor: isDark
              ? AppColors.darkSurfaceSecondary
              : AppColors.surfaceSecondary,
          foregroundColor:
              isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          overlayColor: overlay,
        ),
      AppActionVariant.danger => AppActionStyle(
          backgroundColor: colors.error,
          foregroundColor: Colors.white,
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
