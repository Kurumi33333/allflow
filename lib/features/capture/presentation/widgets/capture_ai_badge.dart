import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class CaptureAiBadge extends StatelessWidget {
  const CaptureAiBadge({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm2, vertical: 5),
          decoration: ShapeDecoration(
            color: isDark ? AppColors.darkInfoSoft : AppColors.aiBg,
            shape: AppShapes.smoothRect(AppRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AppIcons.auto_awesome,
                size: AppIconTokens.xs,
                color: isDark ? AppColors.darkInfo : AppColors.aiFg,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'AI POWERED',
                style: AppTypography.captionBold.copyWith(
                  color: isDark ? AppColors.darkInfo : AppColors.aiFg,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
