import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_button_motion.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';

class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
    this.softBlue = false,
    this.motionPreset = AppButtonMotionPreset.lively,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool expand;
  final bool softBlue;
  final AppButtonMotionPreset motionPreset;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ButtonStyle style;
    if (softBlue) {
      style = ElevatedButton.styleFrom(
        minimumSize: const Size(0, 44),
        backgroundColor:
            isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight,
        foregroundColor: isDark ? AppColors.darkPrimary : AppColors.primary,
        elevation: 0,
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        textStyle: AppTypography.button,
      );
    } else {
      style = OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        foregroundColor:
            isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        textStyle: AppTypography.button,
      );
    }

    final Widget rawButton;
    if (softBlue) {
      rawButton = icon == null
          ? ElevatedButton(
              onPressed: onPressed,
              style: style,
              child: Text(label),
            )
          : ElevatedButton.icon(
              onPressed: onPressed,
              icon: icon!,
              label: Text(label),
              style: style,
            );
    } else {
      rawButton = icon == null
          ? OutlinedButton(
              onPressed: onPressed,
              style: style,
              child: Text(label),
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: icon!,
              label: Text(label),
              style: style,
            );
    }

    final button = AppPressMotion(
      enabled: onPressed != null,
      preset: motionPreset,
      child: rawButton,
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
