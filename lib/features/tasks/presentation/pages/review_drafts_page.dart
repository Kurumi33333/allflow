import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_task_edit_page.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/ai_raw_response_dialog.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_draft_card.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_actions.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_space_picker_sheet.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/shared/widgets/app_motion_scale_fade_out.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewDraftsPage extends ConsumerStatefulWidget {
  const ReviewDraftsPage({super.key, this.targetSpace});

  final Space? targetSpace;

  @override
  ConsumerState<ReviewDraftsPage> createState() => _ReviewDraftsPageState();
}

class _ReviewDraftsPageState extends ConsumerState<ReviewDraftsPage> {
  final Set<String> _exitingIds = {};

  List<Task> get _drafts => ref.watch(captureDraftsProvider).drafts;

  int get _activeDraftCount =>
      _drafts.where((task) => !_exitingIds.contains(task.id)).length;

  Task? get _firstActiveDraft {
    for (final task in _drafts) {
      if (!_exitingIds.contains(task.id)) return task;
    }
    return null;
  }

  void _closeAndReturn() {
    Navigator.of(context).maybePop();
  }

  void _startExit(String id) {
    if (_exitingIds.contains(id)) return;
    setState(() => _exitingIds.add(id));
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

  String _resolveSourceText(String? sourceText) {
    final l10n = context.l10n;
    return sourceText ??
        (_drafts.isNotEmpty
            ? (_drafts.first.sourceText ?? l10n.draftsNoSourceText)
            : l10n.draftsNoSourceText);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final draftsState = ref.watch(captureDraftsProvider);

    return AppPageScaffold(
      title: l10n.draftsTitle,
      safeArea: false,
      leading: _buildDetectedCount(isDark, l10n, _activeDraftCount),
      actions: [
        AppButton(
          onPressed: () => _showSourceDialog(
              context, _resolveSourceText(draftsState.sourceText)),
          leading: Icon(AppIcons.description_outlined, size: 16),
          label: l10n.draftsViewSource,
          variant: AppActionVariant.tertiary,
          size: AppActionSize.sm,
          expand: false,
        ),
        AppButton(
          onPressed: () =>
              showAiRawResponseDialog(context, draftsState.aiRawResponse),
          leading: Icon(AppIcons.bug_report_outlined, size: 16),
          label: l10n.draftsViewAiResponse,
          variant: AppActionVariant.tertiary,
          size: AppActionSize.sm,
          expand: false,
        ),
        AppHeaderRoundIconAction(
          icon: AppIcons.close,
          tooltip: '关闭',
          onPressed: _closeAndReturn,
        ),
      ],
      body: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppPageLayoutTokens.appBarBodyHeaderActionContentInset(),
                AppSpacing.pageHorizontal,
                AppPageLayoutTokens.bottomActionListInset(),
              ),
              children: [
                if (draftsState.aiRawResponse == null ||
                    draftsState.aiRawResponse!.trim().isEmpty)
                  Padding(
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
                  ),
                ..._drafts.asMap().entries.map((entry) {
                  final index = entry.key;
                  final task = entry.value;
                  final needsConfirm = task.title.trim().length < 2 ||
                      task.dueAt.isBefore(DateTime.now());
                  return AppMotionScaleFadeOut(
                    key: ValueKey(task.id),
                    visible: !_exitingIds.contains(task.id),
                    onExited: () => _finalizeRemoval(task.id),
                    child: Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppSpacing.sectionGap),
                      child: ReviewDraftCard(
                        task: task,
                        isDark: isDark,
                        confidence: needsConfirm
                            ? l10n.draftsNeedsConfirmation
                            : l10n.draftsHighConfidence,
                        confidenceColor: needsConfirm
                            ? (isDark ? AppColors.darkError : AppColors.error)
                            : (isDark
                                ? AppColors.darkPrimary
                                : AppColors.primary),
                        borderColor: needsConfirm
                            ? (isDark ? AppColors.darkError : AppColors.error)
                                .withValues(alpha: 0.3)
                            : null,
                        onDelete: () => _confirmDeleteDraft(task),
                        onToggleImportant: (value) {
                          ref.read(captureDraftsProvider.notifier).updateDraft(
                              index, task.copyWith(isImportant: value));
                        },
                        onOpen: () {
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
                          navigator.push(route).then((posted) {
                            if (posted == true && mounted) {
                              _startExit(task.id);
                              if (widget.targetSpace != null) {
                                navigator.maybePop(true);
                              }
                            }
                          });
                        },
                        onPickDate: () => _pickDraftDate(index, task),
                        onPickTime: () => _pickDraftTime(index, task),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          Positioned(
            left: AppSpacing.none,
            right: AppSpacing.none,
            top: AppSpacing.none,
            height: AppPageLayoutTokens.topActionFadeHeight(),
            child: IgnorePointer(
              child: Container(
                key: const ValueKey('review-drafts-top-fade'),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      (isDark ? AppColors.darkSurface : AppColors.background)
                          .withValues(
                        alpha: AppPageLayoutTokens.topActionFadeTopOpacity,
                      ),
                      (isDark ? AppColors.darkSurface : AppColors.background)
                          .withValues(
                        alpha: AppPageLayoutTokens.topActionFadeMiddleOpacity,
                      ),
                      (isDark ? AppColors.darkSurface : AppColors.background)
                          .withValues(
                        alpha: AppPageLayoutTokens.topActionFadeBottomOpacity,
                      ),
                    ],
                    stops: AppPageLayoutTokens.topActionFadeStops,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: AppSpacing.none,
            right: AppSpacing.none,
            bottom: AppSpacing.none,
            child: ReviewDraftsActions(
              isDark: isDark,
              draftCount: _activeDraftCount,
              l10n: l10n,
              onAddToTodo: _firstActiveDraft == null
                  ? () {}
                  : () async {
                      final task = _firstActiveDraft!;
                      await ref
                          .read(taskActionsProvider.notifier)
                          .createTask(task);
                      if (mounted) _startExit(task.id);
                    },
              onPostToSpace: _firstActiveDraft == null
                  ? () {}
                  : () => _selectSpaceAndPost(_firstActiveDraft!),
              primaryLabel: widget.targetSpace == null
                  ? null
                  : context.l10n
                      .draftsPostToTargetSpace(widget.targetSpace!.name),
              showAddToTodo: widget.targetSpace == null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetectedCount(bool isDark, AppLocalizations l10n, int count) {
    final tertiary =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;
    final accent = isDark ? AppColors.darkPrimary : AppColors.primary;
    return Text.rich(
      TextSpan(
        style: AppTypography.meta.copyWith(color: tertiary),
        children: [
          TextSpan(text: '${l10n.draftsDetectedPrefix} '),
          TextSpan(
            text: '$count',
            style: AppTypography.titleMedium.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: ' ${l10n.draftsDetectedSuffix}'),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Future<void> _showSourceDialog(BuildContext context, String text) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor:
            isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
        title: Text(context.l10n.draftsSourceSummary),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: SelectableText(
              text,
              style: AppTypography.bodyMedium.copyWith(
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(ctx).pop(),
            label: context.l10n.commonClose,
            variant: AppActionVariant.tertiary,
            size: AppActionSize.sm,
            expand: false,
          ),
        ],
      ),
    );
  }

  Future<void> _selectSpaceAndPost(Task draft) async {
    if (widget.targetSpace != null) {
      await _postDraftToSpace(draft, widget.targetSpace!);
      return;
    }
    final spaces = ref.read(spacesProvider).value ?? [];
    if (spaces.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.draftsJoinSpaceFirst)),
      );
      return;
    }
    final userId = _currentUserId();
    final sharedTaskRepo = ref.read(sharedTaskRepositoryProvider);
    final publishableSpaces = <Space>[];
    for (final space in spaces) {
      if (await sharedTaskRepo.canPublish(spaceId: space.id, userId: userId)) {
        publishableSpaces.add(space);
      }
    }
    if (!mounted) return;
    if (publishableSpaces.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.draftsNoPublishPermission)),
      );
      return;
    }
    final selected = await showModalBottomSheet<Space>(
      context: context,
      shape: AppShapes.smoothRectOnly(
        topLeft: AppRadius.sheet,
        topRight: AppRadius.sheet,
      ),
      builder: (_) => ReviewDraftsSpacePickerSheet(spaces: publishableSpaces),
    );
    if (selected == null) return;
    await _postDraftToSpace(draft, selected);
  }

  Future<void> _postDraftToSpace(Task draft, Space selected) async {
    final userId = _currentUserId();
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final sharedTask = SharedTask(
      id: '',
      title: draft.title,
      spaceId: selected.id,
      spaceName: selected.name,
      dueAt: draft.dueAt,
      isImportant: draft.isImportant,
      note: draft.note,
      sourceText: draft.sourceText,
      createdBy: userId,
      postedBy: _publisherName(),
    );
    await ref.read(sharedTasksProvider.notifier).addSharedTask(sharedTask);
    if (mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.draftsPostedTo(selected.name))),
      );
      if (widget.targetSpace != null) {
        navigator.maybePop(true);
      } else {
        _startExit(draft.id);
      }
    }
  }

  String _currentUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    } catch (_) {
      return 'local_user';
    }
  }

  String _publisherName() {
    final name = ref.read(settingsProvider).displayName.trim();
    return name.isEmpty ? _currentUserId() : name;
  }

  Future<void> _pickDraftDate(int index, Task task) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: task.dueAt,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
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
    final pickedTime = await showTimePicker(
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
}
