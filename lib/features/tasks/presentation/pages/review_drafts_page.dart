import 'package:allflow/shared/widgets/app_date_time_picker.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_task_edit_page.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/tasks/data/personal_category_rule_store.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/ai_raw_response_dialog.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_draft_card.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_actions.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_space_picker_sheet.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_category_picker_sheet.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_motion_scale_fade_out.dart';
import 'package:allflow/shared/widgets/app_source_text_dialog.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/app_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/auth/current_user.dart';

enum _ReviewDraftsMenuAction { source, aiResponse, addAllToTodo, postAll }

class ReviewDraftsPage extends ConsumerStatefulWidget {
  const ReviewDraftsPage({super.key, this.targetSpace});

  final Space? targetSpace;

  @override
  ConsumerState<ReviewDraftsPage> createState() => _ReviewDraftsPageState();
}

class _ReviewDraftsPageState extends ConsumerState<ReviewDraftsPage> {
  final Set<String> _exitingIds = {};

  void _closeAndReturn() {
    Navigator.of(context).maybePop();
  }

  void _startExit(String id) {
    if (_exitingIds.contains(id)) return;
    setState(() => _exitingIds.add(id));
  }

  int _activeDraftCountExcluding(String id) {
    return ref
        .read(captureDraftsProvider)
        .drafts
        .where((task) => task.id != id && !_exitingIds.contains(task.id))
        .length;
  }

  void _completeSavedDraft(String id, {bool closeRoute = false}) {
    if (closeRoute || _activeDraftCountExcluding(id) == 0) {
      ref.read(captureDraftsProvider.notifier).removeDraftById(id);
      Navigator.of(context).pop(true);
      return;
    }
    _startExit(id);
  }

  void _finalizeRemoval(String id) {
    if (!mounted) return;
    ref.read(captureDraftsProvider.notifier).removeDraftById(id);
    _exitingIds.remove(id);
  }

