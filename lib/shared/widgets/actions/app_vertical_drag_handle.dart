import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Gives [child] a slightly larger touch area that reports vertical drags in
/// global coordinates, while plain taps still fall through to the row behind
/// it. Used for slide-to-select style gestures.
class AppVerticalDragHandle extends StatelessWidget {
  const AppVerticalDragHandle({
    super.key,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.child,
  });

  final ValueChanged<Offset> onStart;
  final ValueChanged<Offset> onUpdate;
  final VoidCallback onEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (details) => onStart(details.globalPosition),
      onVerticalDragUpdate: (details) => onUpdate(details.globalPosition),
      onVerticalDragEnd: (_) => onEnd(),
      onVerticalDragCancel: onEnd,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: child,
      ),
    );
  }
}
