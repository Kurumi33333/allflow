import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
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
    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(isDark, l10n),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.pageHorizontal),
              child: Text(
                l10n.draftsDetectedCount(_drafts.length),
                style: AppTypography.meta.copyWith(
                  color: isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.textTertiary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                children: [
                  _buildSourceSummary(isDark, l10n),
                  const SizedBox(height: AppSpacing.sectionGap),
                  ..._drafts.asMap().entries.map((entry) {
                    final index = entry.key;
                    final task = entry.value;
                    final needsConfirm = index == 1;
                    return Padding(
                      key: ValueKey(task.id),
                      padding:
                          const EdgeInsets.only(bottom: AppSpacing.sectionGap),
                      child: _DraftCard(
                        task: task,
                        isDark: isDark,
                        confidence: needsConfirm
                            ? l10n.draftsNeedsConfirmation
                            : l10n.draftsHighConfidence,
                        confidenceColor: needsConfirm
                            ? (isDark
                                ? AppColors.darkError
                                : AppColors.error)
                            : (isDark
                                ? AppColors.darkPrimary
                                : AppColors.primary),
                        borderColor: needsConfirm
                            ? (isDark
                                    ? AppColors.darkError
                                    : AppColors.error)
                                .withValues(alpha: 0.3)
                            : null,
                        onDelete: () {
                          ref
                              .read(captureDraftsProvider.notifier)
                              .removeDraft(index);
                        },
                        onToggleImportant: (value) {
                          task.isImportant = value;
                          ref
                              .read(captureDraftsProvider.notifier)
                              .updateDraft(index, task);
                        },
                        onOpen: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) =>
                                    EditTaskPage(task: task)),
                          );
                        },
                      ),
                    );
                  }),
                  const SizedBox(height: 80),
                ],
              ),
            ),
            _buildBottomActions(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDark, AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
      child: Row(
        children: [
          const SizedBox(width: 48),
          const Spacer(),
          Text(
            l10n.draftsTitle,
            style: AppTypography.navTitle.copyWith(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
          const Spacer(),
            IconButton(
                icon: Icon(Icons.close,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary),
            onPressed: _closeAndReturn,
          ),
        ],
      ),
    );
  }

  Widget _buildSourceSummary(bool isDark, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkPrimary : AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.description_outlined,
              color: Colors.white.withValues(alpha: 0.8), size: 20),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.draftsSourceSummary,
                  style: AppTypography.captionBold.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ref.watch(captureDraftsProvider).sourceText ??
                      (_drafts.isNotEmpty
                          ? _drafts.first.sourceText
                          : null) ??
                      l10n.draftsNoSourceText,
                  style: AppTypography.bodyMedium.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AppSpacing.md),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(ctx).dividerTheme.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                '选择要发布的空间',
                style: AppTypography.sectionTitle.copyWith(
                  color: Theme.of(ctx).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ...spaces.map((space) => ListTile(
                    title: Text(space.name),
                    subtitle: Text(space.type),
                    onTap: () => Navigator.of(ctx).maybePop(space),
                  )),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        );
      },
    );
    if (selected == null) return;
    final userId =
        Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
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
    await ref
        .read(sharedTasksProvider.notifier)
        .addSharedTask(sharedTask);
    if (mounted) {
      ref.read(captureDraftsProvider.notifier).removeDraft(0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已发布到 ${selected.name}')),
      );
    }
  }

  Widget _buildBottomActions(bool isDark) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceRaised : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _drafts.isEmpty
                      ? null
                      : () async {
                          final task = _drafts.first;
                          await ref
                              .read(taskActionsProvider.notifier)
                              .createTask(task);
                          ref
                              .read(captureDraftsProvider.notifier)
                              .removeDraft(0);
                        },
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  child: Text(
                    l10n.draftsAddToMyTodo,
                    style: AppTypography.button.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: OutlinedButton(
                  onPressed: _drafts.isEmpty
                      ? null
                      : () => _selectSpaceAndPost(_drafts.first),
                  style: OutlinedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                  child: Text(
                    l10n.draftsPostToSpace,
                    style: AppTypography.button.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _drafts.isEmpty
                  ? null
                  : () async {
                      for (final draft in _drafts) {
                        await ref
                            .read(taskActionsProvider.notifier)
                            .createTask(draft);
                      }
                      ref
                          .read(captureDraftsProvider.notifier)
                          .clearDrafts();
                      if (!mounted) return;
                      Navigator.of(context).maybePop();
                  },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDark ? AppColors.darkPrimary : AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppRadius.pill),
                ),
                elevation: 0,
              ),
              child: Text(
                l10n.draftsConfirmAll,
                style: AppTypography.button.copyWith(
                    color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DraftCard extends StatelessWidget {
  const _DraftCard({
    required this.task,
    required this.isDark,
    required this.confidence,
    required this.confidenceColor,
    required this.onDelete,
    required this.onToggleImportant,
    required this.onOpen,
    this.borderColor,
  });

  final Task task;
  final bool isDark;
  final String confidence;
  final Color confidenceColor;
  final Color? borderColor;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleImportant;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dueDate =
        DateFormat('yyyy-MM-dd', 'zh_CN').format(task.dueAt);
    final time = DateFormat('HH:mm', 'zh_CN').format(task.dueAt);

    return GestureDetector(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceRaised : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
              color: borderColor ??
                  (isDark
                      ? AppColors.darkBorder
                      : AppColors.border.withValues(alpha: 0.7))),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color:
                        const Color(0xFF1F1F26).withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome,
                    color: confidenceColor, size: 16),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  confidence,
                  style: AppTypography.captionBold.copyWith(
                    color: confidenceColor,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(Icons.delete_outline,
                      color: isDark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                      size: 20),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.draftsTaskTitle,
              style: AppTypography.captionBold.copyWith(
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            _InputBox(Icons.edit_outlined, task.title, isDark),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.draftsDueDate,
                        style: AppTypography.captionBold.copyWith(
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _InputBox(Icons.calendar_today_outlined,
                          dueDate, isDark),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.draftsTime,
                        style: AppTypography.captionBold.copyWith(
                          color: isDark
                              ? AppColors.darkTextTertiary
                              : AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _InputBox(
                          Icons.access_time_outlined, time, isDark),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Icon(Icons.school_outlined,
                    size: 18,
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  task.courseName,
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
                const Spacer(),
                Switch(
                  value: task.isImportant,
                  onChanged: onToggleImportant,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.draftsImportant,
                  style: AppTypography.meta.copyWith(
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InputBox extends StatelessWidget {
  const _InputBox(this.icon, this.value, this.isDark);

  final IconData icon;
  final String value;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceSecondary
            : AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(icon,
              size: 18,
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.textTertiary),
          const SizedBox(width: AppSpacing.md3),
          Expanded(
            child: Text(
              value,
              style: AppTypography.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
