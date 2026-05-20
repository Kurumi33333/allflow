import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';

class CoursesIntroCard extends StatelessWidget {
  const CoursesIntroCard({super.key, required this.isDark, required this.message});

  final bool isDark;
  final String message;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      backgroundColor:
          isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
      borderColor: isDark
          ? AppColors.darkPrimary.withValues(alpha: 0.2)
          : AppColors.primary.withValues(alpha: 0.12),
      showShadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline,
            color: isDark ? AppColors.darkPrimary : AppColors.primary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              message,
              style: AppTypography.meta.copyWith(
                color:
                    isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
