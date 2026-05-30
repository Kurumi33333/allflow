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

    Widget current = Material(
      color: Colors.transparent,
      shape: shape,
      clipBehavior: clipBehavior,
      child: Ink(
        decoration: ShapeDecoration(
          color: backgroundColor,
          shape: shape,
          shadows: boxShadow,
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
