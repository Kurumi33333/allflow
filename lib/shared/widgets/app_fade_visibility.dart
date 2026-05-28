import 'package:flutter/material.dart';

class AppFadeVisibility extends StatelessWidget {
  const AppFadeVisibility({
    super.key,
    required this.visible,
    required this.child,
  });

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return visible ? child : const SizedBox.shrink();
  }
}
