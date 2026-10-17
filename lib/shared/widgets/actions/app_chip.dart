import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

enum AppChipVariant { neutral, course, important, danger, success }

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.leading,
    this.variant = AppChipVariant.neutral,
    this.size = AppActionSize.md,
    this.idleColor,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget? leading;
  final AppChipVariant variant;
  final AppActionSize size;

  /// Overrides the unselected fill (defaults to `surfaceRaised`).
  final Color? idleColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = _resolveColors(isDark, AppColors.of(context));

    return AppPressableSurface(
      onPressed: onTap,
      backgroundColor: style.$1,
      customBorder: AppShapes.smoothRect(AppRadius.chip),
      padding: EdgeInsets.symmetric(
        horizontal: size == AppActionSize.sm ? AppSpacing.sm : AppSpacing.md3,
        vertical: size == AppActionSize.lg ? AppSpacing.sm : 6,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            IconTheme(
              data: IconThemeData(color: style.$2, size: 16),
              child: leading!,
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: AppTypography.chipText.copyWith(color: style.$2),
          ),
        ],
      ),
    );
  }

  (Color, Color) _resolveColors(bool isDark, AppColorsExtension colors) {
    if (!selected) {
      return (
        idleColor ?? colors.surfaceRaised,
        colors.textSecondary,
      );
    }

    return switch (variant) {
      AppChipVariant.course || AppChipVariant.neutral => (
          colors.primaryLight,
          colors.primary,
        ),
      AppChipVariant.important => (
          isDark ? AppColors.darkWarningSoft : AppColors.warningSoft,
          isDark ? AppColors.darkWarning : AppColors.warning,
        ),
      AppChipVariant.danger => (
          isDark ? AppColors.darkErrorSoft : AppColors.errorSoft,
          isDark ? AppColors.darkError : AppColors.error,
        ),
      AppChipVariant.success => (
          isDark ? AppColors.darkSuccessSoft : AppColors.successSoft,
          isDark ? AppColors.darkSuccess : AppColors.success,
        ),
    };
  }
}
