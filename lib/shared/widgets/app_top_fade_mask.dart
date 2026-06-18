import 'package:allflow/shared/widgets/app_edge_fade.dart';
import 'package:flutter/material.dart';

class AppTopFadeMask extends StatelessWidget {
  const AppTopFadeMask({
    super.key,
    required this.fadeHeight,
    required this.child,
  });

  static const scaffoldKey = ValueKey('app-top-fade-mask-scaffold');
  static const contentShaderKey = ValueKey('app-top-fade-content-shader');

  final double fadeHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      key: contentShaderKey,
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) {
        final fadeStop = (fadeHeight / rect.height).clamp(0.0, 1.0);
        return AppEdgeFadeGradient.vertical(
          direction: AppEdgeFadeDirection.bottom,
          color: Colors.black,
          stopScale: fadeStop,
        ).createShader(rect);
      },
      child: child,
    );
  }
}
