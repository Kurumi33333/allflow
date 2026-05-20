import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_draft_card.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_actions.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_source_summary.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_space_picker_sheet.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewDraftsPage extends ConsumerStatefulWidget {
  const ReviewDraftsPage({super.key});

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

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(isDark, l10n),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
              child: Text(
                l10n.draftsDetectedCount(_drafts.length),
                style: AppTypography.meta.copyWith(
                  color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                children: [
                  _buildSourceSummary(isDark, l10n, draftsState.sourceText),
                  const SizedBox(height: AppSpacing.sectionGap),
                  ..._drafts.asMap().entries.map((entry) {
                    final index = entry.key;
                    final task = entry.value;
                    final needsConfirm = index == 1;
                    return Padding(
                      key: ValueKey(task.id),
                      padding: const EdgeInsets.only(bottom: AppSpacing.sectionGap),
                      child: ReviewDraftCard(
                        task: task,
                        isDark: isDark,
                        confidence: needsConfirm
                            ? l10n.draftsNeedsConfirmation
                            : l10n.draftsHighConfidence,
                        confidenceColor: needsConfirm
                            ? (isDark ? AppColors.darkError : AppColors.error)
                            : (isDark ? AppColors.darkPrimary : AppColors.primary),
                        borderColor: needsConfirm
                            ? (isDark ? AppColors.darkError : AppColors.error)
                                .withValues(alpha: 0.3)
                            : null,
                        onDelete: () {
                          ref.read(captureDraftsProvider.notifier).removeDraft(index);
                        },
                        onToggleImportant: (value) {
                          task.isImportant = value;
                          ref.read(captureDraftsProvider.notifier).updateDraft(index, task);
                        },
                        onOpen: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => EditTaskPage(task: task)),
                          );
                        },
                      ),
                    );
                  }),
                  const SizedBox(height: 80),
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
                      await ref.read(taskActionsProvider.notifier).createTask(task);
                      ref.read(captureDraftsProvider.notifier).removeDraft(0);
                    },
              onPostToSpace: _drafts.isEmpty ? () {} : () => _selectSpaceAndPost(_drafts.first),
              onConfirmAll: _drafts.isEmpty
                  ? () {}
                  : () async {
                      final navigator = Navigator.of(context);
                      for (final draft in _drafts) {
                        await ref.read(taskActionsProvider.notifier).createTask(draft);
                      }
                      ref.read(captureDraftsProvider.notifier).clearDrafts();
                      if (!mounted) return;
                      navigator.maybePop();
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDark, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
      child: Row(
        children: [
          const SizedBox(width: 48),
          const Spacer(),
          Text(
            l10n.draftsTitle,
            style: AppTypography.navTitle.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: Icon(
              Icons.close,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
            onPressed: _closeAndReturn,
          ),
        ],
      ),
    );
  }

  Widget _buildSourceSummary(bool isDark, AppLocalizations l10n, String? sourceText) {
    return ReviewDraftsSourceSummary(
      isDark: isDark,
      title: l10n.draftsSourceSummary,
      sourceText: sourceText ?? (_drafts.isNotEmpty ? (_drafts.first.sourceText ?? l10n.draftsNoSourceText) : l10n.draftsNoSourceText),
    );
  }

  Future<void> _selectSpaceAndPost(Task draft) async {
    final spaces = ref.read(spacesProvider).value ?? [];
    if (spaces.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先创建或加入一个空间')),
      );
      return;
    }
    final selected = await showModalBottomSheet<Space>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (_) => ReviewDraftsSpacePickerSheet(spaces: spaces),
    );
    if (selected == null) return;
    final userId = Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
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
      postedBy: userId,
    );
    await ref.read(sharedTasksProvider.notifier).addSharedTask(sharedTask);
    if (mounted) {
      ref.read(captureDraftsProvider.notifier).removeDraft(0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已发布到 ${selected.name}')),
      );
    }
  }
}
