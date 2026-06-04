import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppTaskListMotionItem extends StatelessWidget {
  const AppTaskListMotionItem({
    super.key,
    required this.child,
    this.animate = true,
  });

  final Widget child;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    if (!animate || AppMotion.systemReduced(context)) {
      return child;
    }

    return SingleMotionBuilder(
      motion: AppMotion.taskRevealMotion(context),
      from: AppMotion.hiddenProgress,
      value: AppMotion.visibleProgress,
      builder: (context, scale, child) {
        final progress = scale
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        final itemScale = AppMotion.taskCompleteScale +
            (AppMotion.restScale - AppMotion.taskCompleteScale) * progress;
        return Opacity(
          opacity: AppMotion.pageSwitchOpacity(progress),
          child: Transform.scale(
            scale: itemScale,
            alignment: Alignment.center,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
