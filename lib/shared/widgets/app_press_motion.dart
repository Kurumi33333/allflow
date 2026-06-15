import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

/// 底层按压弹簧原语：scale + opacity 的 motor 物理反馈。
///
/// 业务层请勿直接使用，统一走语义组件 [AppPressableSurface]
/// （它在 onPressed != null 时内部包裹本组件）。本类仅作为内部原语存在。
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
    if (!mounted) return;
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || AppMotion.systemReduced(context)) {
      return widget.child;
    }

    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: SingleMotionBuilder(
        motion: AppMotion.buttonPressMotion(context),
        value: _pressed ? AppMotion.pressScale : AppMotion.restScale,
        child: widget.child,
        builder: (context, scale, child) {
          final pressRange = AppMotion.restScale - AppMotion.pressScale;
          final progress = pressRange == 0
              ? AppMotion.hiddenProgress
              : ((AppMotion.restScale - scale) / pressRange)
                  .clamp(
                    AppMotion.hiddenProgress,
                    AppMotion.visibleProgress,
                  )
                  .toDouble();
          final opacity = AppMotion.restOpacity -
              (AppMotion.restOpacity - AppMotion.pressOpacity) * progress;
          return Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity,
              child: child,
            ),
          );
        },
      ),
    );
  }
}
