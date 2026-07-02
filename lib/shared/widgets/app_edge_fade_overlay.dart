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
    final alignment = switch (direction) {
      AppEdgeFadeDirection.top => Alignment.topCenter,
      AppEdgeFadeDirection.bottom => Alignment.bottomCenter,
    };
    final paddedContent = Padding(
      padding: padding ?? EdgeInsets.zero,
      child: child,
    );
    final content = fadeExtent == null
        ? paddedContent
        : IntrinsicHeight(child: paddedContent);
    if (fadeExtent == null) {
      return KeyedSubtree(
        key: containerKey,
        child: content,
      );
    }

    return SizedBox(
      key: containerKey,
      height: fadeExtent,
      child: Align(
        alignment: alignment,
        child: content,
      ),
    );
  }
}
