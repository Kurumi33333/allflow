import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spaces_tokens.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_member_avatar.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/shared/widgets/actions/app_context_menu.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:flutter/material.dart';

class SpacesSpaceCard extends StatelessWidget {
  static const pinnedIndicatorKey = ValueKey('spaces-space-card-pinned');

  const SpacesSpaceCard({
    super.key,
    required this.space,
    required this.isDark,
    required this.subtitle,
    this.onTap,
    this.isPinned = false,
    this.activeTaskCount = 0,
    this.completedTaskCount = 0,
    this.members = const [],
    this.accentColorValue,
    this.contextMenuItems = const [],
    this.isFirst = true,
    this.isLast = true,
    this.showDivider = false,
    this.showTaskStats = true,
  });

  final Space space;
  final bool isDark;
  final VoidCallback? onTap;
  final String subtitle;
  final bool isPinned;
  final int activeTaskCount;
  final int completedTaskCount;
  final List<SpaceMember> members;
  final int? accentColorValue;
  final List<AppContextMenuItem<void>> contextMenuItems;
  final bool isFirst;
  final bool isLast;
  final bool showDivider;
  final bool showTaskStats;

  @override
  Widget build(BuildContext context) {
    final isClass = space.type == 'class';
    final selectedAccent =
        accentColorValue == null ? null : Color(accentColorValue!);
    final accent = isClass
        ? (selectedAccent ??
            (isDark ? AppColors.darkPrimary : AppColors.primary))
        : Colors.white;
    final background = selectedAccent != null
        ? selectedAccent.withValues(alpha: isDark ? 0.24 : 0.14)
        : isClass
            ? (isDark ? AppColors.darkPrimaryLight : AppColors.primaryLight)
            : (isDark ? AppColors.darkSuccess : AppColors.success);
    final badgeIconColor = selectedAccent ?? accent;
    final progressColor = selectedAccent ??
        (isClass
            ? (isDark ? AppColors.darkPrimary : AppColors.primary)
            : (isDark ? AppColors.darkSuccess : AppColors.success));
    final titleColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final subtitleColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
    final surfaceColor = isDark ? AppColors.darkSurfaceRaised : AppColors.card;
    final borderRadius = AppShapes.smoothBorderRadiusOnly(
      topLeft: isFirst ? AppSpacesTokens.cardRadius : 0,
      topRight: isFirst ? AppSpacesTokens.cardRadius : 0,
      bottomLeft: isLast ? AppSpacesTokens.cardRadius : 0,
      bottomRight: isLast ? AppSpacesTokens.cardRadius : 0,
    );

    return AppContextMenuRegion<void>(
      items: contextMenuItems,
      enabled: contextMenuItems.isNotEmpty,
      liftRadius: AppSpacesTokens.cardRadius,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppPressableSurface(
            onPressed: onTap,
            semanticLabel: '${space.name}, $subtitle',
            backgroundColor: surfaceColor,
            borderRadius: borderRadius,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                AppIconBadge(
                  icon: isClass
                      ? AppIcons.school_outlined
                      : AppIcons.groups_outlined,
                  backgroundColor: background,
                  iconColor: badgeIconColor,
                  shape: AppIconBadgeShape.circle,
                  size: AppSpacesTokens.cardAvatarSize,
                  iconSize: AppSpacesTokens.cardAvatarIconSize,
                  opticalOffsetX: isClass
                      ? AppIconTokens.opticalOffsetNone
                      : AppIconTokens.peopleBadgeOpticalOffsetX,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _SpaceTitleBlock(
                    title: space.name,
                    subtitle: subtitle,
                    titleColor: titleColor,
                    subtitleColor: subtitleColor,
                    isPinned: isPinned,
                    showTaskStats: showTaskStats,
                    activeTaskCount: activeTaskCount,
                    completedTaskCount: completedTaskCount,
                    progressColor: progressColor,
                  ),
                ),
                if (members.isNotEmpty) ...[
                  const SizedBox(width: AppSpacing.sm),
                  _SpaceMemberAvatarStack(
                    members: members,
                    isDark: isDark,
                    accentColor: selectedAccent,
                  ),
                ],
                if (onTap != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    AppIcons.chevron_right,
                    color: subtitleColor,
                    size: AppSpacesTokens.cardChevronSize,
                  ),
                ],
              ],
            ),
          ),
          if (showDivider)
            ColoredBox(
              color: surfaceColor,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.md +
                      AppSpacesTokens.cardAvatarSize +
                      AppSpacing.sm,
                  end: AppSpacing.md,
                ),
                child: Divider(
                  height: 1,
                  color: isDark ? AppColors.darkBorder : AppColors.borderSubtle,
                ),
              ),
            ),
        ],
      ),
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
    required this.showTaskStats,
    required this.activeTaskCount,
    required this.completedTaskCount,
    required this.progressColor,
  });

  final String title;
  final String subtitle;
  final Color titleColor;
  final Color subtitleColor;
  final bool isPinned;
  final bool showTaskStats;
  final int activeTaskCount;
  final int completedTaskCount;
  final Color progressColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleLarge.copyWith(color: titleColor),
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
          style: AppTypography.meta.copyWith(color: subtitleColor),
        ),
        if (showTaskStats) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            '我的待办 $activeTaskCount  ·  已完成 $completedTaskCount',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodySmall.copyWith(color: subtitleColor),
          ),
          if (activeTaskCount > 0) ...[
            const SizedBox(height: AppSpacing.xs),
            ClipPath(
              clipper: ShapeBorderClipper(
                shape: AppShapes.smoothRect(AppSpacing.micro),
              ),
              child: LinearProgressIndicator(
                value:
                    completedTaskCount / (activeTaskCount + completedTaskCount),
                minHeight: 2,
                backgroundColor: subtitleColor.withValues(alpha: 0.16),
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _SpaceMemberAvatarStack extends StatelessWidget {
  const _SpaceMemberAvatarStack({
    required this.members,
    required this.isDark,
    this.accentColor,
  });

  final List<SpaceMember> members;
  final bool isDark;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final visibleMembers = members.take(AppSpacesTokens.memberPreviewLimit);
    final overflowCount = members.length - AppSpacesTokens.memberPreviewLimit;
    final showOverflow = overflowCount > 0;
    final avatarCount = visibleMembers.length + (showOverflow ? 1 : 0);
    final size = AppSpacesTokens.memberAvatarSize;
    final step = size - AppSpacesTokens.memberAvatarOverlap;
    final surfaceColor = isDark ? AppColors.darkSurfaceRaised : AppColors.card;
    final initialColor =
        accentColor ?? (isDark ? AppColors.darkPrimary : AppColors.primary);
    final stackWidth = size + (avatarCount - 1) * step;
    final memberNames = members.map(_memberName).join('、');

    return Semantics(
      label: '空间成员：$memberNames',
      child: ExcludeSemantics(
        child: SizedBox(
          width: stackWidth,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var index = 0; index < visibleMembers.length; index++)
                Positioned(
                  left: index * step,
                  child: SpaceMemberAvatar(
                    member: visibleMembers.elementAt(index),
                    size: size,
                    borderWidth: AppSpacesTokens.memberAvatarBorderWidth,
                    surfaceColor: surfaceColor,
                    initialColor: initialColor,
                    accentColor: accentColor,
                  ),
                ),
              if (showOverflow)
                Positioned(
                  left: visibleMembers.length * step,
                  child: Container(
                    width: size,
                    height: size,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDark
                          ? AppColors.darkSurfaceMuted
                          : AppColors.surfaceMuted,
                      border: Border.all(
                        color: surfaceColor,
                        width: AppSpacesTokens.memberAvatarBorderWidth,
                      ),
                    ),
                    child: Text(
                      '+$overflowCount',
                      style: AppTypography.micro.copyWith(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _memberName(SpaceMember member) {
    final displayName = member.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) return displayName;
    final shortId = member.userId.length > 4
        ? member.userId.substring(0, 4)
        : member.userId;
    return '成员 $shortId';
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
