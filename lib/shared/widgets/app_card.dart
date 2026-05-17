import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.radius,
    this.onTap,
    this.showShadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? radius;
  final VoidCallback? onTap;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardRadius = radius ?? AppRadius.card;
    final decoration = BoxDecoration(
      color: backgroundColor ??
          (isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised),
      borderRadius: BorderRadius.circular(cardRadius),
      border: Border.all(
        color: borderColor ??
            (isDark
                ? AppColors.darkBorder
                : AppColors.border.withValues(alpha: 0.7)),
      ),
      boxShadow: showShadow && !isDark
          ? [
              BoxShadow(
                color: const Color(0xFF1F1F26).withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ]
          : null,
    );

    final content = Container(
      decoration: decoration,
      child: Padding(
        padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
        child: child,
      ),
    );

    if (onTap == null) {
      return Container(margin: margin, child: content);
    }

    return Container(
      margin: margin,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(cardRadius),
          child: content,
        ),
      ),
    );
  }
}
