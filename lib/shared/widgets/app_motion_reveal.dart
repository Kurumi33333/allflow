import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppMotionReveal extends StatelessWidget {
  const AppMotionReveal({
    super.key,
    required this.visible,
    required this.child,
    this.preset = AppMotionPreset.spatial,
  });

  final bool visible;
  final Widget child;
  final AppMotionPreset preset;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.systemReduced(context)) {
      return visible ? child : const SizedBox.shrink();
    }

    return SingleMotionBuilder(
      motion: preset == AppMotionPreset.spatial
          ? AppMotion.revealMotion(context)
          : AppMotion.motion(context, preset),
      value: visible ? AppMotion.visibleProgress : AppMotion.hiddenProgress,
      builder: (context, progress, child) {
        if (progress <= AppMotion.hiddenProgress) {
          return const SizedBox.shrink();
        }
        final clamped = progress
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        return ClipRect(
          child: Align(
            heightFactor: clamped,
            child: Opacity(
              opacity: AppMotion.revealOpacity(clamped),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
