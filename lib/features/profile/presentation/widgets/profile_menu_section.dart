import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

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
    this.title,
    required this.items,
    required this.onAction,
  });

  static const double _cardRadius = AppSpacing.lg;
  static const double _rowMinHeight = 56;

  final String? title;
  final List<ProfileMenuItemData> items;
  final void Function(BuildContext context, ProfileMenuAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final title = this.title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.xs,
              bottom: AppSpacing.sm,
            ),
            child: Text(
              title,
              style: AppTypography.titleMedium.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
        Material(
          color: AppColors.of(context).secondaryFill,
          shape: AppShapes.smoothRect(_cardRadius),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                _ProfileMenuItem(
                  item: items[i],
                  onTap: () => onAction(context, items[i].action),
                  borderRadius: AppShapes.smoothBorderRadiusOnly(
                    topLeft: i == 0 ? _cardRadius : 0,
                    topRight: i == 0 ? _cardRadius : 0,
                    bottomLeft: i == items.length - 1 ? _cardRadius : 0,
                    bottomRight: i == items.length - 1 ? _cardRadius : 0,
                  ),
                ),
                if (i < items.length - 1)
                  Divider(
                    height: 1,
                    indent: AppSpacing.cardPadding +
                        SettingsIconBadge.size +
                        AppSpacing.md,
                    color: colors.border,
                  ),
              ],
            ],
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
    final colors = AppColors.of(context);
    final hasSubtitle = item.subtitle.isNotEmpty;

    if (item.destructive) {
      return AppPressableSurface(
        onPressed: onTap,
        borderRadius: borderRadius,
        constraints:
            const BoxConstraints(minHeight: ProfileMenuSection._rowMinHeight),
        child: Text(
          item.title,
          style: AppTypography.titleMedium.copyWith(color: colors.error),
        ),
      );
    }

    return AppPressableSurface(
      onPressed: onTap,
      borderRadius: borderRadius,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.sm,
      ),
      constraints:
          const BoxConstraints(minHeight: ProfileMenuSection._rowMinHeight),
      child: Row(
        children: [
          SettingsIconBadge(
            icon: item.icon,
            color: item.iconColor ?? colors.primary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTypography.cardTitle
                      .copyWith(color: colors.textPrimary),
                ),
                if (hasSubtitle) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    item.subtitle,
                    style:
                        AppTypography.meta.copyWith(color: colors.textTertiary),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(AppIcons.chevron_right, size: 20, color: colors.textTertiary),
        ],
      ),
    );
  }
}
