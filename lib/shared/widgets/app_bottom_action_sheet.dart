import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class AppBottomActionSheet extends StatelessWidget {
  const AppBottomActionSheet({
    super.key,
    required this.height,
    required this.children,
    required this.actions,
  });

  final double height;
  final List<Widget> children;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sheetColor =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;

    return SafeArea(
      top: false,
      child: Container(
        height: height,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.cardPadding,
          AppSpacing.cardPadding,
          AppSpacing.cardPadding,
          AppSpacing.lg,
        ),
        decoration: ShapeDecoration(
          color: sheetColor,
          shape: AppShapes.smoothRect(AppRadius.sheet),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...children,
            const Spacer(),
            actions,
          ],
        ),
      ),
    );
  }
}
