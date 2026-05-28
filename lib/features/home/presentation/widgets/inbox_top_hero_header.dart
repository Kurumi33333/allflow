import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class TodayTopHeroHeader extends StatelessWidget {
  const TodayTopHeroHeader({super.key, required this.displayName});

  final String displayName;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final safeName = displayName.trim().isEmpty ? '用户' : displayName.trim();
    final initial = safeName.substring(0, 1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '今日概览',
                style: textTheme.bodyMedium,
              ),
              const Gap(AppSpacing.md3),
              Text(
                'Hi,  $safeName',
                style: AppTypography.headlineMedium.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Gap(AppSpacing.sm),
              Text(
                '专注当下，高效完成每一件事',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const Gap(AppSpacing.md),
        Container(
          width: AppSpacing.xxl + AppSpacing.md,
          height: AppSpacing.xxl + AppSpacing.md,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.primaryContainer.withValues(alpha: 0.9),
                colorScheme.primary.withValues(alpha: 0.9),
              ],
            ),
            border: Border.all(
              color: AppColors.surfaceOverlay.withValues(alpha: 0.84),
            ),
            boxShadow: AppShadows.cardSoft,
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: AppTypography.titleLarge.copyWith(
              color: colorScheme.onPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
