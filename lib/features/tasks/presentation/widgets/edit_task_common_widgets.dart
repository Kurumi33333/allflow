import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';

/// Inset-grouped white card (iOS Settings/Reminders style), no shadow.
class EditTaskSectionCard extends StatelessWidget {
  const EditTaskSectionCard({
    super.key,
    required this.isDark,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.backgroundColor,
  });

  final bool isDark;
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        color: backgroundColor ?? AppColors.of(context).surfaceRaised,
        shape: AppShapes.smoothRect(AppSpacing.lg),
      ),
      child: child,
    );
  }
}

/// Bold section header shown above a grouped card.
class EditTaskSectionHeader extends StatelessWidget {
  const EditTaskSectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.none,
        AppSpacing.xs,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.titleMedium.copyWith(
                color: colors.textPrimary,
              ),
            ),
          ),
          if (trailing case final trailing?) trailing,
        ],
      ),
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
    return AppPressableSurface(
      onPressed: onTap,
      selected: selected,
      backgroundColor: selected
          ? AppColors.of(context).primaryLight
          : (isDark
              ? AppColors.darkSurfaceSecondary
              : AppColors.surfaceSecondary),
      customBorder: AppShapes.smoothRect(AppRadius.chip),
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md3, vertical: AppSpacing.xs2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: AppIconTokens.xs,
              color: selected
                  ? AppColors.of(context).primary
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
                  ? AppColors.of(context).primary
                  : (isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.textSecondary),
            ),
          ),
        ],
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
    this.iconColor,
    this.titleAccessory,
    this.semanticLabel,
  });

  static const double minHeight = 52;

  final bool isDark;
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final Color? iconColor;
  final Widget? titleAccessory;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      alignment: Alignment.centerLeft,
      constraints: const BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.cardPadding,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          SettingsIconBadge(icon: icon, color: iconColor ?? colors.primary),
          const SizedBox(width: AppSpacing.md),
          // 附加标记放在标题下方，给右侧数值留出整行宽度。
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style:
                    AppTypography.cardTitle.copyWith(color: colors.textPrimary),
              ),
              if (titleAccessory case final accessory?) ...[
                const SizedBox(height: AppSpacing.micro),
                accessory,
              ],
            ],
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(
            AppIcons.chevron_right,
            color: colors.textTertiary,
            size: AppIconTokens.iconSizeSm,
          ),
        ],
      ),
    );
  }
}

/// Hairline divider between rows of a grouped card. [indented] aligns it with
/// the row text, right of the icon badge.
class EditTaskDivider extends StatelessWidget {
  const EditTaskDivider(
      {super.key, required this.isDark, this.indented = true});

  final bool isDark;
  final bool indented;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: AppSpacing.cardPadding +
          (indented ? SettingsIconBadge.size + AppSpacing.md : 0),
      endIndent: 0,
      color: AppColors.of(context).border,
    );
  }
}
