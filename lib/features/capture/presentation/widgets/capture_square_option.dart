import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_circle_icon_button.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';

class CaptureSquareOption extends StatelessWidget {
  const CaptureSquareOption({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.onTap,
    this.showLabel = true,
    this.isCircular = false,
    this.size = 60,
    this.semanticsLabel,
    this.tooltip,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final VoidCallback onTap;
  final bool showLabel;
  final bool isCircular;
  final double size;
  final String? semanticsLabel;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final semantic = semanticsLabel ?? title;

    if (isCircular) {
      return AppCircleIconButton(
        icon: icon,
        tooltip: tooltip ?? semantic,
        semanticLabel: semantic,
        onPressed: onTap,
        variant: AppCircleIconButtonVariant.secondary,
        diameter: size,
        minTapTargetSize: size,
        iconSize: 24,
        backgroundColor:
            isDark ? AppColors.darkSurfaceSecondary : bgColor.withValues(alpha: 0.32),
        iconColor: iconColor,
        borderColor: isDark ? AppColors.darkBorder : AppColors.border,
        showShadow: true,
        shadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.14),
            blurRadius: 18,
            spreadRadius: isDark ? 0.2 : -0.6,
            offset: const Offset(0, 6),
          ),
        ],
      );
    }

    return Semantics(
      button: true,
      label: semantic,
      child: Tooltip(
        message: tooltip ?? semantic,
        child: Material(
          color: Colors.transparent,
          child: AppPressMotion(
            enabled: true,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: Ink(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurfaceRaised : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.border,
                  ),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: const Color(0xFF1F1F26).withValues(alpha: 0.06),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md3),
                      decoration:
                          BoxDecoration(color: bgColor, shape: BoxShape.circle),
                      child: Icon(icon, color: iconColor, size: 22),
                    ),
                    if (showLabel) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        title,
                        style: AppTypography.cardTitle.copyWith(
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
