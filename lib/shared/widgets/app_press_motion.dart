import 'package:flutter/material.dart';

@Deprecated('Use AppPressableSurface or direct Material/Ink widgets instead.')
class AppPressMotion extends StatelessWidget {
  const AppPressMotion({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return child;
  }
}
