import 'package:flutter/material.dart';
import 'package:motor/motor.dart';
import 'package:allflow/core/theme/app_button_motion.dart';
import 'package:allflow/core/theme/app_motion.dart';

class AppPressMotion extends StatefulWidget {
  const AppPressMotion({
    super.key,
    required this.child,
    this.enabled = true,
    this.preset = AppButtonMotionPreset.lively,
    this.pressedScale = 0.97,
  });

  final Widget child;
  final bool enabled;
  final AppButtonMotionPreset preset;
  final double pressedScale;

  @override
  State<AppPressMotion> createState() => _AppPressMotionState();
}

class _AppPressMotionState extends State<AppPressMotion> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = AppMotion.reduced(context);
    final canAnimate = widget.enabled && !reduceMotion;
    final scale = canAnimate && _pressed ? widget.pressedScale : 1.0;

    return Listener(
      onPointerDown: canAnimate ? (_) => setState(() => _pressed = true) : null,
      onPointerUp: canAnimate ? (_) => setState(() => _pressed = false) : null,
      onPointerCancel: canAnimate ? (_) => setState(() => _pressed = false) : null,
      child: SingleMotionBuilder(
        motion: AppButtonMotion.scale(widget.preset),
        value: scale,
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }
}
