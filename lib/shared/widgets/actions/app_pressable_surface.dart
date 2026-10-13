import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:flutter/material.dart';

class AppPressableSurface extends StatelessWidget {
  const AppPressableSurface({
    super.key,
    required this.child,
    this.onPressed,
    this.onLongPress,
    this.onSecondaryTapDown,
    this.tooltip,
    this.semanticLabel,
    this.selected,
    this.padding,
    this.constraints,
    this.alignment = Alignment.center,
    this.widthFactor,
    this.backgroundColor = Colors.transparent,
    this.borderRadius,
    this.borderSide,
    this.boxShadow,
    this.overlayColor,
    this.customBorder,
    this.clipBehavior,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final GestureTapDownCallback? onSecondaryTapDown;
  final String? tooltip;
  final String? semanticLabel;
  final bool? selected;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;
  final AlignmentGeometry alignment;
  final double? widthFactor;
  final Color backgroundColor;
  final BorderRadiusGeometry? borderRadius;
  final BorderSide? borderSide;
  final List<BoxShadow>? boxShadow;
  final Color? overlayColor;
  final ShapeBorder? customBorder;
  final Clip? clipBehavior;

  @override
  Widget build(BuildContext context) {
    final hasShadow = boxShadow != null && boxShadow!.isNotEmpty;
    final hasBorder = borderSide != null;
    final hasCustomBorder = customBorder != null;
    final hasBackground = backgroundColor != Colors.transparent;

    final resolvedRadius =
        (borderRadius ?? BorderRadius.zero).resolve(Directionality.of(context));
    final shape = customBorder ??
        _shapeFromRadius(
          resolvedRadius,
          borderSide ?? BorderSide.none,
        );
    final effectiveClipBehavior = clipBehavior ??
        (customBorder != null || borderRadius != null
            ? Clip.antiAlias
            : Clip.none);

    // Lite 快路径保留无装饰结构，只创建透明 Material 供 InkWell 绘制水波纹。
    final isLite =
        !hasShadow && !hasBorder && !hasCustomBorder && !hasBackground;

    final hitTarget = ConstrainedBox(
      constraints: constraints ?? const BoxConstraints(),
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: Align(
          alignment: alignment,
          widthFactor: widthFactor,
          child: child,
        ),
      ),
    );

    Widget current;
    if (isLite) {
      current = Material(
        color: Colors.transparent,
        shape: shape,
        clipBehavior: effectiveClipBehavior,
        child: _buildInkWell(context, shape, hitTarget),
      );
    } else {
      current = Material(
        color: Colors.transparent,
        shape: shape,
        clipBehavior: effectiveClipBehavior,
        child: Ink(
          decoration: ShapeDecoration(
            color: backgroundColor,
            shape: shape,
            shadows: hasShadow ? null : boxShadow,
          ),
          child: _buildInkWell(context, shape, hitTarget),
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

    if (tooltip != null) {
      current = Tooltip(message: tooltip!, child: current);
    }

    return Semantics(
      button: true,
      enabled: onPressed != null ||
          onLongPress != null ||
          onSecondaryTapDown != null,
      selected: selected,
      label: semanticLabel ?? tooltip,
      onLongPress: onLongPress,
      child: current,
    );
  }

  InkWell _buildInkWell(
    BuildContext context,
    ShapeBorder shape,
    Widget child,
  ) {
    final inkColor = overlayColor ??
        Theme.of(context).colorScheme.onSurface.withValues(
              alpha: AppActionTokens.pressInkAlpha,
            );
    final resolvedOverlayColor = overlayColor == null
        ? WidgetStateProperty.resolveWith<Color?>((states) {
            return states.contains(WidgetState.pressed) ? inkColor : null;
          })
        : WidgetStateProperty.all(overlayColor);

    return InkWell(
      onTap: onPressed,
      onLongPress: onLongPress,
      onSecondaryTapDown: onSecondaryTapDown,
      customBorder: shape,
      splashColor: inkColor,
      overlayColor: resolvedOverlayColor,
      child: child,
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
