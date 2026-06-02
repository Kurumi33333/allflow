import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';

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
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(cardRadius),
      side: BorderSide.none,
    );
    // Card spec: no border; use shadow token for edge separation.
    final resolvedShadow =
        shadow ?? (shadowOn ? AppShadows.surfaceCard(isDark) : null);
    final cardChild = Padding(
      padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
      child: child,
    );

    // 不使用 Clip.antiAlias：卡内 padding 内容不会画到圆角外，
    // 省掉每个卡片的 saveLayer。如果未来 child 含 InkWell splash 或溢出
    // 需要裁剪的内容，再单独包 ClipRRect。
    final materialCard = Material(
      color: backgroundColor ??
          (isDark ? AppColors.darkSurfaceRaised : AppColors.card),
      shape: cardShape,
      elevation: 0,
      shadowColor:
          shadowColor ?? const Color(0xFF1F1F26).withValues(alpha: 0.12),
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.none,
      child: onTap == null
          ? cardChild
          : GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: cardChild,
            ),
    );

    final wrappedCard = onTap == null
        ? materialCard
        : AppPressMotion(
            enabled: true,
            child: materialCard,
          );

    if (resolvedShadow != null) {
      return Container(
        margin: margin,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(cardRadius),
          boxShadow: resolvedShadow,
        ),
        child: wrappedCard,
      );
    }

    return Container(margin: margin, child: wrappedCard);
  }
}
