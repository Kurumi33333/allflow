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
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_source_summary.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_space_picker_sheet.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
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
  List<Task> get _drafts => ref.watch(captureDraftsProvider).drafts;

  void _closeAndReturn() {
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    final draftsState = ref.watch(captureDraftsProvider);

    return AppPageScaffold(
      title: l10n.draftsTitle,
      safeArea: false,
      actions: [
        AppHeaderRoundIconAction(
          icon: AppIcons.close,
          tooltip: '关闭',
          onPressed: _closeAndReturn,
        ),
      ],
      body: Column(
        children: [
          SizedBox(
            height: AppPageLayoutTokens.appBarBodyHeaderActionContentInset(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pageHorizontal),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.draftsDetectedCount(_drafts.length),
                    style: AppTypography.meta.copyWith(
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                    ),
                  ),
                ),
                AppButton(
                  onPressed: () => showAiRawResponseDialog(
                      context, draftsState.aiRawResponse),
                  leading: Icon(AppIcons.bug_report_outlined, size: 16),
                  label: l10n.draftsViewAiResponse,
                  variant: AppActionVariant.tertiary,
                  size: AppActionSize.sm,
                  expand: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (draftsState.aiRawResponse == null ||
              draftsState.aiRawResponse!.trim().isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageHorizontal),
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
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageHorizontal),
              children: [
                _buildSourceSummary(isDark, l10n, draftsState.sourceText),
                const SizedBox(height: AppSpacing.sectionGap),
                ..._drafts.asMap().entries.map((entry) {
                  final index = entry.key;
                  final task = entry.value;
                  final needsConfirm = task.title.trim().length < 2 ||
                      task.dueAt.isBefore(DateTime.now());
                  return Padding(
                    key: ValueKey(task.id),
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
                      onDelete: () {
                        ref
                            .read(captureDraftsProvider.notifier)
                            .removeDraft(index);
                      },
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
                            ref
                                .read(captureDraftsProvider.notifier)
                                .removeDraft(index);
                            if (widget.targetSpace != null) {
                              navigator.maybePop(true);
                            }
                          }
                        });
                      },
                      onPickDate: () => _pickDraftDate(index, task),
                      onPickTime: () => _pickDraftTime(index, task),
                    ),
                  );
                }),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
          ReviewDraftsActions(
            isDark: isDark,
            draftCount: _drafts.length,
            l10n: l10n,
            onAddToTodo: _drafts.isEmpty
                ? () {}
                : () async {
                    final task = _drafts.first;
                    await ref
                        .read(taskActionsProvider.notifier)
                        .createTask(task);
                    ref.read(captureDraftsProvider.notifier).removeDraft(0);
                  },
            onPostToSpace: _drafts.isEmpty
                ? () {}
                : () => _selectSpaceAndPost(_drafts.first),
            primaryLabel: widget.targetSpace == null
                ? null
                : context.l10n
                    .draftsPostToTargetSpace(widget.targetSpace!.name),
            showAddToTodo: widget.targetSpace == null,
          ),
        ],
      ),
    );
  }

  Widget _buildSourceSummary(
      bool isDark, AppLocalizations l10n, String? sourceText) {
    return ReviewDraftsSourceSummary(
      isDark: isDark,
      title: l10n.draftsSourceSummary,
      sourceText: sourceText ??
          (_drafts.isNotEmpty
              ? (_drafts.first.sourceText ?? l10n.draftsNoSourceText)
              : l10n.draftsNoSourceText),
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
      ref.read(captureDraftsProvider.notifier).removeDraft(0);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.draftsPostedTo(selected.name))),
      );
      if (widget.targetSpace != null) {
        navigator.maybePop(true);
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
