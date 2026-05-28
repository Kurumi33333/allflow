import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

class AppActionRow extends StatelessWidget {
  const AppActionRow({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
    this.dense = false,
    this.danger = false,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool dense;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = danger
        ? (isDark ? AppColors.darkError : AppColors.error)
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);
    final subtitleColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;

    return AppPressableSurface(
      onPressed: onTap,
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: dense ? AppSpacing.sm : AppSpacing.md,
      ),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          leading,
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.cardTitle.copyWith(color: titleColor),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTypography.meta.copyWith(color: subtitleColor),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          trailing,
        ],
      ),
    );
  }
}
