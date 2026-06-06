import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.count,
    this.badge,
    this.trailing,
    this.padding,
    this.prominent = false,
  });

  final String title;
  final int? count;
  final Widget? badge;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleStyle =
        (prominent ? AppTypography.titleLarge : AppTypography.sectionTitle)
            .copyWith(
      color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
      letterSpacing: prominent ? -0.3 : null,
    );

    return Padding(
      padding: padding ??
          EdgeInsetsDirectional.only(
            bottom: prominent ? AppSpacing.xs : AppSpacing.sm,
            start: AppSpacing.xs,
          ),
      child: Row(
        children: [
          Text(title, style: titleStyle),
          const SizedBox(width: AppSpacing.sm),
          if (badge != null)
            badge!
          else if (count != null)
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: prominent ? AppSpacing.md3 : AppSpacing.sm,
                vertical: prominent ? 4 : 2,
              ),
              decoration: ShapeDecoration(
                color: isDark
                    ? AppColors.darkSurfaceSecondary
                    : AppColors.surfaceSecondary,
                shape: AppShapes.smoothRect(
                  AppRadius.sm,
                  side: BorderSide(
                    color:
                        isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                  ),
                ),
              ),
              child: Text(
                '$count',
                style: AppTypography.captionBold.copyWith(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
