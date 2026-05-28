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
  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
