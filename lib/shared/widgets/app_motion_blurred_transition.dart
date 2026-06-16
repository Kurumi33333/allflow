import 'dart:ui';

import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppMotionBlurredTransition extends StatefulWidget {
  const AppMotionBlurredTransition({
    super.key,
    required this.transitionKey,
    required this.child,
    this.alignment = AlignmentDirectional.topStart,
    this.forceBlur = false,
  });

  final Object transitionKey;
  final Widget child;
  final AlignmentGeometry alignment;
  final bool forceBlur;

  @override
  State<AppMotionBlurredTransition> createState() =>
      _AppMotionBlurredTransitionState();
}

class _AppMotionBlurredTransitionState
    extends State<AppMotionBlurredTransition> {
  Widget? _previousChild;
  Object? _previousTransitionKey;
  int _transitionVersion = 0;

  @override
  void initState() {
    super.initState();
    _previousTransitionKey = widget.transitionKey;
  }

  @override
  void didUpdateWidget(covariant AppMotionBlurredTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.transitionKey == oldWidget.transitionKey) return;
    _previousChild = oldWidget.child;
    _previousTransitionKey = oldWidget.transitionKey;
    _transitionVersion += 1;
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context) || _previousTransitionKey == null) {
      return widget.child;
    }

    final fadeOnly =
        !widget.forceBlur && AppMotion.reduceExpensiveEffects(context);

    return SingleMotionBuilder(
      key: ValueKey(_transitionVersion),
      motion: AppMotion.motion(context, AppMotionPreset.effect),
      from: AppMotion.hiddenProgress,
      value: AppMotion.visibleProgress,
      onAnimationStatusChanged: (status) {
        if (status != AnimationStatus.completed || _previousChild == null) {
          return;
        }
        setState(() {
          _previousChild = null;
          _previousTransitionKey = widget.transitionKey;
        });
      },
      builder: (context, progress, child) {
        final clamped = progress
            .clamp(
              AppMotion.hiddenProgress,
              AppMotion.visibleProgress,
            )
            .toDouble();
        final incomingBlur =
            AppMotion.titleBlurSigma * (AppMotion.visibleProgress - clamped);
        final outgoingBlur = AppMotion.titleBlurSigma * clamped;
        final previousChild = _previousChild;

        if (previousChild == null) {
          if (fadeOnly) {
            return Opacity(opacity: clamped, child: widget.child);
          }
          return _BlurredOpacity(
            blurSigma: incomingBlur,
            opacity: clamped,
            child: widget.child,
          );
        }

        return Stack(
          fit: StackFit.passthrough,
          alignment: widget.alignment,
          children: [
            ExcludeSemantics(
              child: fadeOnly
                  ? Opacity(
                      opacity: AppMotion.visibleProgress - clamped,
                      child: previousChild,
                    )
                  : _BlurredOpacity(
                      blurSigma: outgoingBlur,
                      opacity: AppMotion.visibleProgress - clamped,
                      child: previousChild,
                    ),
            ),
            fadeOnly
                ? Opacity(opacity: clamped, child: widget.child)
                : _BlurredOpacity(
                    blurSigma: incomingBlur,
                    opacity: clamped,
                    child: widget.child,
                  ),
          ],
        );
      },
    );
  }
}

class _BlurredOpacity extends StatelessWidget {
  const _BlurredOpacity({
    required this.blurSigma,
    required this.opacity,
    required this.child,
  });

  final double blurSigma;
  final double opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(
          sigmaX: blurSigma,
          sigmaY: blurSigma,
        ),
        child: child,
      ),
    );
  }
}
