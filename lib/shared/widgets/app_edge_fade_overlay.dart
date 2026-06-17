import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:flutter/material.dart';

enum AppEdgeFadeDirection { top, bottom }

class AppEdgeFadeOverlay extends StatelessWidget {
  const AppEdgeFadeOverlay({
    super.key,
    required this.direction,
    this.containerKey,
    this.surfaceColor,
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
  final EdgeInsetsGeometry? padding;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color =
        surfaceColor ?? (isDark ? AppColors.darkSurface : AppColors.background);
    final opacities = switch (direction) {
      AppEdgeFadeDirection.top => AppPageLayoutTokens.edgeFadeOpacities,
      AppEdgeFadeDirection.bottom =>
        AppPageLayoutTokens.edgeFadeOpacities.reversed.toList(),
    };

    return Container(
      key: containerKey,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            for (final opacity in opacities) color.withValues(alpha: opacity),
          ],
          stops: AppPageLayoutTokens.edgeFadeStops,
        ),
      ),
      child: child,
    );
  }
}
