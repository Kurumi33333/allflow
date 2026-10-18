import 'dart:async';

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
  final resolvedDuration = duration ?? AppMotion.feedbackSnackBarDuration;
  final persist = action != null && accessibleNavigation;
  messenger.hideCurrentSnackBar();
  // The capsule runs its own enter and exit springs, so the stock slide is
  // switched off.
  messenger.showSnackBar(
    SnackBar(
      // Stays fully visible for [resolvedDuration], then gets the exit
      // spring's time on top.
      duration: persist
          ? resolvedDuration
          : resolvedDuration + AppMotion.noticeExitLead,
      persist: persist,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      // The capsule's spring overshoot and shadow reach past the bar's box.
      clipBehavior: Clip.none,
      content: _AppFeedbackCapsule(
        message: message,
        action: action,
        exitAfter: persist ? null : resolvedDuration,
      ),
    ),
    snackBarAnimationStyle: AnimationStyle.noAnimation,
  );
}

abstract final class _AppFeedbackCapsuleTokens {
  static const Color lightFill = AppColors.darkTaskCardSurface;
  static const Color darkFill = Color(0xFF3A3A3C);
  static const double minHeight = 44;
  static const double enterOffset = AppSpacing.md;
}

class _AppFeedbackCapsule extends StatefulWidget {
  const _AppFeedbackCapsule({
    required this.message,
    required this.exitAfter,
    this.action,
  });

  final String message;
  final SnackBarAction? action;

  /// When to start the exit spring; null keeps the capsule until dismissed.
  final Duration? exitAfter;

  @override
  State<_AppFeedbackCapsule> createState() => _AppFeedbackCapsuleState();
}

class _AppFeedbackCapsuleState extends State<_AppFeedbackCapsule> {
  bool _visible = true;
  SnackBarClosedReason _closeReason = SnackBarClosedReason.timeout;
  Timer? _exitTimer;

  @override
  void initState() {
    super.initState();
    final exitAfter = widget.exitAfter;
    if (exitAfter != null && exitAfter > Duration.zero) {
      _exitTimer = Timer(exitAfter, _exit);
    }
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    super.dispose();
  }

  void _exit([SnackBarClosedReason reason = SnackBarClosedReason.timeout]) {
    if (!mounted || !_visible) return;
    _exitTimer?.cancel();
    _closeReason = reason;
    if (AppMotion.systemReduced(context)) {
      _remove();
      return;
    }
    setState(() => _visible = false);
  }

  void _remove() {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar(
      reason: _closeReason,
    );
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final action = widget.action;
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
                      _exit(SnackBarClosedReason.action);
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
      motion: _visible
          ? AppMotion.noticeEnterMotion(context)
          : AppMotion.noticeExitMotion(context),
      from: AppMotion.hiddenProgress,
      value: _visible ? AppMotion.visibleProgress : AppMotion.hiddenProgress,
      onAnimationStatusChanged: (status) {
        if (!_visible && (status.isCompleted || status.isDismissed)) {
          _remove();
        }
      },
      builder: (context, progress, child) {
        final clamped = progress
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        return Opacity(
          opacity: clamped,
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
