import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';

enum AppPillActionButtonVariant { primary, secondary }

class AppPillActionButton extends StatelessWidget {
  const AppPillActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppPillActionButtonVariant.primary,
    this.width,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final AppPillActionButtonVariant variant;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final isPrimary = variant == AppPillActionButtonVariant.primary;
    final backgroundColor = isPrimary ? AppColors.primary : Colors.white;
    final foregroundColor = isPrimary ? Colors.white : AppColors.primary;
    final borderColor = isPrimary ? Colors.transparent : AppColors.border;
    final shadow = isPrimary ? AppShadows.tinted(AppColors.primary, blur: 18, y: 6, alpha: 0.22) : AppShadows.cardSoft;

    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Ink(
          height: 56,
          width: width,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: borderColor),
            boxShadow: shadow,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                IconTheme(
                  data: IconThemeData(color: foregroundColor, size: 18),
                  child: icon!,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                label,
                style: AppTypography.button.copyWith(color: foregroundColor),
              ),
            ],
          ),
        ),
      ),
    );

    return button;
  }
}
