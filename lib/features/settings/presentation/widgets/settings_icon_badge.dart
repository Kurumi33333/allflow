import 'package:allflow/core/theme/app_shapes.dart';
import 'package:flutter/material.dart';

/// iOS Settings-style solid rounded-square badge with a white glyph.
class SettingsIconBadge extends StatelessWidget {
  const SettingsIconBadge({
    super.key,
    required this.icon,
    required this.color,
  });

  static const double size = 30;
  static const double _radius = 7;
  static const double _iconSize = 18;

  // iOS system tints used for Settings-style badges.
  static const Color gray = Color(0xFF8E8E93);
  static const Color indigo = Color(0xFF5856D6);
  static const Color teal = Color(0xFF30B0C7);
  static const Color purple = Color(0xFFAF52DE);
  static const Color orange = Color(0xFFFF9500);
  static const Color green = Color(0xFF34C759);
  static const Color red = Color(0xFFFF3B30);

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color,
        shape: AppShapes.smoothRect(_radius),
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Icon(icon, size: _iconSize, color: Colors.white),
      ),
    );
  }
}
