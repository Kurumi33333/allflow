import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';

enum AppTagChipVariant { neutral, course, important, danger, success }

class AppTagChip extends StatelessWidget {
  const AppTagChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.leading,
    this.variant = AppTagChipVariant.neutral,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? leading;
  final AppTagChipVariant variant;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color backgroundColor;
    final Color foregroundColor;

    if (selected) {
      switch (variant) {
        case AppTagChipVariant.course:
          backgroundColor =
              isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight;
          foregroundColor =
              isDark ? AppColors.darkPrimary : AppColors.primary;
        case AppTagChipVariant.important:
          backgroundColor =
              isDark ? AppColors.darkWarningSoft : AppColors.warningSoft;
          foregroundColor =
              isDark ? AppColors.darkWarning : AppColors.warning;
        case AppTagChipVariant.danger:
          backgroundColor =
              isDark ? AppColors.darkErrorSoft : AppColors.errorSoft;
          foregroundColor = isDark ? AppColors.darkError : AppColors.error;
        case AppTagChipVariant.success:
          backgroundColor =
              isDark ? AppColors.darkSuccessSoft : AppColors.successSoft;
          foregroundColor =
              isDark ? AppColors.darkSuccess : AppColors.success;
        case AppTagChipVariant.neutral:
          backgroundColor =
              isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight;
          foregroundColor =
              isDark ? AppColors.darkPrimary : AppColors.primary;
      }
    } else {
      backgroundColor =
          isDark ? AppColors.darkSurfaceMuted : AppColors.surfaceMuted;
      foregroundColor =
          isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    }

    return AppPressMotion(
      enabled: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          child: Ink(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md3,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: AppSpacing.xs),
                ],
                Text(
                  label,
                  style: AppTypography.chipText.copyWith(color: foregroundColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
