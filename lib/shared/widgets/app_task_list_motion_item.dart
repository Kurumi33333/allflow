import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppTaskListMotionItem extends StatelessWidget {
  const AppTaskListMotionItem({
    super.key,
    required this.child,
    this.animate = true,
    this.visible = true,
    this.fade = true,
    this.outgoingHoldDuration,
  });

  final Widget child;
  final bool animate;
  final bool visible;
  final bool fade;
  final Duration? outgoingHoldDuration;

  @override
  Widget build(BuildContext context) {
    if (!animate || AppMotion.systemReduced(context)) {
      return visible ? child : const SizedBox.shrink();
    }

    return SingleMotionBuilder(
      motion: outgoingHoldDuration == null || visible
          ? AppMotion.taskListTransitionMotion(context)
          : Motion.curved(
              outgoingHoldDuration! +
                  AppMotion.duration(context, AppMotion.taskStateFade),
              Curves.linear,
            ),
      from: visible ? AppMotion.hiddenProgress : AppMotion.visibleProgress,
      value: visible ? AppMotion.visibleProgress : AppMotion.hiddenProgress,
      builder: (context, value, child) {
        var progress = value
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        final holdDuration = outgoingHoldDuration;
        if (!visible && holdDuration != null) {
          final fadeDuration = AppMotion.duration(
            context,
            AppMotion.taskStateFade,
          );
          final totalDuration = holdDuration + fadeDuration;
          final fadeFraction = totalDuration.inMicroseconds == 0
              ? 1.0
              : fadeDuration.inMicroseconds / totalDuration.inMicroseconds;
          progress = fadeFraction == 0
              ? 0
              : (progress / fadeFraction)
                  .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
                  .toDouble();
        }
        if (progress <= AppMotion.hiddenProgress) {
          return const SizedBox.shrink();
        }
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: progress,
            child: Opacity(
              opacity: fade
                  ? AppMotion.pageSwitchOpacity(progress)
                  : AppMotion.visibleProgress,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
