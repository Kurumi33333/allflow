// ignore_for_file: unused_element

import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/shared/widgets/shared_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';

class SharedPoolPage extends ConsumerStatefulWidget {
  const SharedPoolPage({
    super.key,
    this.initialFilter = SharedPoolFilter.all,
  });

  final SharedPoolFilter initialFilter;

  @override
  ConsumerState<SharedPoolPage> createState() => _SharedPoolPageState();
}

class _SharedPoolPageState extends ConsumerState<SharedPoolPage> {
  late SharedPoolFilter _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  Future<void> _ignoreTask(SharedTask task) async {
    try {
      await ref.read(sharedTasksProvider.notifier).ignoreTask(task.id);
    } catch (error) {
      _showActionError(error);
    }
  }

  Future<void> _pullTask(SharedTask task) async {
    try {
      await ref.read(sharedTasksProvider.notifier).pullTask(task);
    } catch (error) {
      _showActionError(error);
    }
  }

  Future<void> _claimAndPullTask(SharedTask task) async {
    try {
      final claimed =
          await ref.read(sharedTasksProvider.notifier).claimSharedTask(task);
      await ref.read(sharedTasksProvider.notifier).pullTask(claimed);
    } catch (error) {
      _showActionError(error);
    }
  }

  Future<void> _completeTask(SharedTask task) async {
    try {
      await ref
          .read(taskActionsProvider.notifier)
          .completeAssignedSharedTask(task);
    } catch (error) {
      _showActionError(error);
    }
  }

  void _showActionError(Object error) {
    if (mounted) showAppFeedbackSnackBar(context, error.toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tasksAsync = ref.watch(sharedTasksProvider);
    final tasks = ref.watch(myPendingSharedTasksProvider);
    final unclaimedTasks = ref.watch(unclaimedSharedTasksProvider);
    final myAssignedTasks = ref.watch(myAssignedSharedTasksProvider);
    final currentUserId = currentUserIdOrLocal();
    final unclaimedCount = unclaimedTasks.length;
    final mineCount = myAssignedTasks.length;
    final filteredTasks = switch (_filter) {
      SharedPoolFilter.all => tasks,
      SharedPoolFilter.unclaimed => unclaimedTasks,
      SharedPoolFilter.mine => myAssignedTasks,
    };
    final filteredEmptyMessage = switch (_filter) {
      SharedPoolFilter.all => l10n.spacesSharedPoolEmpty,
      SharedPoolFilter.unclaimed => l10n.sharedPoolNoUnclaimedTasks,
      SharedPoolFilter.mine => l10n.sharedPoolNoMineTasks,
    };
    final groups =
        _groupTasksBySpace(filteredTasks, l10n.sharedPoolUnknownSpace);
    final members =
        ref.watch(activeSpaceMembersProvider).valueOrNull ?? const [];
    return AppLargeTitlePageScaffold(
      title: '待我处理',
      subtitle:
          tasksAsync.hasValue ? '${tasks.length} 项来自你加入的空间' : '来自你加入的所有空间',
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: '返回',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      slivers: [
        if (tasksAsync.isLoading && !tasksAsync.hasValue)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (tasksAsync.hasError && !tasksAsync.hasValue)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                child: AppEmptyState(
                  icon: AppIcons.error_outline,
                  message: l10n.authUnknownError,
                  variant: AppEmptyStateVariant.quiet,
                ),
              ),
            ),
          )
        else if (tasks.isEmpty)
          SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                  child: AppEmptyState(
                    icon: AppIcons.inbox_outlined,
                    message: filteredEmptyMessage,
                    variant: AppEmptyStateVariant.quiet,
                  ),
                ),
              ))
        else ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.sm,
                AppSpacing.pageHorizontal,
                AppSpacing.sm,
              ),
              child: AppSegmentedControl<SharedPoolFilter>(
                value: _filter,
                onChanged: (value) => setState(() => _filter = value),
                items: [
                  AppSegmentedControlItem(
                    value: SharedPoolFilter.all,
                    label: l10n.sharedPoolFilterAll,
                    trailing: _FilterCount(tasks.length),
                  ),
                  AppSegmentedControlItem(
                    value: SharedPoolFilter.unclaimed,
                    label: l10n.sharedPoolFilterUnclaimed,
                    trailing: _FilterCount(unclaimedCount),
                  ),
                  AppSegmentedControlItem(
                    value: SharedPoolFilter.mine,
                    label: l10n.sharedPoolFilterMine,
                    trailing: _FilterCount(mineCount),
                  ),
                ],
              ),
            ),
          ),
          if (filteredTasks.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
                  child: AppEmptyState(
                    icon: AppIcons.inbox_outlined,
                    message: filteredEmptyMessage,
                    variant: AppEmptyStateVariant.quiet,
                  ),
                ),
              ),
            )
          else
            for (final group in groups) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageHorizontal,
                    AppSpacing.md,
                    AppSpacing.pageHorizontal,
                    AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          group.name,
                          style: AppTypography.sectionTitle.copyWith(
                            color: AppColors.of(context).textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        l10n.sharedPoolSpaceTaskCount(group.tasks.length),
                        style: AppTypography.caption.copyWith(
                          color: AppColors.of(context).textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  0,
                  AppSpacing.pageHorizontal,
                  AppSpacing.xs,
                ),
                sliver: SliverList.builder(
                  itemCount: group.tasks.length,
                  itemBuilder: (context, index) {
                    final task = group.tasks[index];
                    return SharedTaskCard(
                      task: task,
                      onIgnore: () => _ignoreTask(task),
                      onAdd: () => _pullTask(task),
                      onClaim: task.assigneeId == null
                          ? () => _claimAndPullTask(task)
                          : null,
                      onComplete: task.assigneeId == currentUserId
                          ? () => _completeTask(task)
                          : null,
                      currentUserId: currentUserId,
                      assigneeName: members
                          .where((member) => member.userId == task.assigneeId)
                          .map((member) => member.displayName?.trim())
                          .firstWhere(
                            (name) => name != null && name.isNotEmpty,
                            orElse: () => null,
                          ),
                    );
                  },
                ),
              ),
            ],
        ],
      ],
    );
  }
}

enum SharedPoolFilter { all, unclaimed, mine }

class _SharedTaskSpaceGroup {
  const _SharedTaskSpaceGroup(this.name, this.tasks);

  final String name;
  final List<SharedTask> tasks;
}

List<_SharedTaskSpaceGroup> _groupTasksBySpace(
  List<SharedTask> tasks,
  String unknownSpaceName,
) {
  final grouped = <String, _SharedTaskSpaceGroup>{};
  for (final task in tasks) {
    final displayName = task.spaceName.trim().isEmpty
        ? unknownSpaceName
        : task.spaceName.trim();
    final group = grouped.putIfAbsent(
      task.spaceId,
      () => _SharedTaskSpaceGroup(displayName, <SharedTask>[]),
    );
    group.tasks.add(task);
  }

  final groups = grouped.values.toList();
  for (final group in groups) {
    group.tasks.sort((a, b) => a.dueAt.compareTo(b.dueAt));
  }
  groups.sort((a, b) {
    final dueComparison = a.tasks.first.dueAt.compareTo(b.tasks.first.dueAt);
    return dueComparison == 0
        ? a.name.toLowerCase().compareTo(b.name.toLowerCase())
        : dueComparison;
  });
  return groups;
}

class _FilterCount extends StatelessWidget {
  const _FilterCount(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$count',
      style: AppTypography.caption.copyWith(
        color: AppColors.of(context).textTertiary,
      ),
    );
  }
}
