import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_task_stack_tokens.dart';
import 'package:flutter/material.dart';

class StackCardsFlowDelegate extends FlowDelegate {
  StackCardsFlowDelegate({
    required this.progress,
    required this.itemCount,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final int itemCount;

  @override
  BoxConstraints getConstraintsForChild(
    int i,
    BoxConstraints constraints,
  ) {
    return BoxConstraints.tightFor(width: constraints.maxWidth);
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final rawProgress = progress.value;
    final opacityProgress = rawProgress
        .clamp(
          AppMotion.hiddenProgress,
          AppMotion.visibleProgress,
        )
        .toDouble();
    for (var index = itemCount - 1; index >= 0; index -= 1) {
      final collapsed = collapsedPoseFor(index);
      final expanded = expandedPoseFor(index);
      final top = stackLerp(collapsed.top, expanded.top, rawProgress);
      final scale = stackLerp(collapsed.scale, expanded.scale, rawProgress);
      final opacity =
          stackLerp(collapsed.opacity, expanded.opacity, opacityProgress).clamp(
        AppMotion.hiddenProgress,
        AppMotion.visibleProgress,
      );
      final childWidth =
          context.getChildSize(index)?.width ?? context.size.width;
      final horizontalInset = (context.size.width - childWidth * scale) / 2;
      final transform = Matrix4.identity()
        ..translateByDouble(horizontalInset, top, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
      context.paintChild(
        index,
        transform: transform,
        opacity: opacity.toDouble(),
      );
    }
  }

  @override
  bool shouldRepaint(covariant StackCardsFlowDelegate oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.itemCount != itemCount;
  }
}

class StackCardPose {
  const StackCardPose({
    required this.top,
    required this.scale,
    required this.opacity,
  });

  final double top;
  final double scale;
  final double opacity;

  @override
  bool operator ==(Object other) {
    return other is StackCardPose &&
        other.top == top &&
        other.scale == scale &&
        other.opacity == opacity;
  }

  @override
  int get hashCode => Object.hash(top, scale, opacity);
}

StackCardPose expandedPoseFor(int index) {
  return StackCardPose(
    top: AppTaskStackTokens.expandedItemStride * index,
    scale: AppMotion.restScale,
    opacity: AppMotion.visibleProgress,
  );
}

StackCardPose collapsedPoseFor(int index) {
  return StackCardPose(
    top: collapsedTopFor(index),
    scale: collapsedScaleFor(index),
    opacity: collapsedOpacityFor(index),
  );
}

double collapsedTopFor(int index) {
  final visibleIndex = visibleStackIndexFor(index);
  return AppTaskStackTokens.backCardOffset * visibleIndex;
}

double collapsedScaleFor(int index) {
  return switch (visibleStackIndexFor(index)) {
    0 => AppMotion.restScale,
    1 => AppTaskStackTokens.secondCardScale,
    _ => AppTaskStackTokens.thirdCardScale,
  };
}

double collapsedOpacityFor(int index) {
  if (index >= AppTaskStackTokens.maxCollapsedItems) {
    return AppMotion.hiddenProgress;
  }
  return switch (index) {
    0 => AppMotion.visibleProgress,
    1 => AppTaskStackTokens.secondCardOpacity,
    _ => AppTaskStackTokens.thirdCardOpacity,
  };
}

int visibleStackIndexFor(int index) {
  return index.clamp(0, AppTaskStackTokens.maxCollapsedItems - 1);
}

double collapsedHeight(int itemCount) {
  if (itemCount <= 0) return AppMotion.hiddenProgress;
  final visibleCount = itemCount.clamp(1, AppTaskStackTokens.maxCollapsedItems);
  return AppTaskStackTokens.expandedItemStride +
      AppTaskStackTokens.backCardOffset * (visibleCount - 1);
}

double expandedHeight(int itemCount) {
  return AppTaskStackTokens.expandedItemStride * itemCount;
}

double stackLerp(double begin, double end, double progress) {
  return begin + (end - begin) * progress;
}
