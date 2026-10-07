import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/spaces/presentation/pages/space_detail_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_actions.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_page_sections.dart';
import 'package:allflow/features/spaces/presentation/widgets/spaces_space_card.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_context_menu.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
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
    final pendingSharedTaskSpaceIds =
        ref.watch(pendingSharedTaskSpaceIdsProvider).values;
    final currentMemberName = ref.watch(settingsProvider).displayName;
    final taskStats = _spaceTaskStats(
      ref.watch(todayTasksProvider).valueOrNull ?? const [],
    );
    final bottomInset = AppPageLayoutTokens.bottomInset(context);
    final rows = [...spaces, ...pendingApplications];
    void openSpace(Space space) {
      Navigator.of(context).push(
        appSecondaryPageRoute(
          builder: (_) => SpaceDetailPage(space: space),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppSlidableActionScope(
      child: AppLargeTitlePageScaffold(
        title: l10n.navSpaces,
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
          if (rows.isEmpty)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.sm,
                AppSpacing.pageHorizontal,
                bottomInset,
              ),
              sliver: SliverToBoxAdapter(
                child: SpacesPageSections(
                  isDark: isDark,
                  spacesAsync: spacesAsync,
                  pendingSharedTaskSpaceIds: pendingSharedTaskSpaceIds,
                  activeTaskCounts: taskStats.active,
                  completedTaskCounts: taskStats.completed,
                  onOpenSpace: openSpace,
                  onJoinSpace: () =>
                      joinSpaceByCode(context: context, ref: ref),
                ),
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.sm,
                AppSpacing.pageHorizontal,
                bottomInset,
              ),
              sliver: SliverList.builder(
                itemCount: rows.length,
                itemBuilder: (context, index) {
                  final rowIndex = index;
                  final isPending = rowIndex >= spaces.length;
                  final space = rows[rowIndex];
                  final isPinned = pinnedSpaceIds.contains(space.id);
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index == rows.length - 1
                          ? AppSpacing.none
                          : AppSpacing.cardGap,
                    ),
                    child: AppSlidableActionRow(
                      key: ValueKey('space-actions-${space.id}'),
                      groupTag: 'space-actions',
                      surfaceStyle: AppSlidableSurfaceStyle.divider,
                      showBottomDivider: false,
                      endActions: [
                        if (!isPending)
                          AppSlidableAction(
                            icon: AppIcons.pin,
                            label: isPinned ? '取消置顶' : '置顶',
                            backgroundColor: isPinned
                                ? AppColors.warning
                                : AppColors.primary,
                            onPressed: () => ref
                                .read(pinnedSpaceIdsProvider.notifier)
                                .toggle(space.id),
                          ),
                      ],
                      child: SpacesSpaceCard(
                        space: space,
                        isDark: isDark,
                        isPinned: !isPending && isPinned,
                        subtitle: isPending
                            ? '${l10n.spacesStatusPending} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}'
                            : '${l10n.spacesMembers(space.memberCount)} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
                        hasPendingSharedTasks: !isPending &&
                            pendingSharedTaskSpaceIds.contains(space.id),
                        activeTaskCount:
                            isPending ? 0 : taskStats.active[space.id] ?? 0,
                        completedTaskCount:
                            isPending ? 0 : taskStats.completed[space.id] ?? 0,
                        memberNames: isPending ? const [] : [currentMemberName],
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
                              ],
                        onTap: isPending ? null : () => openSpace(space),
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SpaceTaskStats {
  const _SpaceTaskStats({
    required this.active,
    required this.completed,
  });

  final Map<String, int> active;
  final Map<String, int> completed;
}

_SpaceTaskStats _spaceTaskStats(List<Task> tasks) {
  final active = <String, int>{};
  final completed = <String, int>{};
  for (final task in tasks) {
    final spaceId = task.spaceId;
    if (spaceId == null || spaceId.isEmpty || task.deletedAt != null) {
      continue;
    }
    final target = task.isCompleted ? completed : active;
    target.update(spaceId, (value) => value + 1, ifAbsent: () => 1);
  }
  return _SpaceTaskStats(active: active, completed: completed);
}
