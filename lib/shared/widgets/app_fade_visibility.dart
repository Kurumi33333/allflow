import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_motion.dart';

class AppFadeVisibility extends StatelessWidget {
  const AppFadeVisibility({
    super.key,
    required this.visible,
    required this.child,
    this.duration = AppMotion.normal,
    this.curve = AppMotion.standard,
  });

  final bool visible;
  final Widget child;
  final Duration duration;
  final Curve curve;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: curve,
      switchOutCurve: curve,
      transitionBuilder: (child, animation) =>
          FadeTransition(opacity: animation, child: child),
      child: visible
          ? KeyedSubtree(
              key: const ValueKey('fade_visible'),
              child: child,
            )
          : const SizedBox.shrink(key: ValueKey('fade_hidden')),
    );
  }
}
