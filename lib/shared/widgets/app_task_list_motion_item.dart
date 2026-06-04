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
  });

  final Widget child;
  final bool animate;
  final bool visible;
  final bool fade;

  @override
  Widget build(BuildContext context) {
    if (!animate || AppMotion.systemReduced(context)) {
      return visible ? child : const SizedBox.shrink();
    }

    return SingleMotionBuilder(
      motion: AppMotion.taskListTransitionMotion(context),
      from: visible ? AppMotion.hiddenProgress : AppMotion.visibleProgress,
      value: visible ? AppMotion.visibleProgress : AppMotion.hiddenProgress,
      builder: (context, value, child) {
        final progress = value
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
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
