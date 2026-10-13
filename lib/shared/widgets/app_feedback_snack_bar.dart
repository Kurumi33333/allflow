import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

void showAppFeedbackSnackBar(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  Duration? duration,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: duration ?? AppMotion.feedbackSnackBarDuration,
      persist: action != null && MediaQuery.accessibleNavigationOf(context),
      content: _AppFeedbackSnackBarContent(message: message),
      action: action,
    ),
  );
}

class _AppFeedbackSnackBarContent extends StatelessWidget {
  const _AppFeedbackSnackBarContent({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.systemReduced(context)) {
      return Text(message);
    }

    return SingleMotionBuilder(
      motion: AppMotion.motion(context, AppMotionPreset.effect),
      from: AppMotion.hiddenProgress,
      value: AppMotion.visibleProgress,
      builder: (context, progress, child) {
        final clamped = progress
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        return Opacity(
          opacity: AppMotion.pageSwitchOpacity(clamped),
          child: Transform.scale(
            alignment: Alignment.centerLeft,
            scale: AppMotion.feedbackSnackBarEnterScale +
                (AppMotion.restScale - AppMotion.feedbackSnackBarEnterScale) *
                    clamped,
            child: child,
          ),
        );
      },
      child: Text(message),
    );
  }
}
