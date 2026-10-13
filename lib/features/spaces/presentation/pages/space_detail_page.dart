import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel.dart';
import 'package:allflow/shared/widgets/actions/app_capture_fab.dart';
import 'package:allflow/features/spaces/presentation/widgets/rename_space_dialog.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_activity_feed.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_invite_share.dart';
import 'package:allflow/features/spaces/presentation/pages/space_member_management_page.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_task_edit_page.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/shared/widgets/shared_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_modal_bottom_panel.dart';
import 'package:allflow/shared/widgets/app_skeleton.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/auth/current_user.dart';

enum _SpaceDetailMenuAction { members, rename, delete }

class SpaceDetailPage extends ConsumerStatefulWidget {
  const SpaceDetailPage({super.key, required this.space});

  final Space space;

  @override
  ConsumerState<SpaceDetailPage> createState() => _SpaceDetailPageState();
}

class _SpaceDetailPageState extends ConsumerState<SpaceDetailPage> {
  bool _showIgnoredTasks = false;
  bool _capturePanelCreated = false;
  bool _capturePanelVisible = false;
  late Space _space;

  @override
  void initState() {
    super.initState();
    _space = widget.space;
  }

  @override
  void didUpdateWidget(SpaceDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.space != widget.space) {
      _space = widget.space;
    }
  }

  void _ignoreTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).ignoreTask(task.id);
  }

  void _pullTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).pullTask(task);
  }

  Future<void> _claimAndPullTask(SharedTask task) async {
    try {
      final claimed =
          await ref.read(sharedTasksProvider.notifier).claimSharedTask(task);
      await ref.read(sharedTasksProvider.notifier).pullTask(claimed);
    } catch (error) {
      if (mounted) showAppFeedbackSnackBar(context, error.toString());
    }
  }

  Future<void> _completeAssignedTask(SharedTask task) async {
    try {
      await ref
          .read(taskActionsProvider.notifier)
          .completeAssignedSharedTask(task);
    } catch (error) {
      if (mounted) showAppFeedbackSnackBar(context, error.toString());
    }
  }

  Future<void> _restoreTask(SharedTask task) async {
    await ref.read(sharedTasksProvider.notifier).restoreIgnoredTask(task);
    if (!mounted) return;
    setState(() => _showIgnoredTasks = false);
  }

  void _openCreateSharedTask() {
    if (_capturePanelVisible) return;
    setState(() {
      _capturePanelCreated = true;
      _capturePanelVisible = true;
    });
  }

  void _closeCreateSharedTask() {
    if (!_capturePanelVisible) return;
    setState(() => _capturePanelVisible = false);
  }

  void _openEditSharedTask(SharedTask task) {
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => SharedTaskEditPage(
          space: _space,
          initialSharedTask: task,
        ),
      ),
    );
  }

  Future<void> _deleteSharedTask(SharedTask task) async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: context.l10n.sharedTaskDeleteTitle,
      message: context.l10n.sharedTaskDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(sharedTasksProvider.notifier).deleteSharedTask(task);
  }

  Future<void> _renameSpace() async {
    final nextName = await showRenameSpaceDialog(context, _space.name);
    if (nextName == null || !mounted) return;
    await ref.read(spacesProvider.notifier).renameSpace(
          id: _space.id,
          name: nextName,
        );
    if (!mounted) return;
    setState(() {
      _space = Space(
        id: _space.id,
        name: nextName,
        type: _space.type,
        ownerId: _space.ownerId,
        inviteCode: _space.inviteCode,
        memberCount: _space.memberCount,
        deletedAt: _space.deletedAt,
        createdAt: _space.createdAt,
        updatedAt: DateTime.now(),
      );
    });
  }

  Future<void> _deleteSpace() async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.spacesDeleteTitle,
      message: l10n.spacesDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(spacesProvider.notifier).removeSpace(_space.id);
    if (!mounted) return;
    Navigator.of(context).maybePop();
  }

  Future<void> _copyInviteCode() async {
    final inviteCode = _space.resolvedInviteCode;
    if (inviteCode.trim().isEmpty) return;
    await Clipboard.setData(ClipboardData(text: inviteCode));
    if (!mounted) return;
    showAppFeedbackSnackBar(context, context.l10n.spacesInviteCodeCopied);
  }

  void _handleSpaceMenuAction(_SpaceDetailMenuAction action) {
    switch (action) {
      case _SpaceDetailMenuAction.members:
        Navigator.of(context).push(
          appSecondaryPageRoute(
            builder: (_) => SpaceMemberManagementPage(space: _space),
          ),
        );
      case _SpaceDetailMenuAction.rename:
        _renameSpace();
      case _SpaceDetailMenuAction.delete:
        _deleteSpace();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final tasksAsync = ref.watch(sharedTasksBySpaceProvider(_space.id));
    final activityEvents =
        ref.watch(sharedTaskActivityBySpaceProvider(_space.id)).valueOrNull ??
            const [];
    final ignoredTasksAsync =
        ref.watch(ignoredSharedTasksBySpaceProvider(_space.id));
    final ignoredTasks = ignoredTasksAsync.value ?? const <SharedTask>[];
    final tasks = tasksAsync.value ?? const <SharedTask>[];
    final activeTasks = _showIgnoredTasks ? ignoredTasks : tasks;
    final activeTasksLoading =
        _showIgnoredTasks ? ignoredTasksAsync.isLoading : tasksAsync.isLoading;
    final permission = ref.watch(spacePermissionProvider(_space.id)).value;
    final members =
        ref.watch(spaceMembersProvider(_space.id)).valueOrNull ?? const [];
    final canPublish =
        ref.watch(sharedTaskCanPublishProvider(_space.id)).value ?? false;
    final showCreateFab =
        canPublish && (activeTasks.isNotEmpty || activeTasksLoading);
    final currentUserId = currentUserIdOrLocal();
    final canManageSpaceTasks = permission?.canManageMembers == true;
    final isActiveMember = permission?.status?.name == 'active';
    final inviteCode = _space.resolvedInviteCode;
    final hasInviteCode = inviteCode.isNotEmpty;
    final bottomInset = AppPageLayoutTokens.bottomInset(context);
    final captureProcessing = ref.watch(
      captureDraftsProvider.select((value) => value.isProcessing),
    );

    return AppLargeTitlePageScaffold(
      title: _space.name,
      expandedHeight: AppLargeTitleTokens.compactExpandedHeight,
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: '返回',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      actions: [
        AppHeaderRoundMenuAction<_SpaceDetailMenuAction>(
          icon: AppIcons.settings_outlined,
          tooltip: l10n.spacesManage,
          items: [
            AppHeaderRoundMenuActionItem(
              value: _SpaceDetailMenuAction.members,
              label: l10n.spacesManageMembers,
              icon: AppIcons.groups_outlined,
            ),
            AppHeaderRoundMenuActionItem(
              value: _SpaceDetailMenuAction.rename,
              label: l10n.spacesRename,
              icon: AppIcons.edit_outlined,
            ),
            AppHeaderRoundMenuActionItem(
              value: _SpaceDetailMenuAction.delete,
              label: l10n.spacesDeleteTitle,
              icon: AppIcons.delete_outline,
            ),
          ],
          onSelected: _handleSpaceMenuAction,
        ),
      ],
      slivers: [
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSpacing.pageHorizontal,
            top: AppSpacing.sm,
            right: AppSpacing.pageHorizontal,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate.fixed([
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.spacesDetailSharedTasks,
                      style: AppTypography.sectionTitle.copyWith(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (ignoredTasks.isNotEmpty)
                    AppButton(
                      label: _showIgnoredTasks
                          ? l10n.spacesDetailSharedTasks
                          : l10n.spacesIgnoredTasks,
                      size: AppActionSize.sm,
                      variant: AppActionVariant.tertiary,
                      expand: false,
                      onPressed: () => setState(
                        () => _showIgnoredTasks = !_showIgnoredTasks,
                      ),
                    ),
                ],
              ),
              if (hasInviteCode) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Text(
                      l10n.spacesJoinCode,
                      style: AppTypography.captionBold.copyWith(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    AppPressableSurface(
                      onPressed: _copyInviteCode,
                      tooltip: l10n.spacesCopyInviteCode,
                      semanticLabel: l10n.spacesCopyInviteCode,
                      customBorder: AppShapes.smoothRect(AppSpacing.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs2,
                        vertical: AppSpacing.xs2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            inviteCode,
                            style: AppTypography.captionBold.copyWith(
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Icon(
                            AppIcons.content_copy,
                            size: AppSpacing.md2,
                            color: isDark
                                ? AppColors.darkTextTertiary
                                : AppColors.textTertiary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    AppIconButton(
                      icon: AppIcons.share,
                      tooltip: l10n.spacesShareInvite,
                      semanticLabel: l10n.spacesShareInvite,
                      variant: AppActionVariant.tertiary,
                      size: AppActionSize.sm,
                      shadowEnabled: false,
                      onPressed: () => shareSpaceInvite(
                        context: context,
                        space: _space,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.blockGap),
              if (activeTasks.isEmpty && !activeTasksLoading)
                AppEmptyState(
                  icon: AppIcons.inbox_outlined,
                  message: _showIgnoredTasks
                      ? l10n.spacesNoIgnoredTasks
                      : l10n.spacesSharedPoolEmpty,
                  variant: AppEmptyStateVariant.quiet,
                  actionLabel: !_showIgnoredTasks && canPublish
                      ? l10n.sharedTaskCreateTitle
                      : null,
                  onAction: !_showIgnoredTasks && canPublish
                      ? _openCreateSharedTask
                      : null,
                ),
            ]),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageHorizontal,
          ),
          sliver: SliverToBoxAdapter(
            child: activeTasks.isEmpty && activeTasksLoading
                ? const AppSkeletonTaskList()
                : const SizedBox.shrink(),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(
            left: AppSpacing.pageHorizontal,
            right: AppSpacing.pageHorizontal,
            bottom: showCreateFab
                ? AppActionTokens.captureFabSize + AppSpacing.xl2
                : bottomInset,
          ),
          sliver: SliverList.builder(
            itemCount: activeTasks.length,
            itemBuilder: (context, index) {
              final task = activeTasks[index];
              return _SpaceDetailSharedTaskCard(
                task: task,
                ignored: _showIgnoredTasks,
                canManageSpaceTasks: canManageSpaceTasks,
                isActiveMember: isActiveMember,
                permissionUnknown: permission == null,
                currentUserId: currentUserId,
                assigneeName: members
                    .where((member) => member.userId == task.assigneeId)
                    .map((member) => member.displayName?.trim())
                    .firstWhere((name) => name != null && name.isNotEmpty,
                        orElse: () => null),
                onIgnore: () => _ignoreTask(task),
                onAdd: () => _pullTask(task),
                onClaim: () => _claimAndPullTask(task),
                onComplete: () => _completeAssignedTask(task),
                onRestore: () => _restoreTask(task),
                onEdit: () => _openEditSharedTask(task),
                onDelete: () => _deleteSharedTask(task),
              );
            },
          ),
        ),
        if (activityEvents.isNotEmpty)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.blockGap,
              AppSpacing.pageHorizontal,
              showCreateFab
                  ? AppActionTokens.captureFabSize + AppSpacing.xl2
                  : bottomInset,
            ),
            sliver: SliverToBoxAdapter(
              child: SpaceActivityFeed(
                events: activityEvents,
                members: members,
              ),
            ),
          ),
      ],
      overlays: [
        if (showCreateFab)
          Positioned(
            right: AppSpacing.pageHorizontal,
            bottom: MediaQuery.paddingOf(context).bottom +
                AppSpacing.pageHorizontal,
            child: AppCaptureFab(
              onPressed: _openCreateSharedTask,
              tooltip: l10n.sharedTaskCreateTitle,
              semanticLabel: l10n.sharedTaskCreateTitle,
            ),
          ),
        if (_capturePanelCreated)
          AppModalBottomPanel(
            visible: _capturePanelVisible,
            dismissEnabled: !captureProcessing,
            onDismiss: _closeCreateSharedTask,
            child: CapturePanel(
              key: const Key('space-detail-capture-panel'),
              isActive: _capturePanelVisible,
              targetSpace: _space,
              onDestinationOpening: _closeCreateSharedTask,
            ),
          ),
      ],
    );
  }
}

class _SpaceDetailSharedTaskCard extends ConsumerWidget {
  const _SpaceDetailSharedTaskCard({
    required this.task,
    required this.ignored,
    required this.canManageSpaceTasks,
    required this.isActiveMember,
    required this.permissionUnknown,
    required this.currentUserId,
    required this.assigneeName,
    required this.onIgnore,
    required this.onAdd,
    required this.onClaim,
    required this.onComplete,
    required this.onRestore,
    required this.onEdit,
    required this.onDelete,
  });

  final SharedTask task;
  final bool ignored;
  final bool canManageSpaceTasks;
  final bool isActiveMember;
  final bool permissionUnknown;
  final String currentUserId;
  final String? assigneeName;
  final VoidCallback onIgnore;
  final VoidCallback onAdd;
  final VoidCallback onClaim;
  final VoidCallback onComplete;
  final VoidCallback onRestore;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canManage = canManageSpaceTasks ||
        (task.createdBy == currentUserId && isActiveMember) ||
        (permissionUnknown &&
            (ref.watch(sharedTaskCanManageProvider(task)).value ?? false));
    return SharedTaskCard(
      task: task,
      ignored: ignored,
      canManage: canManage,
      onIgnore: onIgnore,
      onAdd: onAdd,
      onClaim: task.assigneeId == null ? onClaim : null,
      onComplete: task.assigneeId == currentUserId ? onComplete : null,
      assigneeName: assigneeName,
      currentUserId: currentUserId,
      onRestore: onRestore,
      onEdit: onEdit,
      onDelete: onDelete,
    );
  }
}
