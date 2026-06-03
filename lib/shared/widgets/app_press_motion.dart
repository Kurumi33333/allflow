import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

@Deprecated('Use AppPressableSurface or direct Material/Ink widgets instead.')
class AppPressMotion extends StatefulWidget {
  const AppPressMotion({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  State<AppPressMotion> createState() => _AppPressMotionState();
}

class _AppPressMotionState extends State<AppPressMotion> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || AppMotion.reduced(context)) {
      return widget.child;
    }

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: SingleMotionBuilder(
        motion: AppMotion.motion(context, AppMotionPreset.interactive),
        value: _pressed ? AppMotion.pressScale : AppMotion.restScale,
        child: widget.child,
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
      ),
    );
  }
}
