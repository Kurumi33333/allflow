import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/shared/widgets/app_edge_fade.dart';
import 'package:flutter/material.dart';

export 'package:allflow/shared/widgets/app_edge_fade.dart'
    show AppEdgeFadeDirection;

class AppEdgeFadeOverlay extends StatelessWidget {
  const AppEdgeFadeOverlay({
    super.key,
    required this.direction,
    this.containerKey,
    this.surfaceColor,
    this.fadeExtent,
    this.padding,
    this.child,
  });

  static const appBarKey = ValueKey('app-edge-fade-overlay-app-bar');
  static const scaffoldKey = ValueKey('app-edge-fade-overlay-scaffold');
  static const reviewDraftsBottomKey =
      ValueKey('app-edge-fade-overlay-review-drafts-bottom');

  final AppEdgeFadeDirection direction;
  final Key? containerKey;
  final Color? surfaceColor;
  final double? fadeExtent;
  final EdgeInsetsGeometry? padding;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color =
        surfaceColor ?? (isDark ? AppColors.darkSurface : AppColors.background);
    final decoration = BoxDecoration(
      gradient: AppEdgeFadeGradient.vertical(
        direction: direction,
        color: color,
      ),
    );
    if (fadeExtent == null) {
      return Container(
        key: containerKey,
        padding: padding,
        decoration: decoration,
        child: child,
      );
    }

    return SizedBox(
      key: containerKey,
      height: fadeExtent,
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(decoration: decoration),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Padding(
              padding: padding ?? EdgeInsets.zero,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
