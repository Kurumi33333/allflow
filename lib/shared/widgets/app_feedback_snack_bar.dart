import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

void showAppFeedbackSnackBar(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  Duration? duration,
}) {
  _show(
    ScaffoldMessenger.of(context),
    message,
    action: action,
    duration: duration,
    accessibleNavigation: MediaQuery.accessibleNavigationOf(context),
  );
}

/// Same as [showAppFeedbackSnackBar], for callers that captured the messenger
/// before an `await`.
///
/// The feedback renders as a floating capsule that hugs its text; [action]
/// becomes a tinted label inside the capsule.
void showAppFeedbackSnackBarOn(
  ScaffoldMessengerState messenger,
  String message, {
  SnackBarAction? action,
  Duration? duration,
}) {
  _show(
    messenger,
    message,
    action: action,
    duration: duration,
    accessibleNavigation: MediaQuery.accessibleNavigationOf(messenger.context),
  );
}

void _show(
  ScaffoldMessengerState messenger,
  String message, {
  required SnackBarAction? action,
  required Duration? duration,
  required bool accessibleNavigation,
}) {
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: duration ?? AppMotion.feedbackSnackBarDuration,
      persist: action != null && accessibleNavigation,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      content: _AppFeedbackCapsule(message: message, action: action),
    ),
  );
}

abstract final class _AppFeedbackCapsuleTokens {
  static const Color lightFill = AppColors.darkTaskCardSurface;
  static const Color darkFill = Color(0xFF3A3A3C);
  static const double minHeight = 44;
  static const double enterOffset = AppSpacing.md;
}

class _AppFeedbackCapsule extends StatelessWidget {
  const _AppFeedbackCapsule({required this.message, this.action});

  final String message;
  final SnackBarAction? action;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final action = this.action;
    final capsule = Center(
      heightFactor: 1,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: isDark
              ? _AppFeedbackCapsuleTokens.darkFill
              : _AppFeedbackCapsuleTokens.lightFill,
          shape: const StadiumBorder(),
          shadows: AppShadows.surfaceCard(isDark),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: _AppFeedbackCapsuleTokens.minHeight,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.lg,
              end: action == null ? AppSpacing.lg : AppSpacing.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      message,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ),
                ),
                if (action != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  AppPressableSurface(
                    onPressed: () {
                      action.onPressed();
                      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar(
                        reason: SnackBarClosedReason.action,
                      );
                    },
                    semanticLabel: action.label,
                    customBorder: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      action.label,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.darkPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (AppMotion.systemReduced(context)) return capsule;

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
          child: Transform.translate(
            offset: Offset(
              0,
              _AppFeedbackCapsuleTokens.enterOffset * (1 - progress),
            ),
            child: Transform.scale(
              scale: AppMotion.feedbackSnackBarEnterScale +
                  (AppMotion.restScale - AppMotion.feedbackSnackBarEnterScale) *
                      progress,
              child: child,
            ),
          ),
        );
      },
      child: capsule,
    );
  }
}
