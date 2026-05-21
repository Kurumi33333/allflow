import 'dart:async';

import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';

class TodayEntranceFadeSlide extends StatefulWidget {
  const TodayEntranceFadeSlide({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration delay;

  @override
  State<TodayEntranceFadeSlide> createState() => _TodayEntranceFadeSlideState();
}

class _TodayEntranceFadeSlideState extends State<TodayEntranceFadeSlide> {
  Timer? _timer;
  bool _shown = false;
  bool? _reduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextReduceMotion = AppMotion.reduced(context);
    if (_reduceMotion == nextReduceMotion) {
      return;
    }
    _reduceMotion = nextReduceMotion;
    if (_reduceMotion == true) {
      _timer?.cancel();
      _shown = true;
      return;
    }
    if (_shown) {
      return;
    }
    _timer?.cancel();
    _timer = Timer(widget.delay, () {
      if (mounted) {
        setState(() => _shown = true);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context) || _shown) {
      return widget.child;
    }
    return AnimatedOpacity(
      duration: AppMotion.taskEnter,
      curve: AppMotion.enter,
      opacity: 0,
      child: AnimatedSlide(
        duration: AppMotion.taskEnter,
        curve: AppMotion.enter,
        offset: const Offset(0, 0.06),
        child: widget.child,
      ),
      onEnd: () {
        if (mounted) {
          setState(() => _shown = true);
        }
      },
    );
  }
}
