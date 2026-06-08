import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/app_notification_dot.dart';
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
    this.hasPendingSharedTasks = false,
  });

  final Space space;
  final bool isDark;
  final VoidCallback onTap;
  final String subtitle;
  final bool hasPendingSharedTasks;

  @override
  Widget build(BuildContext context) {
    final isClass = space.type == 'class';
    final accent = isClass
        ? (isDark ? AppColors.darkPrimary : AppColors.primary)
        : Colors.white;
    final background = isClass
        ? (isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight)
        : (isDark ? AppColors.darkSuccess : AppColors.success);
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
          Stack(
            clipBehavior: Clip.none,
            children: [
              AppIconBadge(
                icon: isClass
                    ? AppIcons.school_outlined
                    : AppIcons.groups_outlined,
                backgroundColor: background,
                iconColor: accent,
                shape: AppIconBadgeShape.circle,
                size: AppIconTokens.badgeSizeLg,
                iconSize: AppIconTokens.iconSizeMd,
                opticalOffsetX: isClass
                    ? AppIconTokens.opticalOffsetNone
                    : AppIconTokens.peopleBadgeOpticalOffsetX,
              ),
              if (hasPendingSharedTasks)
                const Positioned(
                  top: AppIconTokens.notificationDotInset,
                  right: AppIconTokens.notificationDotInset,
                  child: AppNotificationDot(),
                ),
            ],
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
