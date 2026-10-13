import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppMotionOpacityValue extends StatelessWidget {
  const AppMotionOpacityValue({
    super.key,
    required this.value,
    required this.child,
  });

  final double value;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: value
          .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
          .toDouble(),
      child: child,
    );
  }
}

class AppMotionOpacity extends StatelessWidget {
  const AppMotionOpacity({
    super.key,
    required this.visible,
    required this.child,
    this.preset = AppMotionPreset.effect,
  });

  final bool visible;
  final Widget child;
  final AppMotionPreset preset;

  @override
  Widget build(BuildContext context) {
    final target =
        visible ? AppMotion.visibleProgress : AppMotion.hiddenProgress;
    if (AppMotion.reduced(context)) {
      return Opacity(opacity: target, child: child);
    }

    return SingleMotionBuilder(
      motion: AppMotion.motion(context, preset),
      value: target,
      builder: (context, opacity, child) {
        return Opacity(
          opacity: opacity.clamp(
            AppMotion.hiddenProgress,
            AppMotion.visibleProgress,
          ),
          child: child,
        );
      },
      child: child,
    );
  }
}
