import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

/// 出场动画：物理弹簧 scale 弹性缩小 + 透明度淡出。
/// [visible] 翻转为 false 时播放出场，落定后回调 [onExited]（用于真正移除数据）。
class AppMotionScaleFadeOut extends StatelessWidget {
  const AppMotionScaleFadeOut({
    super.key,
    required this.visible,
    required this.onExited,
    required this.child,
  });

  final bool visible;
  final VoidCallback onExited;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.systemReduced(context)) {
      if (!visible) {
        WidgetsBinding.instance.addPostFrameCallback((_) => onExited());
        return const SizedBox.shrink();
      }
      return child;
    }

    final target =
        visible ? AppMotion.visibleProgress : AppMotion.hiddenProgress;

    // 外层：临界阻尼弹簧驱动高度收拢，下方兄弟项做纯物理减速平移。
    // 收拢落定即布局完成，以此作为真正移除数据的时机。
    return SingleMotionBuilder(
      motion: AppMotion.draftCollapseMotion(context),
      value: target,
      onAnimationStatusChanged: (status) {
        final settled = status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed;
        if (settled && !visible) onExited();
      },
      builder: (context, heightFactor, child) {
        if (heightFactor <= AppMotion.hiddenProgress) {
          return const SizedBox.shrink();
        }
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: heightFactor,
            child: child,
          ),
        );
      },
      // 内层：bouncy 弹簧驱动卡片自身 scale 弹性缩小 + 淡出。
      child: SingleMotionBuilder(
        motion: AppMotion.draftExitMotion(context),
        value: target,
        builder: (context, progress, child) {
          final clamped = progress
              .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
              .toDouble();
          final scale = AppMotion.draftExitMinScale +
              ((AppMotion.restScale - AppMotion.draftExitMinScale) * clamped);
          return Opacity(
            opacity: clamped,
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: child,
      ),
    );
  }
}
