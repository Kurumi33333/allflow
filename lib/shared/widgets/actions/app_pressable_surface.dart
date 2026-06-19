import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

enum AppPressFeedback {
  motion,
  none,
}

class AppPressableSurface extends StatelessWidget {
  const AppPressableSurface({
    super.key,
    required this.child,
    this.onPressed,
    this.tooltip,
    this.semanticLabel,
    this.selected,
    this.padding,
    this.constraints,
    this.alignment = Alignment.center,
    this.backgroundColor = Colors.transparent,
    this.borderRadius,
    this.borderSide,
    this.boxShadow,
    this.overlayColor,
    this.customBorder,
    this.clipBehavior = Clip.none,
    this.pressScale,
    this.pressOpacity,
    this.pressMotionBuilder,
    this.pressFeedback = AppPressFeedback.motion,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final String? tooltip;
  final String? semanticLabel;
  final bool? selected;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;
  final AlignmentGeometry alignment;
  final Color backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final BorderSide? borderSide;
  final List<BoxShadow>? boxShadow;
  final Color? overlayColor;
  final ShapeBorder? customBorder;
  final Clip clipBehavior;
  final double? pressScale;
  final double? pressOpacity;
  final Motion Function(BuildContext context)? pressMotionBuilder;
  final AppPressFeedback pressFeedback;

  @override
  Widget build(BuildContext context) {
    final hasShadow = boxShadow != null && boxShadow!.isNotEmpty;
    final hasBorder = borderSide != null;
    final hasCustomBorder = customBorder != null;
    final hasBackground = backgroundColor != Colors.transparent;
    final hasOverlay =
        overlayColor != null && overlayColor != Colors.transparent;

    // Lite 快路径：当本组件仅作为命中目标（无可见装饰）时，
    // 跳过 Material + Ink 双层，省去 _RenderInkFeatures 层和每帧 Ink 重绘。
    // 列表中大量"透明背景行点击"场景可借此把 widget 深度从 ~28 降到 ~21。
    final isLite = !hasShadow &&
        !hasBorder &&
        !hasCustomBorder &&
        !hasBackground &&
        !hasOverlay;

    Widget current;
    if (isLite) {
      current = GestureDetector(
        onTap: onPressed,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: constraints ?? const BoxConstraints(),
          child: Padding(
            padding: padding ?? EdgeInsets.zero,
            child: Align(alignment: alignment, child: child),
          ),
        ),
      );
    } else {
      final resolvedRadius = (borderRadius ?? BorderRadius.zero)
          .resolve(Directionality.of(context));
      final shape = customBorder ??
          _shapeFromRadius(
            resolvedRadius,
            borderSide ?? BorderSide.none,
          );

      current = Material(
        color: Colors.transparent,
        shape: shape,
        clipBehavior: hasShadow ? Clip.none : clipBehavior,
        child: Ink(
          decoration: ShapeDecoration(
            color: backgroundColor,
            shape: shape,
            shadows: hasShadow ? null : boxShadow,
          ),
          child: GestureDetector(
            onTap: onPressed,
            behavior: HitTestBehavior.opaque,
            child: ConstrainedBox(
              constraints: constraints ?? const BoxConstraints(),
              child: Padding(
                padding: padding ?? EdgeInsets.zero,
                child: Align(alignment: alignment, child: child),
              ),
            ),
          ),
        ),
      );

      if (hasShadow) {
        current = DecoratedBox(
          decoration: ShapeDecoration(
            shape: customBorder ??
                _shapeFromRadius(
                  resolvedRadius,
                  BorderSide.none,
                ),
            shadows: boxShadow,
          ),
          child: current,
        );
      }
    }

    if (onPressed != null && pressFeedback == AppPressFeedback.motion) {
      current = AppPressMotion(
        pressScale: pressScale ?? AppMotion.pressScale,
        pressOpacity: pressOpacity ?? AppMotion.pressOpacity,
        motionBuilder: pressMotionBuilder,
        child: current,
      );
    }

    if (tooltip != null) {
      current = Tooltip(message: tooltip!, child: current);
    }

    return Semantics(
      button: true,
      enabled: onPressed != null,
      selected: selected,
      label: semanticLabel ?? tooltip,
      child: current,
    );
  }

  ShapeBorder _shapeFromRadius(
    BorderRadius radius,
    BorderSide side,
  ) {
    final topLeft = radius.topLeft;
    if (topLeft == radius.topRight &&
        topLeft == radius.bottomLeft &&
        topLeft == radius.bottomRight) {
      return AppShapes.smoothRect(topLeft.x, side: side);
    }

    return AppShapes.smoothRectOnly(
      topLeft: radius.topLeft.x,
      topRight: radius.topRight.x,
      bottomLeft: radius.bottomLeft.x,
      bottomRight: radius.bottomRight.x,
      side: side,
    );
  }
}
