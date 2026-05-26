import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';

class TodayDashboardCard extends StatelessWidget {
  const TodayDashboardCard({
    super.key,
    required this.displayName,
    required this.todayPendingCount,
    required this.sharedCount,
  });

  final String displayName;
  final int todayPendingCount;
  final int sharedCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = displayName.trim().isEmpty ? '用户' : displayName.trim();
    final initial = name.substring(0, 1).toUpperCase();
    final summaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.lg,
      ),
      borderRadius: AppRadius.lg,
      backgroundColor: isDark
          ? AppColors.darkSurfaceRaised.withValues(alpha: 0.86)
          : Colors.white.withValues(alpha: 0.72),
      borderColor: isDark
          ? AppColors.darkBorder.withValues(alpha: 0.62)
          : Colors.white.withValues(alpha: 0.92),
      shadow: isDark
          ? null
          : AppShadows.tinted(AppColors.primary, y: 16, blur: 36, alpha: 0.10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '今日概览',
                  style: AppTypography.captionBold.copyWith(
                    color: isDark ? AppColors.darkInfo : AppColors.info,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Hi, $name',
                  style: AppTypography.headlineMedium.copyWith(
                    color:
                        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '你今日有 $todayPendingCount 项任务待完成',
                  style: AppTypography.bodySmall.copyWith(
                    color: summaryColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    _StatChip(
                      label: '今日任务',
                      value: todayPendingCount,
                      backgroundColor:
                          isDark ? AppColors.darkInfoSoft : AppColors.infoSoft,
                      foregroundColor:
                          isDark ? AppColors.darkInfo : AppColors.info,
                    ),
                    _StatChip(
                      label: '共享任务',
                      value: sharedCount,
                      backgroundColor: isDark
                          ? AppColors.darkSurfaceSecondary
                          : AppColors.surfaceSecondary,
                      foregroundColor: isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.sharedFg,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkPrimaryLight.withValues(alpha: 0.66)
                  : AppColors.primaryLight.withValues(alpha: 0.54),
              shape: BoxShape.circle,
              border: Border.all(
                color: isDark
                    ? AppColors.darkPrimary.withValues(alpha: 0.24)
                    : Colors.white.withValues(alpha: 0.86),
              ),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: AppTypography.titleMedium.copyWith(
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final int value;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: foregroundColor.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$value',
            style: AppTypography.bodyMedium.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.chipText.copyWith(
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}
