import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/shared/widgets/app_edge_fade.dart';
import 'package:flutter/material.dart';
import 'package:soft_edge_blur/soft_edge_blur.dart';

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
    return SoftEdgeBlur(
      edges: [
        for (final edge in resolvedEdges)
          EdgeBlur(
            type: switch (edge.direction) {
              AppEdgeFadeDirection.top => EdgeType.topEdge,
              AppEdgeFadeDirection.bottom => EdgeType.bottomEdge,
            },
            size: edge.edgeExtent,
            sigma: edge.blurSigma ?? AppPageLayoutTokens.softEdgeBlurSigma,
            tintColor: edge.tintColor,
            controlPoints: [
              ControlPoint(
                position: AppPageLayoutTokens.softEdgeVisibleStop,
                type: ControlPointType.visible,
              ),
              if (edge.visibleUntil case final visibleUntil?)
                ControlPoint(
                  position: visibleUntil,
                  type: ControlPointType.visible,
                ),
              ControlPoint(
                position: AppPageLayoutTokens.softEdgeTransparentStop,
                type: ControlPointType.transparent,
              ),
            ],
          ),
      ],
      child: child,
    );
  }
}

class AppSoftEdgeBlurEdge {
  const AppSoftEdgeBlurEdge({
    required this.direction,
    required this.edgeExtent,
    this.tintColor,
    this.visibleUntil,
    this.blurSigma,
  });

  final AppEdgeFadeDirection direction;
  final double edgeExtent;
  final Color? tintColor;
  final double? visibleUntil;
  final double? blurSigma;
}
