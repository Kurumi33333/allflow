import 'package:flutter/material.dart';

class InboxEntranceFadeSlide extends StatefulWidget {
  const InboxEntranceFadeSlide({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;
  final Duration delay;

  @override
  State<InboxEntranceFadeSlide> createState() => _InboxEntranceFadeSlideState();
}

class _InboxEntranceFadeSlideState extends State<InboxEntranceFadeSlide> {
  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
