import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spaces_tokens.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/spaces/presentation/pages/space_detail_page.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_pool_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/space_accent_colors_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_actions.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_sections.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_invite_share.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/features/tasks/presentation/providers/space_task_stats_provider.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/models/space_task_stats.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_context_menu.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _SpacesPageMenuAction { join, create }

class SpacesPage extends ConsumerStatefulWidget {
  const SpacesPage({super.key});

  @override
  ConsumerState<SpacesPage> createState() => _SpacesPageState();
}

class _SpacesPageState extends ConsumerState<SpacesPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacesAsync = ref.watch(sortedSpacesProvider);
    final spaces = spacesAsync.valueOrNull ?? const [];
    final pinnedSpaceIds = ref.watch(pinnedSpaceIdsProvider).toSet();
    final pendingApplications =
        ref.watch(pendingSpaceApplicationsProvider).valueOrNull ?? const [];
    final sharedTasksAsync = ref.watch(sharedTasksProvider);
    final sharedTasks = ref.watch(myPendingSharedTasksProvider);
    final unclaimedTasks = ref.watch(unclaimedSharedTasksProvider);
    final myAssignedTasks = ref.watch(myAssignedSharedTasksProvider);
    final taskStatsAsync = ref.watch(spaceTaskStatsProvider);
    final taskStats =
        taskStatsAsync.valueOrNull ?? const <String, SpaceTaskStats>{};
    final activeMembers =
        ref.watch(activeSpaceMembersProvider).valueOrNull ?? const [];
    final accentColorValues = ref.watch(spaceAccentColorsProvider);
    final recentActivities =
        ref.watch(recentSpaceActivityProvider).valueOrNull ?? const [];
    final membersBySpace = <String, List<SpaceMember>>{};
    for (final member in activeMembers) {
      membersBySpace.putIfAbsent(member.spaceId, () => []).add(member);
    }
    final bottomInset = AppPageLayoutTokens.bottomInset(context);
    final rowCount = spaces.length + pendingApplications.length;
    final isLoadingSharedTasks =
        sharedTasksAsync.isLoading && !sharedTasksAsync.hasValue;
    final hasSharedTasksLoadError =
        sharedTasksAsync.hasError && !sharedTasksAsync.hasValue;
    void openSpace(Space space) {
      Navigator.of(context).push(
        appSecondaryPageRoute(
          builder: (_) => SpaceDetailPage(space: space),
        ),
      );
    }

    void openSharedPool(SharedPoolFilter initialFilter) {
      if (hasSharedTasksLoadError) {
        ref.invalidate(sharedTasksProvider);
      }
      Navigator.of(context).push(
        appSecondaryPageRoute(
          builder: (_) => SharedPoolPage(initialFilter: initialFilter),
        ),
      );
    }

    Future<void> inviteMember() async {
      final selectedSpace = await showAppBottomSheet<Space>(
        context: context,
        builder: (sheetContext) => _SpacesInvitePickerSheet(
          spaces: spaces,
          onSelected: (space) => Navigator.of(sheetContext).pop(space),
        ),
      );
      if (selectedSpace == null || !context.mounted) return;
      await shareSpaceInvite(context: context, space: selectedSpace);
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget buildSpaceRow(int index) {
      final isPending = index >= spaces.length;
      final space = isPending
          ? pendingApplications[index - spaces.length]
          : spaces[index];
      final stats = taskStats[space.id] ?? SpaceTaskStats.empty;
      final isPinned = pinnedSpaceIds.contains(space.id);
      return AppSlidableActionRow(
        key: ValueKey('space-actions-${space.id}'),
        groupTag: 'space-actions',
        surfaceStyle: AppSlidableSurfaceStyle.divider,
        showBottomDivider: false,
        endActions: [
          if (!isPending)
            AppSlidableAction(
              icon: AppIcons.pin,
              label: isPinned ? '取消置顶' : '置顶',
              backgroundColor: isPinned ? AppColors.warning : AppColors.primary,
              onPressed: () =>
                  ref.read(pinnedSpaceIdsProvider.notifier).toggle(space.id),
            ),
        ],
        child: SpacesSpaceCard(
          space: space,
          isDark: isDark,
          isFirst: index == 0,
          isLast: index == rowCount - 1,
          showDivider: index < rowCount - 1,
          showTaskStats: !isPending && taskStatsAsync.hasValue,
          isPinned: !isPending && isPinned,
          subtitle: isPending
              ? '${l10n.spacesStatusPending} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}'
              : '${l10n.spacesMembers(space.memberCount)} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
          members: isPending ? const [] : membersBySpace[space.id] ?? const [],
          accentColorValue: accentColorValues[space.id],
          activeTaskCount: stats.pendingCount,
          completedTaskCount: stats.completedCount,
          contextMenuItems: isPending
              ? const []
              : [
                  AppContextMenuItem<void>(
                    label: '进入空间',
                    icon: AppIcons.chevron_right,
                    onPressed: () => openSpace(space),
                  ),
                  AppContextMenuItem<void>(
                    label: isPinned ? '取消置顶' : '置顶',
                    icon: AppIcons.pin,
                    onPressed: () => ref
                        .read(pinnedSpaceIdsProvider.notifier)
                        .toggle(space.id),
                  ),
                  AppContextMenuItem<void>(
                    label: '更换空间颜色',
                    icon: AppIcons.palette_outlined,
                    onPressed: () => chooseSpaceAccentColor(
                      context: context,
                      ref: ref,
                      spaceId: space.id,
                    ),
                  ),
                ],
          onTap: isPending ? null : () => openSpace(space),
        ),
      );
    }

    return AppSlidableActionScope(
      child: AppLargeTitlePageScaffold(
        title: l10n.navSpaces,
        expandedHeight: AppLargeTitleTokens.compactExpandedHeight,
        actions: [
          AppHeaderRoundMenuAction<_SpacesPageMenuAction>(
            icon: AppIcons.plus,
            tooltip: '${l10n.spacesJoinSpace} / ${l10n.spacesCreateSpace}',
            items: [
              AppHeaderRoundMenuActionItem(
                value: _SpacesPageMenuAction.join,
                label: l10n.spacesJoinSpace,
                icon: AppIcons.groups_outlined,
              ),
              AppHeaderRoundMenuActionItem(
                value: _SpacesPageMenuAction.create,
                label: l10n.spacesCreateSpace,
                icon: AppIcons.add_rounded,
              ),
            ],
            onSelected: (value) {
              switch (value) {
                case _SpacesPageMenuAction.join:
                  joinSpaceByCode(context: context, ref: ref);
                case _SpacesPageMenuAction.create:
                  createSpace(context: context, ref: ref);
              }
            },
          ),
        ],
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.lg,
              AppSpacing.pageHorizontal,
              AppSpacing.xs,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppPressableSurface(
                    onPressed: () => openSharedPool(SharedPoolFilter.all),
                    semanticLabel: isLoadingSharedTasks
                        ? l10n.spacesSharedTasksLoading
                        : hasSharedTasksLoadError
                            ? l10n.spacesSharedTasksLoadFailedRetry
                            : l10n.spacesPendingTasksAccessibilityLabel(
                                sharedTasks.length,
                              ),
                    borderRadius: AppShapes.smoothBorderRadius(
                      AppSpacesTokens.cardRadius,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        AppIconBadge(
                          icon: AppIcons.inbox_outlined,
                          backgroundColor: isDark
                              ? AppColors.darkPrimaryLight
                              : AppColors.primaryLight,
                          iconColor: isDark
                              ? AppColors.darkPrimary
                              : AppColors.primary,
                          shape: AppIconBadgeShape.circle,
                          size: AppSpacesTokens.cardAvatarSize,
                          iconSize: AppSpacesTokens.cardAvatarIconSize,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '待我处理',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color: isDark
                                          ? AppColors.darkTextPrimary
                                          : AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              Text(
                                isLoadingSharedTasks
                                    ? l10n.spacesSharedTasksLoading
                                    : hasSharedTasksLoadError
                                        ? l10n.spacesSharedTasksLoadFailedRetry
                                        : sharedTasks.isEmpty
                                            ? '查看所有空间共享任务'
                                            : '${sharedTasks.length} 项共享任务等待你处理',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: isDark
                                          ? AppColors.darkTextTertiary
                                          : AppColors.textTertiary,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        if (isLoadingSharedTasks)
                          SizedBox.square(
                            dimension: AppSpacesTokens.cardChevronSize,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              semanticsLabel: l10n.spacesSharedTasksLoading,
                            ),
                          )
                        else if (hasSharedTasksLoadError)
                          Icon(
                            AppIcons.restart_alt_outlined,
                            color:
                                isDark ? AppColors.darkError : AppColors.error,
                            size: AppSpacesTokens.cardChevronSize,
                          )
                        else
                          Text(
                            '${sharedTasks.length}',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: sharedTasks.isEmpty
                                      ? (isDark
                                          ? AppColors.darkTextTertiary
                                          : AppColors.textTertiary)
                                      : (isDark
                                          ? AppColors.darkPrimary
                                          : AppColors.primary),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        const SizedBox(width: AppSpacing.xs),
                        Icon(
                          AppIcons.chevron_right,
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary,
                          size: AppSpacesTokens.cardChevronSize,
                        ),
                      ],
                    ),
                  ),
                  AnimatedSize(
                    duration: AppMotion.sectionExpand,
                    curve: AppMotion.standard,
                    alignment: Alignment.topCenter,
                    child: sharedTasks.isEmpty
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _SpacesTaskFilterShortcut(
                                    label: l10n.sharedPoolFilterUnclaimed,
                                    count: unclaimedTasks.length,
                                    onPressed: () => openSharedPool(
                                      SharedPoolFilter.unclaimed,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: AppSpacing.xl,
                                  child: VerticalDivider(
                                    width: 1,
                                    color: isDark
                                        ? AppColors.darkBorder
                                        : AppColors.borderSubtle,
                                  ),
                                ),
                                Expanded(
                                  child: _SpacesTaskFilterShortcut(
                                    label: l10n.sharedPoolFilterMine,
                                    count: myAssignedTasks.length,
                                    onPressed: () => openSharedPool(
                                      SharedPoolFilter.mine,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          if (rowCount > 0)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.lg,
                AppSpacing.pageHorizontal,
                AppSpacing.xs,
              ),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Text(
                      '协作空间',
                      style: AppTypography.sectionTitle.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      '$rowCount',
                      style: AppTypography.meta.copyWith(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (rowCount > 0)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.none,
                AppSpacing.pageHorizontal,
                AppSpacing.xs,
              ),
              sliver: SliverList.builder(
                itemCount: rowCount,
                itemBuilder: (context, index) => buildSpaceRow(index),
              ),
            ),
          if (rowCount == 0)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.sm,
                AppSpacing.pageHorizontal,
                AppSpacing.none,
              ),
              sliver: SliverToBoxAdapter(
                child: SpacesPageSections(
                  isDark: isDark,
                  spacesAsync: spacesAsync,
                  taskStats: taskStats,
                  membersBySpace: membersBySpace,
                  accentColorValues: accentColorValues,
                  onOpenSpace: openSpace,
                  onJoinSpace: () =>
                      joinSpaceByCode(context: context, ref: ref),
                ),
              ),
            ),
          if (spaces.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.lg,
                AppSpacing.pageHorizontal,
                bottomInset,
              ),
              sliver: SliverToBoxAdapter(
                child: SpacesRecentActivitySection(
                  activities: recentActivities,
                  spaces: spaces,
                  membersBySpace: membersBySpace,
                  accentColorValues: accentColorValues,
                  onOpenSpace: openSpace,
                  onInviteMember: inviteMember,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SpacesInvitePickerSheet extends StatelessWidget {
  const _SpacesInvitePickerSheet({
    required this.spaces,
    required this.onSelected,
  });

  final List<Space> spaces;
  final ValueChanged<Space> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBottomSheetScaffold(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.md3,
            AppSpacing.pageHorizontal,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.spacesInvitePickerTitle,
                style: AppTypography.sectionTitle.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.spacesInvitePickerHint,
                style: AppTypography.bodySmall.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final space in spaces)
                AppPressableSurface(
                  key: ValueKey('spaces-invite-picker-${space.id}'),
                  onPressed: () => onSelected(space),
                  semanticLabel: '${space.name}, ${l10n.spacesShareInvite}',
                  borderRadius: AppShapes.smoothBorderRadius(
                    AppSpacesTokens.cardRadius,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      AppIconBadge(
                        icon: space.type == 'class'
                            ? AppIcons.school_outlined
                            : AppIcons.groups_outlined,
                        backgroundColor: isDark
                            ? AppColors.darkPrimaryLight
                            : AppColors.primaryLight,
                        iconColor:
                            isDark ? AppColors.darkPrimary : AppColors.primary,
                        shape: AppIconBadgeShape.circle,
                        size: AppSpacesTokens.cardAvatarSize,
                        iconSize: AppSpacesTokens.cardAvatarIconSize,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              space.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyMedium.copyWith(
                                color: colors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs2),
                            Text(
                              l10n.spacesMembers(space.memberCount),
                              style: AppTypography.caption.copyWith(
                                color: colors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        AppIcons.share,
                        size: AppSpacing.md2,
                        color: colors.textTertiary,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpacesTaskFilterShortcut extends StatelessWidget {
  const _SpacesTaskFilterShortcut({
    required this.label,
    required this.count,
    required this.onPressed,
  });

  final String label;
  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressableSurface(
      key: ValueKey('spaces-task-filter-$label'),
      onPressed: onPressed,
      semanticLabel: '$label，$count 项共享任务',
      customBorder: AppShapes.smoothRect(AppSpacesTokens.cardRadius),
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$count',
            style: AppTypography.bodyMedium.copyWith(
              color: count > 0 ? colors.primary : colors.textTertiary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.captionBold.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
