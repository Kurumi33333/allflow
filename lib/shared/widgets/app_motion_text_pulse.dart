import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppMotionTextPulse extends StatefulWidget {
  const AppMotionTextPulse({
    super.key,
    required this.pulseKey,
    required this.child,
  });

  final Object pulseKey;
  final Widget child;

  @override
  State<AppMotionTextPulse> createState() => _AppMotionTextPulseState();
}

class _AppMotionTextPulseState extends State<AppMotionTextPulse> {
  var _pulseVersion = 0;
  var _target = AppMotion.hiddenProgress;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startPulse());
  }

  @override
  void didUpdateWidget(covariant AppMotionTextPulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulseKey == oldWidget.pulseKey) return;
    _pulseVersion += 1;
    _target = AppMotion.hiddenProgress;
    WidgetsBinding.instance.addPostFrameCallback((_) => _startPulse());
  }

  void _startPulse() {
    if (!mounted || _target == AppMotion.visibleProgress) return;
    setState(() => _target = AppMotion.visibleProgress);
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return widget.child;
    }

    return SingleMotionBuilder(
      key: ValueKey<int>(_pulseVersion),
      motion: AppMotion.textPulseMotion(context),
      value: _target,
      builder: (context, progress, child) {
        final clamped = progress
            .clamp(
              AppMotion.hiddenProgress,
              AppMotion.visibleProgress,
            )
            .toDouble();
        final scale = AppMotion.textPulseStartScale +
            ((AppMotion.restScale - AppMotion.textPulseStartScale) * progress);
        final offsetY =
            AppMotion.textPulseLift * (AppMotion.visibleProgress - progress);

        return Opacity(
          opacity: clamped,
          child: Transform.translate(
            offset: Offset(0, offsetY),
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          ),
        );
      },
      child: widget.child,
    );
  }
}
