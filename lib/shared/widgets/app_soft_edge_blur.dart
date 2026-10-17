import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/shared/widgets/app_edge_fade.dart';
import 'package:flutter/material.dart';

/// Fades the top and/or bottom edge of [child] into a tint so content
/// scrolling under the chrome dissolves toward the screen edge.
///
/// This used to blur the edge with soft_edge_blur, which re-rendered the whole
/// scroll view into an offscreen image every frame. A scroll benchmark ran
/// about three times as many frames with the tint alone, so the edge is now a
/// plain gradient over the untouched child.
class AppSoftEdgeBlur extends StatelessWidget {
  const AppSoftEdgeBlur({
    super.key,
    required this.direction,
    required this.child,
    required this.edgeExtent,
    this.tintColor,
    this.visibleUntil,
  }) : edges = null;

  const AppSoftEdgeBlur.edges({
    super.key,
    required this.edges,
    required this.child,
  })  : direction = null,
        edgeExtent = null,
        tintColor = null,
        visibleUntil = null;

  final AppEdgeFadeDirection? direction;
  final Widget child;
  final double? edgeExtent;
  final Color? tintColor;
  final double? visibleUntil;
  final List<AppSoftEdgeBlurEdge>? edges;

  @override
  Widget build(BuildContext context) {
    final resolvedEdges = edges ??
        [
          AppSoftEdgeBlurEdge(
            direction: direction!,
            edgeExtent: edgeExtent!,
            tintColor: tintColor,
            visibleUntil: visibleUntil,
          ),
        ];
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        for (final edge in resolvedEdges)
          if (edge.edgeExtent > 0 && edge.tintColor != null)
            Positioned(
              left: 0,
              right: 0,
              top: edge.direction == AppEdgeFadeDirection.top ? 0 : null,
              bottom: edge.direction == AppEdgeFadeDirection.bottom ? 0 : null,
              height: edge.edgeExtent,
              child: IgnorePointer(child: _EdgeTint(edge: edge)),
            ),
      ],
    );
  }
}

class _EdgeTint extends StatelessWidget {
  const _EdgeTint({required this.edge});

  final AppSoftEdgeBlurEdge edge;

  @override
  Widget build(BuildContext context) {
    final atTop = edge.direction == AppEdgeFadeDirection.top;
    final tint = edge.tintColor!;
    final solid = (edge.visibleUntil ?? AppPageLayoutTokens.softEdgeVisibleStop)
        .clamp(0.0, AppPageLayoutTokens.softEdgeTransparentStop);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: atTop ? Alignment.topCenter : Alignment.bottomCenter,
          end: atTop ? Alignment.bottomCenter : Alignment.topCenter,
          colors: [tint, tint, tint.withValues(alpha: 0)],
          stops: [0, solid, AppPageLayoutTokens.softEdgeTransparentStop],
        ),
      ),
    );
  }
}

class AppSoftEdgeBlurEdge {
  const AppSoftEdgeBlurEdge({
    required this.direction,
    required this.edgeExtent,
    this.tintColor,
    this.visibleUntil,
  });

  final AppEdgeFadeDirection direction;
  final double edgeExtent;
  final Color? tintColor;
  final double? visibleUntil;
}