  Future<void> _confirmDeleteDraft(Task task) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: l10n.draftsDeleteTitle,
      message: l10n.draftsDeleteConfirm,
      destructive: true,
    );
    if (confirmed && mounted) _startExit(task.id);
  }

  String _resolveSourceText(String? sourceText, List<Task> drafts) {
    final l10n = context.l10n;
    return sourceText ??
        (drafts.isNotEmpty
            ? (drafts.first.sourceText ?? l10n.draftsNoSourceText)
            : l10n.draftsNoSourceText);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final draftsState = ref.watch(captureDraftsProvider);
    final drafts = draftsState.drafts;
    var activeDraftCount = 0;
    Task? firstActiveDraft;
    for (final task in drafts) {
      if (_exitingIds.contains(task.id)) continue;
      activeDraftCount += 1;
      firstActiveDraft ??= task;
    }
    final primaryDraft = firstActiveDraft;
    final now = DateTime.now();

    final showFallbackHint = draftsState.aiRawResponse == null ||
        draftsState.aiRawResponse!.trim().isEmpty;

    return AppLargeTitlePageScaffold(
      title: l10n.draftsTitle,
      subtitle:
          '${l10n.draftsDetectedPrefix} $activeDraftCount ${l10n.draftsDetectedSuffix}',
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: l10n.navBack,
        onPressed: _closeAndReturn,
      ),
      actions: [
        AppHeaderRoundMenuAction<_ReviewDraftsMenuAction>(
          icon: AppIcons.more,
          tooltip: '更多',
          items: [
            if (activeDraftCount > 1) ...[
              if (widget.targetSpace == null)
                AppHeaderRoundMenuActionItem(
                  value: _ReviewDraftsMenuAction.addAllToTodo,
                  label: '全部加入待办',
                  icon: AppIcons.check,
                ),
              AppHeaderRoundMenuActionItem(
                value: _ReviewDraftsMenuAction.postAll,
                label: widget.targetSpace == null
                    ? '全部发布到空间'
                    : '全部发布到${widget.targetSpace!.name}',
                icon: AppIcons.groups_outlined,
              ),
            ],
            AppHeaderRoundMenuActionItem(
              value: _ReviewDraftsMenuAction.source,
              label: l10n.draftsViewSource,
              icon: AppIcons.description_outlined,
            ),
            AppHeaderRoundMenuActionItem(
              value: _ReviewDraftsMenuAction.aiResponse,
              label: l10n.draftsViewAiResponse,
              icon: AppIcons.bug_report_outlined,
            ),
          ],
          onSelected: (value) {
            switch (value) {
              case _ReviewDraftsMenuAction.source:
                _showSourceDialog(
                  context,
                  _resolveSourceText(draftsState.sourceText, drafts),
                );
              case _ReviewDraftsMenuAction.aiResponse:
                showAiRawResponseDialog(context, draftsState.aiRawResponse);
              case _ReviewDraftsMenuAction.addAllToTodo:
                _addAllToTodo();
              case _ReviewDraftsMenuAction.postAll:
                _postAllToSpace();
            }
          },
        ),
      ],
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.sm,
            AppSpacing.pageHorizontal,
            AppPageLayoutTokens.bottomActionListInset(),
          ),
          sliver: SliverList.builder(
            itemCount: drafts.length + (showFallbackHint ? 1 : 0),
            itemBuilder: (context, listIndex) {
              if (showFallbackHint && listIndex == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.draftsLocalFallbackHint,
                      style: AppTypography.caption.copyWith(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.textTertiary,
                      ),
                    ),
                  ),
                );
              }
              final index = listIndex - (showFallbackHint ? 1 : 0);
              final task = drafts[index];
              return _buildDraftCard(
                context: context,
                draftsState: draftsState,
                task: task,
                index: index,
                isDark: isDark,
                now: now,
              );
            },
          ),
        ),
      ],
      overlays: [
        Positioned(
          left: AppSpacing.none,
          right: AppSpacing.none,
          bottom: AppSpacing.none,
          child: ReviewDraftsActions(
            isDark: isDark,
            draftCount: activeDraftCount,
            l10n: l10n,
            onAddToTodo: primaryDraft == null
                ? () {}
                : () async {
                    final task = primaryDraft;
                    final messenger = ScaffoldMessenger.of(context);
                    final reminderFailureMessage =
                        l10n.taskReminderSchedulingFailed;
                    await ref.read(taskActionsProvider.notifier).createTask(
                      task,
                      onReminderSchedulingFailed: () {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(reminderFailureMessage),
                          ),
                        );
                      },
                    );
                    if (mounted) _completeSavedDraft(task.id);
                  },
            onPostToSpace: primaryDraft == null
                ? () {}
                : () => _selectSpaceAndPost(primaryDraft),
            primaryLabel: widget.targetSpace == null
                ? null
                : context.l10n
                    .draftsPostToTargetSpace(widget.targetSpace!.name),
            showAddToTodo: widget.targetSpace == null,
          ),
        ),
      ],
    );
  }

  Widget _buildDraftCard({
    required BuildContext context,
    required CaptureDraftState draftsState,
    required Task task,
    required int index,
    required bool isDark,
    required DateTime now,
  }) {
    final l10n = context.l10n;
    final needsConfirm =
        task.title.trim().length < 2 || task.dueAt.isBefore(now);
    return AppMotionScaleFadeOut(
      key: ValueKey(task.id),
      visible: !_exitingIds.contains(task.id),
      onExited: () => _finalizeRemoval(task.id),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sectionGap),
        child: ReviewDraftCard(
          task: task,
          isDark: isDark,
          confidence: needsConfirm
              ? l10n.draftsNeedsConfirmation
              : l10n.draftsHighConfidence,
          confidenceColor: needsConfirm
              ? (isDark ? AppColors.darkError : AppColors.error)
              : AppColors.of(context).primary,
          onDelete: () => _confirmDeleteDraft(task),
          onToggleImportant: (value) {
            ref.read(captureDraftsProvider.notifier).updateDraft(
                  index,
                  task.copyWith(isImportant: value),
                );
          },
          onOpen: () async {
            final navigator = Navigator.of(context);
            final route = widget.targetSpace == null
                ? appSecondaryPageRoute(
                    builder: (_) => EditTaskPage(
                      task: task,
                      aiRawResponse: draftsState.aiRawResponse,
                    ),
                  )
                : appSecondaryPageRoute<bool>(
                    builder: (_) => SharedTaskEditPage(
                      space: widget.targetSpace!,
                      initialDraft: task,
                      aiRawResponse: draftsState.aiRawResponse,
                    ),
                  );
            final posted = await navigator.push(route);
            if (posted == true && mounted) {
              _completeSavedDraft(
                task.id,
                closeRoute: widget.targetSpace != null,
              );
            }
          },
          onPickDate: () => _pickDraftDate(index, task),
          onPickTime: () => _pickDraftTime(index, task),
          onPickCategory: () => _pickDraftCategory(index, task),
        ),
      ),
    );
  }

  Future<void> _showSourceDialog(BuildContext context, String text) async {
    await showAppSourceTextDialog(
      context,
      title: context.l10n.draftsSourceSummary,
      text: text,
    );
  }

  Future<Space?> _pickSpaceToPost() async {
    if (widget.targetSpace != null) return widget.targetSpace;
    final spaces = ref.read(spacesProvider).value ?? [];
    if (spaces.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.draftsJoinSpaceFirst)),
      );
      return null;
    }
    final userId = currentUserIdOrLocal();
    final sharedTaskRepo = ref.read(sharedTaskRepositoryProvider);
    final publishableSpaces = <Space>[];
    for (final space in spaces) {
      if (await sharedTaskRepo.canPublish(spaceId: space.id, userId: userId)) {
        publishableSpaces.add(space);
      }
    }
    if (!mounted) return null;
    if (publishableSpaces.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.draftsNoPublishPermission)),
      );
      return null;
    }
    return showAppBottomSheet<Space>(
      context: context,
      builder: (_) => AppBottomSheetScaffold(
        child: ReviewDraftsSpacePickerSheet(spaces: publishableSpaces),
      ),
    );
  }

  Future<void> _selectSpaceAndPost(Task draft) async {
    final selected = await _pickSpaceToPost();
    if (selected == null || !mounted) return;
    await _postDraftToSpace(draft, selected);
  }

  List<Task> _remainingDrafts() => ref
      .read(captureDraftsProvider)
      .drafts
      .where((task) => !_exitingIds.contains(task.id))
      .toList(growable: false);

  /// Saves every remaining draft in one go and closes the page.
  Future<void> _addAllToTodo() async {
    final drafts = _remainingDrafts();
    if (drafts.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    final reminderFailureMessage = context.l10n.taskReminderSchedulingFailed;
    final failureMessage = context.l10n.authUnknownError;
    try {
      for (final task in drafts) {
        await ref.read(taskActionsProvider.notifier).createTask(
          task,
          onReminderSchedulingFailed: () {
            messenger.showSnackBar(
              SnackBar(content: Text(reminderFailureMessage)),
            );
          },
        );
        ref.read(captureDraftsProvider.notifier).removeDraftById(task.id);
      }
    } catch (_) {
      // Saved drafts are already removed; the rest stay for another try.
      messenger.showSnackBar(
        SnackBar(content: Text(failureMessage)),
      );
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('已加入 ${drafts.length} 项待办')),
    );
    Navigator.of(context).pop(true);
  }

  Future<void> _postAllToSpace() async {
    final drafts = _remainingDrafts();
    if (drafts.isEmpty) return;
    final selected = await _pickSpaceToPost();
    if (selected == null || !mounted) return;
    final userId = currentUserIdOrLocal();
    final messenger = ScaffoldMessenger.of(context);
    final postedBy = publisherNameFrom(ref.read(settingsProvider).displayName);
    final failureMessage = context.l10n.sharedTaskSaveFailed;
    try {
      for (final task in drafts) {
        await ref.read(sharedTasksProvider.notifier).addSharedTask(
              SharedTask.fromTask(
                task,
                spaceId: selected.id,
                spaceName: selected.name,
                createdBy: userId,
                postedBy: postedBy,
              ),
            );
        ref.read(captureDraftsProvider.notifier).removeDraftById(task.id);
      }
    } catch (_) {
      // Posted drafts are already removed; the rest stay for another try.
      messenger.showSnackBar(
        SnackBar(content: Text(failureMessage)),
      );
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('已向${selected.name}发布 ${drafts.length} 项任务')),
    );
    Navigator.of(context).pop(true);
  }

  Future<void> _postDraftToSpace(Task draft, Space selected) async {
    final userId = currentUserIdOrLocal();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final sharedTask = SharedTask.fromTask(
      draft,
      spaceId: selected.id,
      spaceName: selected.name,
      createdBy: userId,
      postedBy: publisherNameFrom(ref.read(settingsProvider).displayName),
    );
    await ref.read(sharedTasksProvider.notifier).addSharedTask(sharedTask);
    if (mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.draftsPostedTo(selected.name))),
      );
      _completeSavedDraft(draft.id, closeRoute: widget.targetSpace != null);
    }
  }

  Future<void> _pickDraftDate(int index, Task task) async {
    final pickedDate = await showAppDateTimePicker(
      context: context,
      mode: AppDateTimePickerMode.date,
      initial: task.dueAt,
      minimum: DateTime.now().subtract(const Duration(days: 365)),
      maximum: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (pickedDate == null || !mounted) return;

    final updated = task.copyWith(
      dueAt: DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        task.dueAt.hour,
        task.dueAt.minute,
      ),
    );
    ref.read(captureDraftsProvider.notifier).updateDraft(index, updated);
  }

  Future<void> _pickDraftTime(int index, Task task) async {
    final pickedTime = await showAppTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(task.dueAt),
    );
    if (pickedTime == null || !mounted) return;

    final updated = task.copyWith(
      dueAt: DateTime(
        task.dueAt.year,
        task.dueAt.month,
        task.dueAt.day,
        pickedTime.hour,
        pickedTime.minute,
      ),
    );
    ref.read(captureDraftsProvider.notifier).updateDraft(index, updated);
  }

  Future<void> _pickDraftCategory(int index, Task task) async {
    final selected = await showTaskCategoryPickerSheet(
      context: context,
      selected: TaskCategoryPresets.categoryForTask(task),
    );
    if (selected == null || !mounted) return;
    ref.read(captureDraftsProvider.notifier).updateDraft(
          index,
          task.copyWith(courseName: selected.name),
        );
    if (selected.name != task.courseName.trim()) {
      AppLog.fireAndReport(
        ref
            .read(personalCategoryRuleStoreProvider)
            .record(task.title, selected.key),
        module: 'tasks',
        operation: 'record personal category rule',
      );
    }
  }
}
