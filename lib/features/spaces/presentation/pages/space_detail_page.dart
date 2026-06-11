import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/spaces/presentation/pages/space_member_management_page.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_task_edit_page.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_detail_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_dialog_action_row.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum _SpaceDetailMenuAction { inviteCode, members, rename, delete }

class SpaceDetailPage extends ConsumerStatefulWidget {
  const SpaceDetailPage({super.key, required this.space});

  final Space space;

  @override
  ConsumerState<SpaceDetailPage> createState() => _SpaceDetailPageState();
}

class _SpaceDetailPageState extends ConsumerState<SpaceDetailPage> {
  bool _canPublish = false;
  bool _showIgnoredTasks = false;
  int _permissionRequestId = 0;
  late Space _space;

  List<SharedTask> get _tasks {
    final all = ref.watch(sharedTasksProvider).value ?? const [];
    return all.where((task) => task.spaceId == _space.id).toList();
  }

  List<SharedTask> get _ignoredTasks {
    final all = ref.watch(ignoredSharedTasksProvider).value ?? const [];
    return all.where((task) => task.spaceId == _space.id).toList();
  }

  @override
  void initState() {
    super.initState();
    _space = widget.space;
    _refreshPublishPermission();
  }

  @override
  void didUpdateWidget(SpaceDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.space != widget.space) {
      _space = widget.space;
    }
    if (oldWidget.space.id != widget.space.id) {
      _refreshPublishPermission();
    }
  }

  void _ignoreTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).ignoreTask(task.id);
  }

  void _pullTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).pullTask(task);
  }

  Future<void> _restoreTask(SharedTask task) async {
    await ref.read(sharedTasksProvider.notifier).restoreIgnoredTask(task);
    if (!mounted) return;
    setState(() => _showIgnoredTasks = false);
  }

  String _currentUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    } catch (_) {
      return 'local_user';
    }
  }

  Future<void> _refreshPublishPermission() async {
    final requestId = ++_permissionRequestId;
    var allowed = false;
    try {
      allowed = await ref.read(sharedTaskRepositoryProvider).canPublish(
            spaceId: _space.id,
            userId: _currentUserId(),
          );
    } catch (_) {
      allowed = false;
    }
    if (!mounted || requestId != _permissionRequestId) return;
    setState(() => _canPublish = allowed);
  }

  void _openCreateSharedTask() {
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => CapturePage(targetSpace: _space),
      ),
    );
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
    final nextName = await _showRenameSpaceDialog(context, _space.name);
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
      case _SpaceDetailMenuAction.inviteCode:
        _copyInviteCode();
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
    final ignoredTasks = _ignoredTasks;
    final activeTasks = _showIgnoredTasks ? ignoredTasks : _tasks;
    final inviteCode = _space.resolvedInviteCode;
    final hasInviteCode = inviteCode.isNotEmpty;

    return AppPageScaffold(
      safeArea: false,
      extendBodyBehindAppBar: true,
      appBar: AppGlassAppBar(
        title: _space.name,
      ),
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
            if (hasInviteCode)
              AppHeaderRoundMenuActionItem(
                value: _SpaceDetailMenuAction.inviteCode,
                label: l10n.spacesCopyInviteCode,
                icon: AppIcons.content_copy,
              ),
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
      body: Stack(
        fit: StackFit.expand,
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppPageLayoutTokens.appBarHeaderActionContentInset(context),
              AppSpacing.pageHorizontal,
              AppActionTokens.captureFabSize + AppSpacing.xl2,
            ),
            children: [
              if (hasInviteCode) ...[
                _SpaceInviteCodeRow(
                  inviteCode: inviteCode,
                  isDark: isDark,
                  onCopy: _copyInviteCode,
                ),
                const SizedBox(height: AppSpacing.sectionGap),
              ],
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
              const SizedBox(height: AppSpacing.blockGap),
              if (activeTasks.isEmpty)
                AppEmptyState(
                  icon: AppIcons.inbox_outlined,
                  message: _showIgnoredTasks
                      ? l10n.spacesNoIgnoredTasks
                      : l10n.spacesSharedPoolEmpty,
                  variant: AppEmptyStateVariant.quiet,
                )
              else
                ...activeTasks.map(
                  (task) {
                    final canManage =
                        ref.watch(sharedTaskCanManageProvider(task)).value ??
                            false;
                    return SpaceDetailTaskCard(
                      task: task,
                      isDark: isDark,
                      ignored: _showIgnoredTasks,
                      canManage: canManage,
                      onIgnore: () => _ignoreTask(task),
                      onAdd: () => _pullTask(task),
                      onRestore: () => _restoreTask(task),
                      onEdit: () => _openEditSharedTask(task),
                      onDelete: () => _deleteSharedTask(task),
                    );
                  },
                ),
            ],
          ),
          if (_canPublish)
            Positioned(
              right: AppSpacing.pageHorizontal,
              bottom: MediaQuery.paddingOf(context).bottom +
                  AppSpacing.pageHorizontal,
              child: AppIconButton(
                onPressed: _openCreateSharedTask,
                tooltip: l10n.sharedTaskCreateTitle,
                semanticLabel: l10n.sharedTaskCreateTitle,
                icon: AppIcons.plus,
                variant: AppActionVariant.primary,
                size: AppActionSize.lg,
                buttonSize: AppActionTokens.captureFabSize,
                iconSize: AppActionTokens.captureFabIconSize,
                shadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: AppActionTokens.captureFabShadowAlpha,
                    ),
                    blurRadius: AppActionTokens.captureFabShadowBlurRadius,
                    offset: AppActionTokens.captureFabShadowOffset,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SpaceInviteCodeRow extends StatelessWidget {
  const _SpaceInviteCodeRow({
    required this.inviteCode,
    required this.isDark,
    required this.onCopy,
  });

  final String inviteCode;
  final bool isDark;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final primary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Row(
      children: [
        Icon(
          AppIcons.vpn_key_outlined,
          color: secondary,
          size: AppActionTokens.iconSize(AppActionSize.sm),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.spacesJoinCode,
                style: AppTypography.caption.copyWith(color: secondary),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                inviteCode,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleMedium.copyWith(color: primary),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        AppButton(
          label: l10n.spacesCopyInviteCode,
          size: AppActionSize.sm,
          variant: AppActionVariant.tertiary,
          expand: false,
          leading: Icon(AppIcons.content_copy),
          onPressed: onCopy,
        ),
      ],
    );
  }
}

Future<String?> _showRenameSpaceDialog(
  BuildContext context,
  String currentName,
) {
  return showDialog<String>(
    context: context,
    builder: (_) => _RenameSpaceDialog(currentName: currentName),
  );
}

class _RenameSpaceDialog extends StatefulWidget {
  const _RenameSpaceDialog({required this.currentName});

  final String currentName;

  @override
  State<_RenameSpaceDialog> createState() => _RenameSpaceDialogState();
}

class _RenameSpaceDialogState extends State<_RenameSpaceDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      shape: AppShapes.smoothRect(AppRadius.dialog),
      title: Text(l10n.spacesRename),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.spacesNameLabel),
      ),
      actions: [
        AppDialogActionRow(
          cancelLabel: l10n.commonCancel,
          confirmLabel: l10n.commonSave,
          onCancel: () => Navigator.of(context).pop(),
          onConfirm: () {
            final name = _controller.text.trim();
            if (name.isEmpty) return;
            Navigator.of(context).pop(name);
          },
        ),
      ],
    );
  }
}
