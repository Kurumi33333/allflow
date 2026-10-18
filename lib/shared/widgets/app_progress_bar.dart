import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

/// A thin rounded progress track whose fill springs to each new [value].
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    required this.color,
    required this.trackColor,
    required this.height,
  });

  final double value;
  final Color color;
  final Color trackColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final shape = AppShapes.smoothRect(height / 2);
    return Semantics(
      value: '${(value.clamp(0.0, 1.0) * 100).round()}%',
      child: SizedBox(
        height: height,
        child: DecoratedBox(
          decoration: ShapeDecoration(color: trackColor, shape: shape),
          child: SingleMotionBuilder(
            motion: AppMotion.motion(context, AppMotionPreset.spatial),
            value: value.clamp(0.0, 1.0).toDouble(),
            builder: (context, progress, child) => Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              child: FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0).toDouble(),
                heightFactor: 1,
                child: child,
              ),
            ),
            child: DecoratedBox(
              decoration: ShapeDecoration(color: color, shape: shape),
            ),
          ),
        ),
      ),
    );
  }
}
