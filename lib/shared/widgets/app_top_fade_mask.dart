import 'package:allflow/shared/widgets/app_edge_fade.dart';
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
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: fadeHeight,
          child: IgnorePointer(
            child: DecoratedBox(
              key: contentShaderKey,
              decoration: BoxDecoration(
                gradient: AppEdgeFadeGradient.vertical(
                  direction: AppEdgeFadeDirection.top,
                  color: overlayColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
