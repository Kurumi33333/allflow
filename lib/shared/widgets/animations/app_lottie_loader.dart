import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// 共享 Lottie 加载器，循环播放 `assets/lottie/loading.json`。
///
/// 用于云端同步等需要持续旋转反馈的场景。size 必须由调用方传入
/// 已经存在的 design token（例如 `AppSpacing.xl`）以保证视觉一致。
class AppLottieLoader extends StatefulWidget {
  const AppLottieLoader({
    super.key,
    required this.size,
  });

  final double size;

  @override
  State<AppLottieLoader> createState() => _AppLottieLoaderState();
}

class _AppLottieLoaderState extends State<AppLottieLoader> {
  Timer? _frameTimer;
  LottieComposition? _composition;
  var _frameIndex = 0;
  var _tickerEnabled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerEnabled = TickerMode.valuesOf(context).enabled;
    if (_tickerEnabled == tickerEnabled) return;
    _tickerEnabled = tickerEnabled;
    _syncFrameTimer();
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    super.dispose();
  }

  void _handleLoaded(LottieComposition composition) {
    if (identical(_composition, composition)) return;
    _composition = composition;
    _frameIndex = 0;
    _syncFrameTimer();
  }

  void _syncFrameTimer() {
    _frameTimer?.cancel();
    final composition = _composition;
    if (!_tickerEnabled || composition == null) return;

    final frameCount = composition.durationFrames.ceil();
    if (frameCount <= 1 || composition.frameRate <= 0) return;
    final frameDuration = Duration(
      microseconds:
          (Duration.microsecondsPerSecond / composition.frameRate).round(),
    );
    _frameTimer = Timer.periodic(frameDuration, (_) {
      if (!mounted) return;
      setState(() => _frameIndex = (_frameIndex + 1) % frameCount);
    });
  }

  @override
  Widget build(BuildContext context) {
    final composition = _composition;
    final progress = composition == null || composition.durationFrames <= 0
        ? 0.0
        : _frameIndex / composition.durationFrames;
    return SizedBox.square(
      dimension: widget.size,
      child: Lottie.asset(
        'assets/lottie/loading.json',
        fit: BoxFit.contain,
        animate: false,
        repeat: false,
        frameRate: FrameRate.composition,
        controller: AlwaysStoppedAnimation(progress),
        onLoaded: _handleLoaded,
      ),
    );
  }
}
