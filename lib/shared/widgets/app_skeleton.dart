import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_skeleton_tokens.dart';
import 'package:flutter/material.dart';

class AppSkeletonBlock extends StatelessWidget {
  const AppSkeletonBlock({
    super.key,
    required this.width,
    required this.height,
    this.radius = AppSkeletonTokens.blockRadius,
  });

  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceMuted,
        shape: AppShapes.smoothRect(radius),
      ),
      child: SizedBox(width: width, height: height),
    );
  }
}

class AppSkeletonHeader extends StatelessWidget {
  const AppSkeletonHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSkeletonBlock(
          width: AppSkeletonTokens.titleWidth,
          height: AppSkeletonTokens.titleHeight,
        ),
        SizedBox(height: AppSkeletonTokens.headerGap),
        AppSkeletonBlock(
          width: AppSkeletonTokens.subtitleWidth,
          height: AppSkeletonTokens.subtitleHeight,
        ),
      ],
    );
  }
}

class AppSkeletonTaskList extends StatelessWidget {
  const AppSkeletonTaskList({
    super.key,
    this.count = AppSkeletonTokens.taskRows,
  });

  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < count; index += 1) ...[
          const AppSkeletonBlock(
            width: double.infinity,
            height: AppSkeletonTokens.taskHeight,
          ),
          if (index != count - 1)
            const SizedBox(height: AppSkeletonTokens.taskGap),
        ],
      ],
    );
  }
}
