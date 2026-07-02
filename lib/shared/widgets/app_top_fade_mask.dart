import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/shared/widgets/app_edge_fade.dart';
import 'package:allflow/shared/widgets/app_soft_edge_blur.dart';
import 'package:flutter/material.dart';

class AppTopFadeMask extends StatelessWidget {
  const AppTopFadeMask({
    super.key,
    required this.fadeHeight,
    required this.child,
    this.backgroundColor,
  });

  static const scaffoldKey = ValueKey('app-top-fade-mask-scaffold');
  static const contentShaderKey = ValueKey('app-top-fade-content-shader');

  final double fadeHeight;
  final Widget child;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final overlayColor =
        backgroundColor ?? Theme.of(context).scaffoldBackgroundColor;
    return KeyedSubtree(
      key: contentShaderKey,
      child: AppSoftEdgeBlur(
        direction: AppEdgeFadeDirection.top,
        edgeExtent: fadeHeight,
        tintColor: overlayColor.withValues(
          alpha: AppPageLayoutTokens.softEdgeTintAlpha,
        ),
        child: child,
      ),
    );
  }
}
