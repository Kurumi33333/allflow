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
  static const pinnedIndicatorKey = ValueKey('spaces-space-card-pinned');

  const SpacesSpaceCard({
    super.key,
    required this.space,
    required this.isDark,
    required this.subtitle,
    this.onTap,
    this.hasPendingSharedTasks = false,
    this.isPinned = false,
  });

  final Space space;
  final bool isDark;
  final VoidCallback? onTap;
  final String subtitle;
  final bool hasPendingSharedTasks;
  final bool isPinned;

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
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        space.name,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.inboxTaskTitle.copyWith(
                          color: titleColor,
                        ),
                      ),
                    ),
                    if (isPinned) ...[
                      const SizedBox(width: AppSpacing.xs),
                      const _PinnedSpaceIndicator(),
                    ],
                  ],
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

class _PinnedSpaceIndicator extends StatelessWidget {
  const _PinnedSpaceIndicator();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '已置顶',
      child: ExcludeSemantics(
        child: Icon(
          key: SpacesSpaceCard.pinnedIndicatorKey,
          AppIcons.pin,
          color: AppColors.primary,
          size: AppIconTokens.xs,
        ),
      ),
    );
  }
}
