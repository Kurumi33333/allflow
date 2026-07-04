import 'dart:math' as math;

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_spaces_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/actions/app_context_menu.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/app_notification_dot.dart';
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
    this.activeTaskCount = 0,
    this.completedTaskCount = 0,
    this.memberNames = const [],
    this.contextMenuItems = const [],
  });

  final Space space;
  final bool isDark;
  final VoidCallback? onTap;
  final String subtitle;
  final bool hasPendingSharedTasks;
  final bool isPinned;
  final int activeTaskCount;
  final int completedTaskCount;
  final List<String> memberNames;
  final List<AppContextMenuItem<void>> contextMenuItems;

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

    final card = AppCard(
      onTap: onTap,
      radius: AppSpacesTokens.cardRadius,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                    size: AppSpacesTokens.cardAvatarSize,
                    iconSize: AppSpacesTokens.cardAvatarIconSize,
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
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _SpaceTitleBlock(
                  title: space.name,
                  subtitle: subtitle,
                  titleColor: titleColor,
                  subtitleColor: subtitleColor,
                  isPinned: isPinned,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  AppIcons.chevron_right,
                  color: subtitleColor,
                  size: AppSpacesTokens.cardChevronSize,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              _SpaceStat(
                label: '进行中',
                value: activeTaskCount,
                isDark: isDark,
              ),
              const SizedBox(width: AppSpacing.lg),
              _SpaceStat(
                label: '已完成',
                value: completedTaskCount,
                isDark: isDark,
              ),
              const Spacer(),
              _MemberAvatarStack(
                count: space.memberCount,
                isDark: isDark,
                memberNames: memberNames,
              ),
            ],
          ),
        ],
      ),
    );

    return AppContextMenuRegion<void>(
      items: contextMenuItems,
      enabled: contextMenuItems.isNotEmpty,
      liftRadius: AppSpacesTokens.cardRadius,
      child: card,
    );
  }
}

class _SpaceTitleBlock extends StatelessWidget {
  const _SpaceTitleBlock({
    required this.title,
    required this.subtitle,
    required this.titleColor,
    required this.subtitleColor,
    required this.isPinned,
  });

  final String title;
  final String subtitle;
  final Color titleColor;
  final Color subtitleColor;
  final bool isPinned;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                title,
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.meta.copyWith(
            color: subtitleColor,
          ),
        ),
      ],
    );
  }
}

class _SpaceStat extends StatelessWidget {
  const _SpaceStat({
    required this.label,
    required this.value,
    required this.isDark,
  });

  final String label;
  final int value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final labelColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
    final valueColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.captionBold.copyWith(color: labelColor),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value.toString(),
          style: AppTypography.cardTitle.copyWith(color: valueColor),
        ),
      ],
    );
  }
}

class _MemberAvatarStack extends StatelessWidget {
  const _MemberAvatarStack({
    required this.count,
    required this.isDark,
    required this.memberNames,
  });

  final int count;
  final bool isDark;
  final List<String> memberNames;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();

    final visibleCount = math.min(count, AppSpacesTokens.memberPreviewLimit);
    final hasOverflow = count > visibleCount;
    final avatarCount = visibleCount + (hasOverflow ? 1 : 0);
    final width = AppSpacesTokens.memberAvatarSize +
        (avatarCount - 1) * AppSpacesTokens.memberAvatarOverlap;

    return SizedBox(
      width: width,
      height: AppSpacesTokens.memberAvatarSize,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = 0; index < visibleCount; index += 1)
            Positioned(
              right: (avatarCount - index - 1) *
                  AppSpacesTokens.memberAvatarOverlap,
              child: _MemberAvatar(
                index: index,
                isDark: isDark,
                name: index < memberNames.length ? memberNames[index] : null,
              ),
            ),
          if (hasOverflow)
            Positioned(
              right: 0,
              child: _MemberOverflowAvatar(count: count - visibleCount),
            ),
        ],
      ),
    );
  }
}

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({
    required this.index,
    required this.isDark,
    this.name,
  });

  final int index;
  final bool isDark;
  final String? name;

  static const _colors = [
    AppColors.primary,
    AppColors.warning,
    AppColors.success,
  ];

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark ? AppColors.darkSurfaceRaised : AppColors.card;
    final initial = _memberInitial(name);

    return Container(
      width: AppSpacesTokens.memberAvatarSize,
      height: AppSpacesTokens.memberAvatarSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _colors[index % _colors.length],
        border: Border.all(
          color: borderColor,
          width: AppSpacesTokens.memberAvatarBorderWidth,
        ),
      ),
      child: initial == null
          ? null
          : Text(
              initial,
              style: AppTypography.captionBold.copyWith(color: Colors.white),
            ),
    );
  }

  String? _memberInitial(String? rawName) {
    final trimmed = rawName?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed.substring(0, 1).toUpperCase();
  }
}

class _MemberOverflowAvatar extends StatelessWidget {
  const _MemberOverflowAvatar({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSpacesTokens.memberOverflowAvatarSize,
      height: AppSpacesTokens.memberOverflowAvatarSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceMuted,
        border: Border.all(
          color: AppColors.card,
          width: AppSpacesTokens.memberAvatarBorderWidth,
        ),
      ),
      child: Text(
        '+$count',
        style: AppTypography.captionBold.copyWith(
          color: AppColors.textTertiary,
        ),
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
