import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SpacesSpaceCard extends StatelessWidget {
  const SpacesSpaceCard({
    super.key,
    required this.space,
    required this.isDark,
    required this.onTap,
    required this.subtitle,
  });

  final Space space;
  final bool isDark;
  final VoidCallback onTap;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final accent = space.type == 'class'
        ? (isDark ? AppColors.darkPrimary : AppColors.primary)
        : (isDark ? AppColors.darkSuccess : AppColors.success);
    final background = space.type == 'class'
        ? (isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight)
        : (isDark ? AppColors.darkSuccessSoft : AppColors.successSoft);
    final titleColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final subtitleColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;

    return AppPressableSurface(
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          AppIconBadge(
            icon: space.type == 'class'
                ? AppIcons.school_outlined
                : AppIcons.groups_outlined,
            backgroundColor: background,
            iconColor: accent,
            shape: AppIconBadgeShape.circle,
            size: AppIconTokens.badgeSizeLg,
            iconSize: AppIconTokens.iconSizeMd,
            opticalOffsetX: space.type == 'class'
                ? AppIconTokens.opticalOffsetNone
                : AppIconTokens.peopleBadgeOpticalOffsetX,
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  space.name,
                  style: AppTypography.inboxTaskTitle.copyWith(
                    color: titleColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: AppTypography.bodyLarge.copyWith(
                    color: subtitleColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
