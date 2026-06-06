import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';

class ReviewDraftsSourceSummary extends StatelessWidget {
  const ReviewDraftsSourceSummary({
    super.key,
    required this.isDark,
    required this.title,
    required this.sourceText,
  });

  final bool isDark;
  final String title;
  final String sourceText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      decoration: ShapeDecoration(
        color: isDark ? AppColors.darkPrimary : AppColors.primary,
        shape: AppShapes.smoothRect(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            AppIcons.description_outlined,
            color: Colors.white.withValues(alpha: 0.8),
            size: AppIconTokens.iconSizeSm,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.captionBold.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sourceText,
                  style: AppTypography.bodyMedium.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
