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
    final opacities = direction == AppEdgeFadeDirection.bottom
        ? AppPageLayoutTokens.edgeFadeCurveOpacities
        : AppPageLayoutTokens.edgeFadeCurveOpacities.reversed;

    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        for (final opacity in opacities) color.withValues(alpha: opacity),
      ],
      stops: [
        for (final stop in AppPageLayoutTokens.edgeFadeCurveStops)
          stopScale * stop,
      ],
    );
  }
}
