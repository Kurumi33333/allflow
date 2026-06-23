import 'dart:math' as math;

import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:flutter/material.dart';

enum AppEdgeFadeDirection { top, bottom }

abstract final class AppEdgeFadeGradient {
  const AppEdgeFadeGradient._();

  static LinearGradient vertical({
    required AppEdgeFadeDirection direction,
    required Color color,
    double stopScale = 1,
  }) {
    return _vertical(
      direction: direction,
      color: color,
      stopScale: stopScale,
    );
  }

  static LinearGradient _vertical({
    required AppEdgeFadeDirection direction,
    required Color color,
    double stopScale = 1,
  }) {
    final opacities = direction == AppEdgeFadeDirection.bottom
        ? AppPageLayoutTokens.edgeFadeCurveOpacities
        : AppPageLayoutTokens.edgeFadeCurveOpacities.reversed;
    final opacityPower = direction == AppEdgeFadeDirection.top
        ? AppPageLayoutTokens.topFadeOpacityPower
        : 1.0;

    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        for (final opacity in opacities)
          color.withValues(
            alpha: math.pow(opacity, opacityPower).toDouble(),
          ),
      ],
      stops: [
        for (final stop in AppPageLayoutTokens.edgeFadeCurveStops)
          stopScale * stop,
      ],
    );
  }
}
