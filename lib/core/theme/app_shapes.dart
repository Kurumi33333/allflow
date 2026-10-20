import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';

abstract final class AppShapeTokens {
  const AppShapeTokens._();

  static const double cornerSmoothing = 0.65;
}

abstract final class AppShapes {
  const AppShapes._();

  static SmoothBorderRadius smoothBorderRadius(double radius) {
    return SmoothBorderRadius(
      cornerRadius: radius,
      cornerSmoothing: AppShapeTokens.cornerSmoothing,
    );
  }

  static SmoothBorderRadius smoothBorderRadiusOnly({
    double topLeft = 0,
    double topRight = 0,
    double bottomLeft = 0,
    double bottomRight = 0,
  }) {
    return SmoothBorderRadius.only(
      topLeft: _smoothRadius(topLeft),
      topRight: _smoothRadius(topRight),
      bottomLeft: _smoothRadius(bottomLeft),
      bottomRight: _smoothRadius(bottomRight),
    );
  }

  static SmoothRectangleBorder smoothRect(
    double radius, {
    BorderSide side = BorderSide.none,
  }) {
    return SmoothRectangleBorder(
      borderRadius: smoothBorderRadius(radius),
      side: side,
    );
  }

  static SmoothRectangleBorder smoothRectOnly({
    double topLeft = 0,
    double topRight = 0,
    double bottomLeft = 0,
    double bottomRight = 0,
    BorderSide side = BorderSide.none,
  }) {
    return SmoothRectangleBorder(
      borderRadius: smoothBorderRadiusOnly(
        topLeft: topLeft,
        topRight: topRight,
        bottomLeft: bottomLeft,
        bottomRight: bottomRight,
      ),
      side: side,
    );
  }

  static ShapeBorder circle({BorderSide side = BorderSide.none}) {
    return CircleBorder(side: side);
  }

  static AppSmoothInputBorder smoothInputBorder(
    double radius, {
    BorderSide side = BorderSide.none,
  }) {
    return AppSmoothInputBorder(radius: radius, borderSide: side);
  }

  static SmoothRadius _smoothRadius(double radius) {
    if (radius <= 0) return SmoothRadius.zero;
    return SmoothRadius(
      cornerRadius: radius,
      cornerSmoothing: AppShapeTokens.cornerSmoothing,
    );
  }
}

class AppSmoothInputBorder extends InputBorder {
  const AppSmoothInputBorder({
    required this.radius,
    super.borderSide = BorderSide.none,
  });

  final double radius;

  SmoothRectangleBorder get _shape {
    return AppShapes.smoothRect(radius, side: borderSide);
  }

  @override
  bool get isOutline => true;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(borderSide.width);

  @override
  AppSmoothInputBorder copyWith({BorderSide? borderSide}) {
    return AppSmoothInputBorder(
      radius: radius,
      borderSide: borderSide ?? this.borderSide,
    );
  }

  @override
  AppSmoothInputBorder scale(double t) {
    return AppSmoothInputBorder(
      radius: radius * t,
      borderSide: borderSide.scale(t),
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) {
    return _shape.getInnerPath(rect, textDirection: textDirection);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return _shape.getOuterPath(rect, textDirection: textDirection);
  }

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is AppSmoothInputBorder) {
      return AppSmoothInputBorder(
        radius: _lerpDouble(a.radius, radius, t),
        borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is AppSmoothInputBorder) {
      return AppSmoothInputBorder(
        radius: _lerpDouble(radius, b.radius, t),
        borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
      );
    }
    return super.lerpTo(b, t);
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (gapStart == null || gapExtent <= 0 || gapPercentage <= 0) {
      _shape.paint(canvas, rect, textDirection: textDirection);
      return;
    }

    final gapWidth = gapExtent * gapPercentage;
    final effectiveGapStart = textDirection == TextDirection.rtl
        ? rect.width - gapStart - gapWidth
        : gapStart;
    final gapRect = Rect.fromLTWH(
      rect.left + effectiveGapStart,
      rect.top - borderSide.width,
      gapWidth,
      borderSide.width * 2,
    );
    // Stroke the ring and clip the label's gap out, rather than subtracting paths: with the label floating
    // (focused or filled) the subtraction left the whole field painted in the border colour.
    final w = borderSide.width;
    final ring = AppShapes.smoothRect(
      (radius - w / 2).clamp(0.0, radius).toDouble(),
    ).getOuterPath(rect.deflate(w / 2), textDirection: textDirection);
    canvas.save();
    canvas.clipPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(rect.inflate(w * 2))
        ..addRect(gapRect),
    );
    canvas.drawPath(
      ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..color = borderSide.color,
    );
    canvas.restore();
  }

  double _lerpDouble(double a, double b, double t) {
    return a + (b - a) * t;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppSmoothInputBorder &&
        other.radius == radius &&
        other.borderSide == borderSide;
  }

  @override
  int get hashCode => Object.hash(radius, borderSide);
}
