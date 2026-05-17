import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/data/remote/supabase_space_client.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_pool_page.dart';
import 'package:allflow/features/spaces/presentation/pages/space_detail_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_primary_button.dart';
import 'package:allflow/shared/widgets/app_secondary_button.dart';
import 'package:allflow/shared/widgets/app_section_header.dart';
import 'package:allflow/shared/widgets/app_task_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SpacesPage extends ConsumerStatefulWidget {
  const SpacesPage({super.key});

  @override
  ConsumerState<SpacesPage> createState() => _SpacesPageState();
}

class _SpacesPageState extends ConsumerState<SpacesPage> {
  void _ignoreTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).ignoreTask(task.id);
  }

  Future<void> _pullTask(SharedTask task) async {
    await ref.read(sharedTasksProvider.notifier).pullTask(task);
  }

  Future<void> _createSpace() async {
    final l10n = context.l10n;
    final nameCtrl = TextEditingController();
    final typeCtrl = TextEditingController(text: 'class');
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.spacesTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: '空间名称'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: typeCtrl,
              decoration: const InputDecoration(labelText: '类型(class/group)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (result != true) return;
    final name = nameCtrl.text.trim();
    if (name.isEmpty) return;
    await ref.read(spacesProvider.notifier).addSpace(
          Space(
            id: '',
            name: name,
            type: typeCtrl.text.trim().isEmpty ? 'class' : typeCtrl.text.trim(),
            ownerId: Supabase.instance.client.auth.currentUser?.id,
            memberCount: 1,
          ),
        );
  }

  Future<void> _joinSpaceByCode() async {
    final l10n = context.l10n;
    final codeCtrl = TextEditingController();
    final joined = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.spacesJoinCode),
        content: TextField(
          controller: codeCtrl,
          decoration: const InputDecoration(labelText: '邀请码'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (joined != true) return;
    final inviteCode = codeCtrl.text.trim();
    if (inviteCode.isEmpty) return;

    final client = SupabaseSpaceClient(Supabase.instance.client);
    final spaceId = await client.resolveInviteCode(inviteCode);
    if (spaceId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('邀请码无效')),
      );
      return;
    }

    final remoteSpaces = await client.fetchAll();
    final row = remoteSpaces.cast<Map<String, dynamic>>().firstWhere(
          (entry) => entry['id'] == spaceId,
          orElse: () => <String, dynamic>{
            'id': spaceId,
            'name': inviteCode,
            'type': 'class',
          },
        );
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先登录后再加入空间')),
      );
      return;
    }
    await client.joinSpace(spaceId, currentUser.id, 'member');
    await ref.read(spacesProvider.notifier).addSpace(
          Space(
            id: row['id'] as String,
            name: row['name'] as String? ?? inviteCode,
            type: row['type'] as String? ?? 'class',
            ownerId: row['owner_id'] as String?,
            inviteCode: row['invite_code'] as String?,
            memberCount: (row['space_members'] as List?)?.length ?? 0,
          ),
        );
  }

  String _postedByInitial(String postedBy) {
    final trimmed = postedBy.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.substring(0, 1).toUpperCase();
  }

  String _postedByLabel(BuildContext context, String postedBy) {
    final trimmed = postedBy.trim();
    if (trimmed.isEmpty) return context.l10n.spacesPostedBy('Unknown');
    return context.l10n.spacesPostedBy(trimmed);
  }

  Widget _buildLoadingState() {
    return const Padding(
      padding: EdgeInsets.only(top: AppSpacing.xl),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildErrorState(BuildContext context, VoidCallback onRetry) {
    return AppEmptyState(
      icon: Icons.error_outline,
      message: context.l10n.authUnknownError,
      actionLabel: context.l10n.commonSave,
      onAction: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final spacesAsync = ref.watch(spacesProvider);
    final tasksAsync = ref.watch(sharedTasksProvider);
    final newCount = tasksAsync.value?.length ?? 0;

    return AppPageScaffold(
      title: l10n.spacesTitle,
      actions: [
        IconButton(
          icon: Icon(Icons.add_circle_outline, color: theme.colorScheme.primary),
          onPressed: _createSpace,
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
      children: [
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.spacesSubtitle,
          style: AppTypography.meta.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        AppSectionHeader(
          title: l10n.spacesYourSpaces,
          trailing: AppSecondaryButton(
            label: l10n.spacesJoinCode,
            expand: false,
            onPressed: _joinSpaceByCode,
          ),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        ...spacesAsync.when(
          data: (spaces) {
            if (spaces.isEmpty) {
              return [
                AppEmptyState(
                  icon: Icons.groups_outlined,
                  message: l10n.spacesEmpty,
                  actionLabel: l10n.spacesJoinCode,
                  onAction: _joinSpaceByCode,
                ),
              ];
            }
            return spaces.map((space) => _SpaceCard(space: space)).toList();
          },
          loading: () => [_buildLoadingState()],
          error: (_, __) => [
            _buildErrorState(context, () => ref.invalidate(spacesProvider)),
          ],
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        AppSectionHeader(
          title: l10n.spacesSharedPool,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (newCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    '$newCount ${l10n.spacesNewBadge}',
                    style: AppTypography.caption.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const SizedBox(width: AppSpacing.sm),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SharedPoolPage()),
                ),
                child: Text(l10n.spacesViewAll),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        ...tasksAsync.when(
          data: (tasks) {
            if (tasks.isEmpty) {
              return [
                AppEmptyState(
                  icon: Icons.inbox_outlined,
                  message: l10n.spacesEmpty,
                ),
              ];
            }
            return tasks
                .map(
                  (task) => _SharedTaskCard(
                    task: task,
                    postedByLabel: _postedByLabel(context, task.postedBy),
                    postedByInitial: _postedByInitial(task.postedBy),
                    onIgnore: () => _ignoreTask(task),
                    onAdd: () => _pullTask(task),
                  ),
                )
                .toList();
          },
          loading: () => [_buildLoadingState()],
          error: (_, __) => [
            _buildErrorState(context, () => ref.invalidate(sharedTasksProvider)),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }
}

class _SpaceCard extends StatelessWidget {
  const _SpaceCard({required this.space});

  final Space space;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final accent =
        space.type == 'class' ? theme.colorScheme.primary : theme.colorScheme.tertiary;

    return AppTaskCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SpaceDetailPage(space: space)),
      ),
      title: space.name,
      subtitle:
          '${l10n.spacesMembers(space.memberCount)} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
      leading: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(
          space.type == 'class' ? Icons.school_outlined : Icons.groups_outlined,
          color: theme.colorScheme.onPrimary,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _SharedTaskCard extends StatelessWidget {
  const _SharedTaskCard({
    required this.task,
    required this.postedByLabel,
    required this.postedByInitial,
    required this.onIgnore,
    required this.onAdd,
  });

  final SharedTask task;
  final String postedByLabel;
  final String postedByInitial;
  final VoidCallback onIgnore;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: AppTypography.sectionTitle.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (task.isImportant)
                Icon(Icons.star, color: theme.colorScheme.tertiary, size: 20),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 14,
                color: theme.colorScheme.error,
              ),
              const SizedBox(width: AppSpacing.xs + 2),
              Text(
                formatSharedDue(task.dueAt),
                style: AppTypography.meta.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                child: Text(
                  postedByInitial,
                  style: AppTypography.caption.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  postedByLabel,
                  style: AppTypography.meta.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              TextButton(
                onPressed: onIgnore,
                child: Text(l10n.spacesIgnore),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppPrimaryButton(
                label: l10n.spacesAddToMyTodo,
                expand: false,
                onPressed: onAdd,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
