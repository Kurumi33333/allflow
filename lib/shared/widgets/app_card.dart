import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.shadow,
    this.shadowColor,
    this.borderRadius,
    this.radius,
    this.onTap,
    this.showShadow = true,
    this.shadowEnabled,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final List<BoxShadow>? shadow;
  final Color? shadowColor;
  final double? borderRadius;
  final double? radius;
  final VoidCallback? onTap;
  final bool showShadow;
  final bool? shadowEnabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardRadius = borderRadius ?? radius ?? AppRadius.card;
    final shadowOn = shadowEnabled ?? showShadow;
    final cardShape = AppShapes.smoothRect(cardRadius);
    // Card spec: no border; use shadow token for edge separation.
    final resolvedShadow =
        shadow ?? (shadowOn ? AppShadows.surfaceCard(isDark) : null);
    final cardChild = Padding(
      padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
      child: child,
    );

    // 普通卡片不裁剪内容；可点击卡片只裁切 InkWell 水波纹到卡片形状。
    final cardBackground = backgroundColor ??
        (isDark ? AppColors.darkSurfaceRaised : AppColors.card);
    final wrappedCard = onTap == null
        ? Material(
            color: cardBackground,
            shape: cardShape,
            elevation: 0,
            shadowColor:
                shadowColor ?? const Color(0xFF1F1F26).withValues(alpha: 0.12),
            surfaceTintColor: Colors.transparent,
            clipBehavior: Clip.none,
            child: cardChild,
          )
        : AppPressableSurface(
            onPressed: onTap,
            backgroundColor: cardBackground,
            customBorder: cardShape,
            clipBehavior: Clip.antiAlias,
            child: cardChild,
          );

    if (resolvedShadow != null) {
      return Container(
        margin: margin,
        decoration: ShapeDecoration(
          shape: AppShapes.smoothRect(cardRadius),
          shadows: resolvedShadow,
        ),
        child: wrappedCard,
      );
    }

    return Container(margin: margin, child: wrappedCard);
  }
}
