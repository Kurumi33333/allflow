import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';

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
    final elevation = isPrimary ? 10.0 : 3.0;

    return AppPressMotion(
      enabled: onPressed != null,
      child: Material(
        color: backgroundColor,
        elevation: elevation,
        shadowColor: Colors.black.withValues(alpha: isPrimary ? 0.18 : 0.12),
        surfaceTintColor: Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.none,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: SizedBox(
            height: 56,
            width: width,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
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
        ),
      ),
    );
  }
}
