import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

enum ProfileMenuAction { settings, help, about, logout }

class ProfileMenuItemData {
  const ProfileMenuItemData(
    this.icon,
    this.title,
    this.subtitle,
    this.action, {
    this.iconColor,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final ProfileMenuAction action;
  final Color? iconColor;
  final bool destructive;
}

class ProfileMenuSection extends StatelessWidget {
  const ProfileMenuSection({
    super.key,
    required this.title,
    required this.items,
    required this.onAction,
  });

  final String title;
  final List<ProfileMenuItemData> items;
  final void Function(BuildContext context, ProfileMenuAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            top: AppSpacing.sm,
            bottom: AppSpacing.xs,
          ),
          child: Text(
            title,
            style: AppTypography.captionBold.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.textSecondary,
              letterSpacing: 0.4,
            ),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          borderRadius: AppRadius.pageOptionCard,
          showShadow: false,
          backgroundColor:
              isDark ? AppColors.darkSurfaceRaised : AppColors.card,
          child: Column(
            children: items.asMap().entries.map((entry) {
              final isFirst = entry.key == 0;
              final isLast = entry.key == items.length - 1;
              final borderRadius = AppShapes.smoothBorderRadiusOnly(
                topLeft: isFirst ? AppRadius.pageOptionCard : 0,
                topRight: isFirst ? AppRadius.pageOptionCard : 0,
                bottomLeft: isLast ? AppRadius.pageOptionCard : 0,
                bottomRight: isLast ? AppRadius.pageOptionCard : 0,
              );
              return Column(
                children: [
                  _ProfileMenuItem(
                    item: entry.value,
                    onTap: () => onAction(context, entry.value.action),
                    borderRadius: borderRadius,
                  ),
                  if (!isLast)
                    Divider(
                      height: 1,
                      indent: AppSpacing.cardPadding,
                      endIndent: AppSpacing.cardPadding,
                      color: isDark
                          ? AppColors.darkBorder
                          : AppColors.borderSubtle,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.item,
    required this.onTap,
    required this.borderRadius,
  });

  final ProfileMenuItemData item;
  final VoidCallback onTap;
  final BorderRadiusGeometry borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final destructiveColor =
        item.destructive ? AppColors.of(context).error : null;
    return AppPressableSurface(
      onPressed: onTap,
      borderRadius: borderRadius,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          Icon(
            item.icon,
            size: 20,
            color: destructiveColor ??
                item.iconColor ??
                (isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.textSecondary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTypography.cardTitle.copyWith(
                    color: destructiveColor ??
                        (isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary),
                  ),
                ),
                if (item.subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: AppTypography.meta.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(
            AppIcons.chevron_right,
            size: 20,
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}
