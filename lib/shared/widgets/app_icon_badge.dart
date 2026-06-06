import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:flutter/material.dart';

enum AppIconBadgeShape { rounded, circle }

class AppIconBadge extends StatelessWidget {
  const AppIconBadge({
    super.key,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
    this.shape = AppIconBadgeShape.rounded,
    this.size = AppIconTokens.badgeSizeSm,
    this.iconSize = AppIconTokens.iconSizeSm,
    this.opticalOffsetX = AppIconTokens.opticalOffsetNone,
    this.opticalOffsetY = AppIconTokens.opticalOffsetNone,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final AppIconBadgeShape shape;
  final double size;
  final double iconSize;
  final double opticalOffsetX;
  final double opticalOffsetY;

  @override
  Widget build(BuildContext context) {
    final decoration = shape == AppIconBadgeShape.circle
        ? const BoxDecoration(shape: BoxShape.circle, color: Colors.transparent)
        : ShapeDecoration(
            color: backgroundColor,
            shape: AppShapes.smoothRect(AppRadius.sm),
          );

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: shape == AppIconBadgeShape.circle
          ? (decoration as BoxDecoration).copyWith(color: backgroundColor)
          : decoration,
      child: Transform.translate(
        offset: Offset(opticalOffsetX, opticalOffsetY),
        child: Icon(icon, color: iconColor, size: iconSize),
      ),
    );
  }
}
