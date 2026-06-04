import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// 共享 Lottie 加载器，循环播放 `assets/lottie/loading.json`。
///
/// 用于云端同步等需要持续旋转反馈的场景。size 必须由调用方传入
/// 已经存在的 design token（例如 `AppSpacing.xl`）以保证视觉一致。
class AppLottieLoader extends StatelessWidget {
  const AppLottieLoader({
    super.key,
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Lottie.asset(
        'assets/lottie/loading.json',
        fit: BoxFit.contain,
        repeat: true,
      ),
    );
  }
}
