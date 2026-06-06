import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskSectionCard extends StatelessWidget {
  const EditTaskSectionCard({
    super.key,
    required this.isDark,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.cardPaddingLarge),
    this.backgroundColor,
    this.borderColor,
  });

  final bool isDark;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: ShapeDecoration(
        color: backgroundColor ??
            (isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised),
        shape: AppShapes.smoothRect(
          AppRadius.card,
          side: BorderSide(
            color: borderColor ??
                (isDark
                    ? AppColors.darkBorder
                    : AppColors.border.withValues(alpha: 0.7)),
          ),
        ),
        shadows: isDark ? null : AppShadows.surfaceCardInline,
      ),
      child: child,
    );
  }
}

class EditTaskLeadingIcon extends StatelessWidget {
  const EditTaskLeadingIcon({
    super.key,
    required this.isDark,
    required this.icon,
    this.withBackground = false,
  });

  final bool isDark;
  final IconData icon;
  final bool withBackground;

  @override
  Widget build(BuildContext context) {
    final iconColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    if (!withBackground) {
      return Icon(icon, size: AppIconTokens.iconSizeSm, color: iconColor);
    }
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm2),
      decoration: ShapeDecoration(
        color: isDark
            ? AppColors.darkSurfaceSecondary
            : AppColors.surfaceSecondary,
        shape: AppShapes.smoothRect(AppRadius.sm),
      ),
      child: Icon(
        icon,
        size: AppIconTokens.iconSizeSm,
        color: iconColor,
      ),
    );
  }
}

class EditTaskTagChip extends StatelessWidget {
  const EditTaskTagChip({
    super.key,
    required this.isDark,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final bool isDark;
  final IconData? icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressMotion(
      enabled: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md3, vertical: AppSpacing.xs2),
          decoration: ShapeDecoration(
            color: selected
                ? (isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight)
                : (isDark
                    ? AppColors.darkSurfaceSecondary
                    : AppColors.surfaceSecondary),
            shape: AppShapes.smoothRect(AppRadius.chip),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: AppIconTokens.xs,
                  color: selected
                      ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary),
                ),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: AppTypography.chipText.copyWith(
                  color: selected
                      ? (isDark ? AppColors.darkPrimary : AppColors.primary)
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EditTaskRow extends StatelessWidget {
  const EditTaskRow({
    super.key,
    required this.isDark,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final bool isDark;
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressMotion(
      enabled: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.cardPadding,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              EditTaskLeadingIcon(isDark: isDark, icon: icon),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTypography.captionBold.copyWith(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.micro),
                    Text(
                      value,
                      style: AppTypography.bodyMedium.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                AppIcons.chevron_right,
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
                size: AppIconTokens.iconSizeSm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EditTaskDivider extends StatelessWidget {
  const EditTaskDivider({super.key, required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.cardPadding),
      child: Divider(
        height: 1,
        thickness: 1,
        color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
      ),
    );
  }
}
