import 'package:flutter/material.dart';

class AppPressableSurface extends StatelessWidget {
  const AppPressableSurface({
    super.key,
    required this.child,
    this.onPressed,
    this.tooltip,
    this.semanticLabel,
    this.padding,
    this.constraints,
    this.alignment = Alignment.center,
    this.backgroundColor = Colors.transparent,
    this.borderRadius,
    this.borderSide,
    this.boxShadow,
    this.overlayColor,
    this.customBorder,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final String? tooltip;
  final String? semanticLabel;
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

  @override
  Widget build(BuildContext context) {
    final shape = customBorder ??
        RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.zero,
          side: borderSide ?? BorderSide.none,
        );

    final hasShadow = boxShadow != null && boxShadow!.isNotEmpty;

    Widget current = Material(
      color: Colors.transparent,
      shape: shape,
      clipBehavior: hasShadow ? Clip.none : clipBehavior,
      child: Ink(
        decoration: ShapeDecoration(
          color: backgroundColor,
          shape: shape,
          shadows: hasShadow ? null : boxShadow,
        ),
        child: InkWell(
          onTap: onPressed,
          customBorder: shape,
          overlayColor: overlayColor == null
              ? null
              : WidgetStatePropertyAll(overlayColor),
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
        decoration: BoxDecoration(
          shape: borderRadius != null ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: borderRadius,
          boxShadow: boxShadow,
        ),
        child: current,
      );
    }

    if (tooltip != null) {
      current = Tooltip(message: tooltip!, child: current);
    }

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semanticLabel ?? tooltip,
      child: current,
    );
  }
}
