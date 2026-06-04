import 'dart:async';

import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// 任务完成反馈动效：在 [globalCenter] 位置弹出一次性 Lottie 庆祝动画
/// 覆盖在最近的 Overlay 上，播放结束自动移除。
///
/// 返回的 [Future] 在动画播放完成（或被安全兜底超时）后 resolve。
/// 调用方应 await 这个 Future 后再做卡片退场 / 列表 mutation，
/// 防止"卡片消失但 Lottie 仍在原坐标播放"的视觉孤儿现象。
///
/// 使用方式：
/// ```dart
/// await AppTaskCompleteFx.celebrateAt(context, checkboxGlobalCenter);
/// // …此时再触发 setComplete + 列表 outgoing
/// ```
abstract final class AppTaskCompleteFx {
  const AppTaskCompleteFx._();

  /// 兜底超时：防止 Lottie 资源加载失败导致 Future 永不 resolve。
  static const Duration _maxCelebration = Duration(milliseconds: 1500);

  static Future<void> celebrateAt(
    BuildContext context,
    Offset globalCenter,
  ) async {
    if (AppMotion.reduced(context)) return;

    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    if (overlayBox == null || !overlayBox.hasSize) return;

    final localCenter = overlayBox.globalToLocal(globalCenter) +
        AppMotion.taskCompleteFxAnchorOffset;
    final size = AppMotion.taskCompleteFxSize;
    final completer = Completer<void>();

    void finish(OverlayEntry entry) {
      if (entry.mounted) entry.remove();
      if (!completer.isCompleted) completer.complete();
    }

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) {
        return Positioned(
          left: localCenter.dx - size / 2,
          top: localCenter.dy - size / 2,
          width: size,
          height: size,
          child: IgnorePointer(
            child: Lottie.asset(
              'assets/lottie/task_complete.json',
              fit: BoxFit.contain,
              repeat: false,
              onLoaded: (composition) {
                // 动画自然时长结束后移除 overlay 并 resolve。
                Future.delayed(composition.duration, () => finish(entry));
              },
            ),
          ),
        );
      },
    );

    overlay.insert(entry);

    // 兜底：万一 onLoaded 没回调（资源解析失败等），到时间也要 resolve。
    Future.delayed(_maxCelebration, () => finish(entry));

    return completer.future;
  }
}
