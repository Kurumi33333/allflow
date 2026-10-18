import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spaces_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/models/space_recent_activity.dart';
import 'package:allflow/models/space_task_stats.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SpacesPageSections extends StatelessWidget {
  const SpacesPageSections({
    super.key,
    required this.isDark,
    required this.spacesAsync,
    required this.onOpenSpace,
    required this.onJoinSpace,
    this.taskStats = const <String, SpaceTaskStats>{},
    this.membersBySpace = const <String, List<SpaceMember>>{},
    this.accentColorValues = const <String, int>{},
  });

  final bool isDark;
  final AsyncValue<List<Space>> spacesAsync;
  final void Function(Space space) onOpenSpace;
  final VoidCallback onJoinSpace;
  final Map<String, SpaceTaskStats> taskStats;
  final Map<String, List<SpaceMember>> membersBySpace;
  final Map<String, int> accentColorValues;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _buildSpacesBody(context),
    );
  }

  List<Widget> _buildSpacesBody(BuildContext context) {
    final l10n = context.l10n;
    return spacesAsync.when(
      data: (spaces) {
        if (spaces.isEmpty) {
          return [
            AppEmptyState(
              icon: AppIcons.groups_outlined,
              message: l10n.spacesEmptyTitle,
              supportingText: l10n.spacesEmptySubtitle,
              actionLabel: l10n.spacesJoinSpace,
              onAction: onJoinSpace,
              variant: AppEmptyStateVariant.quiet,
            ),
          ];
        }

        return [
          for (var index = 0; index < spaces.length; index++) ...[
            SpacesSpaceCard(
              space: spaces[index],
              isDark: isDark,
              subtitle:
                  '${l10n.spacesMembers(spaces[index].memberCount)} · ${spaces[index].type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
              activeTaskCount: taskStats[spaces[index].id]?.pendingCount ?? 0,
              completedTaskCount:
                  taskStats[spaces[index].id]?.completedCount ?? 0,
              members: membersBySpace[spaces[index].id] ?? const [],
              accentColorValue: accentColorValues[spaces[index].id],
              onTap: () => onOpenSpace(spaces[index]),
            ),
            if (index != spaces.length - 1)
              const SizedBox(height: AppSpacesTokens.cardVerticalGap),
          ],
        ];
      },
      loading: () => [
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.xl),
          child: Center(child: CupertinoActivityIndicator()),
        ),
      ],
      error: (_, __) => [
        AppEmptyState(
          icon: AppIcons.error_outline,
          message: l10n.authUnknownError,
        ),
      ],
    );
  }
}

class SpacesRecentActivitySection extends StatelessWidget {
  const SpacesRecentActivitySection({
    super.key,
    required this.activities,
    required this.spaces,
    required this.membersBySpace,
    required this.accentColorValues,
    required this.onOpenSpace,
    required this.onInviteMember,
  });

  final List<SpaceRecentActivity> activities;
  final List<Space> spaces;
  final Map<String, List<SpaceMember>> membersBySpace;
  final Map<String, int> accentColorValues;
  final void Function(Space space) onOpenSpace;
  final VoidCallback onInviteMember;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final spacesById = {for (final space in spaces) space.id: space};
    final visibleActivities = activities
        .where((activity) => spacesById.containsKey(activity.spaceId))
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs2),
          child: Text(
            '最近协作',
            style: AppTypography.titleMedium.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        DecoratedBox(
          decoration: ShapeDecoration(
            color: AppColors.of(context).secondaryFill,
            shape: AppShapes.smoothRect(AppSpacing.lg),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: visibleActivities.isEmpty
                ? AppEmptyState(
                    icon: AppIcons.groups_outlined,
                    message: context.l10n.spacesActivityEmptyTitle,
                    supportingText: context.l10n.spacesActivityEmptyHint,
                    actionLabel: context.l10n.spacesInviteMember,
                    onAction: onInviteMember,
                    variant: AppEmptyStateVariant.inline,
                  )
                : Column(
                    children: [
                      for (var index = 0;
                          index < visibleActivities.length;
                          index++) ...[
                        _SpacesActivityRow(
                          activity: visibleActivities[index],
                          space: spacesById[visibleActivities[index].spaceId]!,
                          members: membersBySpace[
                                  visibleActivities[index].spaceId] ??
                              const [],
                          accentColorValue: accentColorValues[
                              visibleActivities[index].spaceId],
                          onTap: () => onOpenSpace(
                            spacesById[visibleActivities[index].spaceId]!,
                          ),
                        ),
                        if (index != visibleActivities.length - 1)
                          Divider(height: 1, color: colors.borderSubtle),
                      ],
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

class _SpacesActivityRow extends StatelessWidget {
  const _SpacesActivityRow({
    required this.activity,
    required this.space,
    required this.members,
    required this.accentColorValue,
    required this.onTap,
  });

  final SpaceRecentActivity activity;
  final Space space;
  final List<SpaceMember> members;
  final int? accentColorValue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final accent =
        accentColorValue == null ? colors.primary : Color(accentColorValue!);
    final action = _activityAction(activity.event.changedFields);
    final actor = _actorName(activity.event.updatedBy);

    return AppPressableSurface(
      key: ValueKey('spaces-activity-${space.id}'),
      onPressed: onTap,
      semanticLabel: '$actor $action「${activity.taskTitle}」，${space.name}',
      borderRadius: AppShapes.smoothBorderRadius(AppSpacesTokens.cardRadius),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs2),
      child: Row(
        children: [
          AppIconBadge(
            icon: _activityIcon(activity.event.changedFields),
            backgroundColor: accent.withValues(alpha: 0.12),
            iconColor: accent,
            shape: AppIconBadgeShape.circle,
            size: 36,
            iconSize: 18,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$actor $action「${activity.taskTitle}」',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${space.name} · ${formatTaskListTime(activity.event.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.meta.copyWith(
                    color: colors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Icon(
            AppIcons.chevron_right,
            size: AppSpacesTokens.cardChevronSize,
            color: colors.textTertiary,
          ),
        ],
      ),
    );
  }

  String _actorName(String userId) {
    if (userId == currentUserIdOrLocal()) return '你';
    for (final member in members) {
      if (member.userId == userId) {
        final name = member.displayName?.trim();
        if (name != null && name.isNotEmpty) return name;
      }
    }
    return '成员';
  }

  String _activityAction(List<String> fields) {
    if (fields.contains('completed')) return '完成了';
    if (fields.contains('assignee_id')) return '调整了负责人';
    if (fields.contains('status')) return '更新了进度';
    if (fields.contains('due_at')) return '调整了时间';
    if (fields.contains('created')) return '发布了';
    if (fields.contains('pulled')) return '加入了待办';
    if (fields.contains('title')) return '修改了标题';
    return '更新了';
  }

  IconData _activityIcon(List<String> fields) {
    if (fields.contains('completed')) return AppIcons.check_circle_outline;
    if (fields.contains('due_at')) return AppIcons.calendar_today_outlined;
    return AppIcons.notes_outlined;
  }
}
