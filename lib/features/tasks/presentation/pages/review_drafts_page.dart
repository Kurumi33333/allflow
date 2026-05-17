import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          l10n.draftsTitle,
          style:
              const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: const SizedBox(),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              l10n.draftsDetectedCount(_drafts.length),
              style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
                _buildSourceSummary(),
                const SizedBox(height: 24),
                ..._drafts.asMap().entries.map((entry) {
                  final index = entry.key;
                  final task = entry.value;
                  final needsConfirm = index == 1;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: _DraftCard(
                      task: task,
                      confidence: needsConfirm
                          ? l10n.draftsNeedsConfirmation
                          : l10n.draftsHighConfidence,
                      confidenceColor:
                          needsConfirm ? Colors.red : theme.colorScheme.primary,
                      borderColor: needsConfirm
                          ? Colors.red.withValues(alpha: 0.3)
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
                          MaterialPageRoute(
                              builder: (_) => EditTaskPage(task: task)),
                        );
                      },
                    ),
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
          ),
          _buildBottomActions(theme),
        ],
      ),
    );
  }

  Widget _buildSourceSummary() {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.description_outlined,
              color: theme.colorScheme.onPrimary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.draftsSourceSummary,
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ref.watch(captureDraftsProvider).sourceText ??
                      (_drafts.isNotEmpty ? _drafts.first.sourceText : null) ??
                      l10n.draftsNoSourceText,
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Text(
                '选择要发布的空间',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(ctx).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              ...spaces.map((space) => ListTile(
                    title: Text(space.name),
                    subtitle: Text(space.type),
                    onTap: () => Navigator.of(ctx).pop(space),
                  )),
              const SizedBox(height: 16),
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
    await ref.read(sharedTasksProvider.notifier).addSharedTask(sharedTask);
    if (mounted) {
      ref.read(captureDraftsProvider.notifier).removeDraft(0);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已发布到 ${selected.name}')),
      );
    }
  }

  Widget _buildBottomActions(ThemeData theme) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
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
                          await ref.read(taskActionsProvider.notifier).createTask(task);
                          ref.read(captureDraftsProvider.notifier).removeDraft(0);
                        },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.draftsAddToMyTodo,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: _drafts.isEmpty
                      ? null
                      : () => _selectSpaceAndPost(_drafts.first),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    l10n.draftsPostToSpace,
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _drafts.isEmpty
                  ? null
                  : () async {
                      for (final draft in _drafts) {
                        await ref.read(taskActionsProvider.notifier).createTask(draft);
                      }
                      ref.read(captureDraftsProvider.notifier).clearDrafts();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                l10n.draftsConfirmAll,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onPrimary),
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
    required this.confidence,
    required this.confidenceColor,
    required this.onDelete,
    required this.onToggleImportant,
    required this.onOpen,
    this.borderColor,
  });

  final Task task;
  final String confidence;
  final Color confidenceColor;
  final Color? borderColor;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleImportant;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final dueDate = DateFormat('yyyy-MM-dd', 'zh_CN').format(task.dueAt);
    final time = DateFormat('HH:mm', 'zh_CN').format(task.dueAt);

    return GestureDetector(
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: borderColor ??
                  theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: confidenceColor, size: 16),
                const SizedBox(width: 8),
                Text(
                  confidence,
                  style: TextStyle(
                    color: confidenceColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(
                    Icons.delete_outline,
                    color: theme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.draftsTaskTitle,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 8),
            _InputBox(Icons.email, task.title),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.draftsDueDate,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _InputBox(Icons.calendar_today, dueDate),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.draftsTime,
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _InputBox(Icons.email, time),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(Icons.school_outlined,
                    size: 18, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Text(
                  task.courseName,
                  style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
                ),
                const Spacer(),
                Switch(
                  value: task.isImportant,
                  onChanged: onToggleImportant,
                  activeTrackColor:
                      theme.colorScheme.primary.withValues(alpha: 0.3),
                  activeThumbColor: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  l10n.draftsImportant,
                  style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant, fontSize: 13),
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
  const _InputBox(this.icon, this.value);

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color:
            theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
