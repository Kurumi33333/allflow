import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/capture/presentation/services/capture_draft_builder.dart';
import 'package:allflow/features/capture/presentation/services/capture_due_at_picker.dart';
import 'package:allflow/features/capture/presentation/services/capture_input_sanitizer.dart';
import 'package:allflow/features/capture/presentation/services/capture_speech_controller.dart';
import 'package:allflow/features/capture/presentation/services/capture_submission_service.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel_action.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_quick_add_section.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_tokens.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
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
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/shared/widgets/shared_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/notifications/notification_scheduler.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_skeleton.dart';
import 'package:allflow/shared/widgets/app_stat_tile.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/features/spaces/presentation/widgets/space_group_card.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:uuid/uuid.dart';

enum _SpaceDetailMenuAction { members, rename, delete }

class SpaceDetailPage extends ConsumerStatefulWidget {
  const SpaceDetailPage({super.key, required this.space});

  final Space space;

  @override
  ConsumerState<SpaceDetailPage> createState() => _SpaceDetailPageState();
}

class _SpaceDetailPageState extends ConsumerState<SpaceDetailPage>
    with WidgetsBindingObserver {
  bool _showIgnoredTasks = false;
  bool _isDisposing = false;
  bool _isCreatingSharedTask = false;
  bool _captureFabExpanded = false;
  int _captureExpandRequest = 0;
  CaptureVoiceState _captureVoiceState = CaptureVoiceState.idle;
  final _quickCaptureController = TextEditingController();
  final _captureSubmission = const CaptureSubmissionService();
  late CaptureSubmissionDecision _captureDecision;
  late final CaptureSpeechController _captureSpeechController;
  DateTime? _quickCaptureDueAtOverride;
  String? _quickCaptureDueAtSourceText;
  late Space _space;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _space = widget.space;
    _captureDecision = _captureSubmission.evaluate('');
    _captureSpeechController = CaptureSpeechController(
      isActive: () => mounted,
      isDisposing: () => _isDisposing,
      isProcessing: () => _isCreatingSharedTask,
      onStateChanged: (state) {
        if (mounted && !_isDisposing) {
          setState(() => _captureVoiceState = state);
        }
      },
      onText: _applyQuickCaptureSpeechText,
      onError: _showQuickCaptureSpeechError,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _captureSpeechController.handleAppLifecycleState(state);
  }

  @override
  void dispose() {
    _isDisposing = true;
    WidgetsBinding.instance.removeObserver(this);
    _captureSpeechController.dispose();
    _quickCaptureController.dispose();
    super.dispose();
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

  void _requestCreateTask() {
    setState(() => _captureExpandRequest++);
  }

  void _refreshQuickCaptureDecision(String text) {
    final normalizedText = text.trim();
    if (_quickCaptureDueAtSourceText != null &&
        _quickCaptureDueAtSourceText != normalizedText) {
      _quickCaptureDueAtOverride = null;
      _quickCaptureDueAtSourceText = null;
    }
    _captureDecision = _captureSubmission.evaluate(normalizedText);
    if (mounted) setState(() {});
  }

  DateTime? get _quickCaptureDueAt {
    final text = _quickCaptureController.text.trim();
    if (_quickCaptureDueAtSourceText == text) {
      return _quickCaptureDueAtOverride;
    }
    return _captureDecision.parseResult.dueAt;
  }

  Widget? _buildQuickCaptureFooter() {
    final dueAt = _quickCaptureDueAt;
    if (dueAt == null) return null;
    return Align(
      alignment: Alignment.centerLeft,
      child: CaptureRecognizedDueAtChip(
        label: formatCaptureDueAtHint(dueAt),
        onPressed: _pickQuickCaptureDueAt,
      ),
    );
  }

  Future<void> _pickQuickCaptureDueAt() async {
    final sourceText = _quickCaptureController.text.trim();
    final currentDueAt = _quickCaptureDueAt;
    if (sourceText.isEmpty || currentDueAt == null) return;
    FocusScope.of(context).unfocus();
    final dueAt = await pickCaptureDueAt(
      context: context,
      currentDueAt: currentDueAt,
    );
    if (dueAt == null || !mounted) return;
    setState(() {
      _quickCaptureDueAtOverride = dueAt;
      _quickCaptureDueAtSourceText = sourceText;
    });
  }

  bool _applyQuickCaptureSpeechText(
    String text, {
    required bool finalResult,
  }) {
    if (!mounted || _isDisposing) return false;
    final boundedText = boundCaptureInput(
      text,
      maxLength: CaptureTokens.quickAddMaxInputLength,
      onTooLong: finalResult
          ? () => showAppFeedbackSnackBar(
                context,
                context.l10n.captureInputTooLong(
                  CaptureTokens.quickAddMaxInputLength,
                ),
              )
          : null,
    );
    if (boundedText.isEmpty) return false;
    _quickCaptureController.text = boundedText;
    _quickCaptureController.selection =
        TextSelection.collapsed(offset: boundedText.length);
    _refreshQuickCaptureDecision(boundedText);
    return true;
  }

  void _showQuickCaptureSpeechError(String errorMessage) {
    if (!mounted || _isDisposing) return;
    final noSpeechError = errorMessage == 'error_speech_timeout' ||
        errorMessage == 'error_no_match';
    showAppFeedbackSnackBar(
      context,
      noSpeechError
          ? context.l10n.captureVoiceNoSpeech
          : errorMessage == 'initialization_failed'
              ? context.l10n.captureVoiceInitFailed
              : context.l10n.captureVoiceRecognitionFailed,
    );
  }

  void _toggleQuickCaptureVoice() {
    AppLog.fireAndReport(
      _captureSpeechController.toggle(),
      module: 'capture',
      operation: 'toggle space task voice capture failed',
    );
  }

  void _openCaptureWithAction(String text, CapturePanelAction action) {
    if (_captureSpeechController.isActive) {
      _captureSpeechController.requestStop(
        'stop space task voice capture before opening capture page',
      );
    }
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => CapturePage(
          targetSpace: _space,
          initialText: text.isEmpty ? null : text,
          initialAction: action,
        ),
      ),
    );
  }

  Future<bool> _createSharedTasksFromQuickCapture(String rawText) async {
    final text = boundCaptureInput(
      rawText,
      maxLength: CaptureTokens.quickAddMaxInputLength,
      onTooLong: () => showAppFeedbackSnackBar(
        context,
        context.l10n.captureInputTooLong(CaptureTokens.quickAddMaxInputLength),
      ),
    );
    if (text.isEmpty || _isCreatingSharedTask) return false;
    if (_captureSubmission.prefersAiReview(text)) {
      _openCaptureWithAction(text, CapturePanelAction.submitText);
      return true;
    }

    setState(() => _isCreatingSharedTask = true);
    try {
      final userId = currentUserIdOrLocal();
      final settings = ref.read(settingsProvider);
      final decision = _captureSubmission.evaluate(text);
      final dueAt = _quickCaptureDueAtSourceText == text
          ? _quickCaptureDueAtOverride
          : decision.parseResult.dueAt;
      final tasks =
          dueAt != null && decision.parseResult.cleanedText.trim().isNotEmpty
              ? [
                  Task(
                    id: const Uuid().v4(),
                    userId: userId,
                    title: decision.resolvedTitle,
                    dueAt: dueAt,
                    status: TaskStatus.pending,
                    sourceText: settings.saveSourceText ? text : null,
                  ),
                ]
              : const CaptureDraftBuilder().buildFromText(
                  text: text,
                  userId: userId,
                  saveSourceText: settings.saveSourceText,
                  dueAtOverride: dueAt,
                );

      for (final task in tasks) {
        final created =
            await ref.read(sharedTasksProvider.notifier).addSharedTask(
                  SharedTask.fromTask(
                    task,
                    spaceId: _space.id,
                    spaceName: _space.name,
                    createdBy: userId,
                    postedBy: publisherNameFrom(settings.displayName),
                  ),
                );
        final reminderTask = Task(
          id: created.id,
          userId: userId,
          title: created.title,
          dueAt: created.dueAt,
        );
        final reminderLeadMinutes = schedulableTaskReminderLeadMinutes(
          dueAt: created.dueAt,
          now: DateTime.now(),
          leadMinutes: fallbackReminderLeadMinutes,
        );
        AppLog.fireAndReport(
          _syncRemindersForSavedTask(reminderTask, reminderLeadMinutes),
          module: 'shared-task',
          operation: 'sync quick-created shared task reminders failed',
        );
      }
      return tasks.isNotEmpty;
    } catch (error, stackTrace) {
      AppLog.error(
        'shared-task',
        'quick capture create failed',
        error,
        stackTrace,
      );
      if (mounted) {
        showAppFeedbackSnackBar(context, context.l10n.sharedTaskSaveFailed);
      }
      return false;
    } finally {
      if (mounted) setState(() => _isCreatingSharedTask = false);
    }
  }

  Future<void> _syncRemindersForSavedTask(
    Task task,
    Iterable<int> leadMinutes,
  ) async {
    try {
      await ref.read(reminderRepositoryProvider).replaceForTask(
            task: task,
            leadMinutes: leadMinutes,
          );
      await NotificationScheduler.instance.rebuildForTask(
        task,
        leadMinutes: leadMinutes,
      );
    } catch (_) {
      // Shared task creation already succeeded; notification setup is best effort.
    }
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
    final showCreateFab = canPublish;
    final currentUserId = currentUserIdOrLocal();
    final canManageSpaceTasks = permission?.canManageMembers == true;
    // 只有群主能删除空间（服务端 spaces 表的更新策略仅允许 owner）。
    final canDeleteSpace = permission?.role == SpaceMemberRole.owner;
    final isActiveMember = permission?.status?.name == 'active';
    final inviteCode = _space.resolvedInviteCode;
    final hasInviteCode = inviteCode.isNotEmpty;
    final bottomInset = AppPageLayoutTokens.bottomInset(context);
    final viewPaddingBottom = MediaQuery.viewPaddingOf(context).bottom;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final keyboardOverlap = (keyboardInset - viewPaddingBottom)
        .clamp(0.0, double.infinity)
        .toDouble();

    return AppLargeTitlePageScaffold(
      backgroundColor: InboxPageTokens.canvas(context),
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
              _SpaceDetailStatTiles(
                tasks: tasks,
                tileColor: InboxPageTokens.secondaryFill(context),
              ),
              if (hasInviteCode) ...[
                const SizedBox(height: AppSpacing.md),
                SpaceGroupCard(
                  color: InboxPageTokens.secondaryFill(context),
                  children: [
                    _SpaceInviteCodeRow(
                      inviteCode: inviteCode,
                      onCopy: _copyInviteCode,
                      onShare: () => shareSpaceInvite(
                        context: context,
                        space: _space,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.blockGap),
              SpaceSectionHeader(
                label: l10n.spacesDetailSharedTasks,
                count: activeTasks.isEmpty ? null : activeTasks.length,
                trailing: ignoredTasks.isNotEmpty
                    ? AppButton(
                        label: _showIgnoredTasks
                            ? l10n.spacesDetailSharedTasks
                            : l10n.spacesIgnoredTasks,
                        size: AppActionSize.sm,
                        variant: AppActionVariant.tertiary,
                        expand: false,
                        onPressed: () => setState(
                          () => _showIgnoredTasks = !_showIgnoredTasks,
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (activeTasks.isEmpty && !activeTasksLoading)
                AppEmptyState(
                  icon: AppIcons.inbox_outlined,
                  message: _showIgnoredTasks
                      ? l10n.spacesNoIgnoredTasks
                      : l10n.spacesSharedPoolEmpty,
                  variant: AppEmptyStateVariant.quiet,
                  actionLabel:
                      !_showIgnoredTasks && canPublish && !_captureFabExpanded
                          ? l10n.sharedTaskCreateTitle
                          : null,
                  onAction:
                      !_showIgnoredTasks && canPublish && !_captureFabExpanded
                          ? _requestCreateTask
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
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageHorizontal,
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
                showDivider: index != activeTasks.length - 1,
              );
            },
          ),
        ),
        if (activityEvents.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.sm,
              AppSpacing.pageHorizontal,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: SpaceActivityFeed(
                events: activityEvents,
                members: members,
                cardColor: InboxPageTokens.secondaryFill(context),
              ),
            ),
          ),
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
            child: canDeleteSpace
                ? SpaceGroupCard(
                    color: InboxPageTokens.secondaryFill(context),
                    padding: EdgeInsets.zero,
                    children: [
                      AppActionRow(
                        key: const Key('space-detail-delete-row'),
                        leading: SettingsIconBadge(
                          icon: AppIcons.delete_outline,
                          color: AppColors.of(context).error,
                        ),
                        title: l10n.spacesDeleteTitle,
                        danger: true,
                        trailing: const SizedBox.shrink(),
                        onTap: _deleteSpace,
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ),
      ],
      overlays: [
        if (showCreateFab)
          Positioned(
            right: AppSpacing.pageHorizontal,
            bottom: viewPaddingBottom +
                keyboardOverlap +
                (keyboardOverlap > 0
                    ? AppSpacing.sm
                    : AppSpacing.pageHorizontal),
            child: AppCaptureFab(
              key: const Key('space-detail-capture-fab'),
              onPressed: _requestCreateTask,
              tooltip: l10n.sharedTaskCreateTitle,
              semanticLabel: l10n.sharedTaskCreateTitle,
              onQuickCapture: _createSharedTasksFromQuickCapture,
              onExpandedChanged: (expanded) {
                if (_captureFabExpanded == expanded) return;
                setState(() => _captureFabExpanded = expanded);
              },
              onVoiceTap: _toggleQuickCaptureVoice,
              voiceIsStarting: _captureVoiceState == CaptureVoiceState.starting,
              voiceIsListening:
                  _captureVoiceState == CaptureVoiceState.listening,
              onPhotoCapture: (text) => _openCaptureWithAction(
                text,
                CapturePanelAction.camera,
              ),
              onGalleryCapture: (text) => _openCaptureWithAction(
                text,
                CapturePanelAction.gallery,
              ),
              quickCaptureController: _quickCaptureController,
              onQuickCaptureInputChanged: _refreshQuickCaptureDecision,
              expandRequest: _captureExpandRequest,
              quickCaptureFooter: _buildQuickCaptureFooter(),
              quickCaptureHint: l10n.captureQuickAddHint,
              quickCaptureSubmitTooltip: l10n.sharedTaskCreateTitle,
              attachmentTooltip: '添加附件',
              voiceCaptureTooltip: l10n.captureVoiceStartTooltip,
              voiceCaptureCancelTooltip: l10n.captureVoiceCancelTooltip,
              voiceCaptureStopTooltip: l10n.captureVoiceStopTooltip,
              photoCaptureLabel: l10n.capturePhoto,
              galleryCaptureLabel: l10n.captureGallery,
            ),
          ),
      ],
    );
  }
}

class _SpaceDetailStatTiles extends StatelessWidget {
  const _SpaceDetailStatTiles({required this.tasks, required this.tileColor});

  final List<SharedTask> tasks;
  final Color tileColor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    int countOf(SharedTaskStatus status) =>
        tasks.where((task) => task.status == status).length;
    final open = countOf(SharedTaskStatus.open);
    final inProgress = countOf(SharedTaskStatus.inProgress);
    final completed = countOf(SharedTaskStatus.completed);
    Widget tile({
      required IconData icon,
      required Color tint,
      required int count,
      required String label,
    }) {
      return Expanded(
        child: AppStatTile(
          icon: icon,
          tint: count > 0 ? tint : colors.textTertiary,
          backgroundColor: tileColor,
          value: '$count',
          label: label,
          semanticLabel: '$label，$count 项共享任务',
        ),
      );
    }

    return Row(
      children: [
        tile(
          icon: AppIcons.groups_outlined,
          tint: AppColors.warning,
          count: open,
          label: '待认领',
        ),
        const SizedBox(width: AppSpacing.sm2),
        tile(
          icon: AppIcons.bolt_outlined,
          tint: colors.primary,
          count: inProgress,
          label: '进行中',
        ),
        const SizedBox(width: AppSpacing.sm2),
        tile(
          icon: AppIcons.check_circle_outline,
          tint: colors.success,
          count: completed,
          label: '已完成',
        ),
      ],
    );
  }
}

class _SpaceInviteCodeRow extends StatelessWidget {
  const _SpaceInviteCodeRow({
    required this.inviteCode,
    required this.onCopy,
    required this.onShare,
  });

  final String inviteCode;
  final VoidCallback onCopy;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    return Row(
      children: [
        Expanded(
          child: AppPressableSurface(
            onPressed: onCopy,
            tooltip: l10n.spacesCopyInviteCode,
            semanticLabel: l10n.spacesCopyInviteCode,
            customBorder: AppShapes.smoothRect(AppSpacing.sm),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md3),
            child: Row(
              children: [
                SettingsIconBadge(
                  icon: AppIcons.vpn_key_outlined,
                  color: SettingsIconBadge.indigo,
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  l10n.spacesJoinCode,
                  style: AppTypography.bodyMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const Spacer(),
                Text(
                  inviteCode,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  AppIcons.content_copy,
                  size: AppSpacing.md2,
                  color: colors.textTertiary,
                ),
              ],
            ),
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
          onPressed: onShare,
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
    required this.showDivider,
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
  final bool showDivider;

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
      showDivider: showDivider,
    );
  }
}
