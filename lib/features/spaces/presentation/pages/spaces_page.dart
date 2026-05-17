import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/data/remote/supabase_space_client.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_pool_page.dart';
import 'package:allflow/features/spaces/presentation/pages/space_detail_page.dart';

class SpacesPage extends ConsumerStatefulWidget {
  const SpacesPage({super.key});

  @override
  @override
  ConsumerState<SpacesPage> createState() => _SpacesPageState();
}

class _SpacesPageState extends ConsumerState<SpacesPage> {
  List<SharedTask> get _tasks => ref.watch(sharedTasksProvider).value ?? const [];
  List<Space> get _spaces => ref.watch(spacesProvider).value ?? const [];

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
        title: const Text('创建空间'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: '空间名称')),
            const SizedBox(height: 12),
            TextField(controller: typeCtrl, decoration: const InputDecoration(labelText: '类型(class/group)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.commonSave)),
        ],
      ),
    );
    if (result != true) return;
    final name = nameCtrl.text.trim();
    if (name.isEmpty) return;
    await ref.read(spacesProvider.notifier).addSpace(
      Space(
        id: 'space_${DateTime.now().millisecondsSinceEpoch}',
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
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.commonCancel)),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.commonSave)),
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('邀请码无效')));
      return;
    }

    final remoteSpaces = await client.fetchAll();
    final row = remoteSpaces.cast<Map<String, dynamic>>().firstWhere(
          (entry) => entry['id'] == spaceId,
          orElse: () => <String, dynamic>{'id': spaceId, 'name': inviteCode, 'type': 'class'},
        );
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请先登录后再加入空间')));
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final newCount = _tasks.length;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.spacesTitle,
            style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface)),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle_outline,
                color: theme.colorScheme.primary),
            onPressed: _createSpace,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l10n.spacesSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.spacesYourSpaces,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface)),
              TextButton(
                onPressed: _joinSpaceByCode,
                child: Text(l10n.spacesJoinCode,
                    style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_spaces.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l10n.spacesEmpty,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
            )
          else
            ..._spaces.map((space) => _SpaceCard(space: space)),
          const SizedBox(height: 32),
          Row(
            children: [
              Text(l10n.spacesSharedPool,
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface)),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                    color: theme.colorScheme.error,
                    borderRadius: BorderRadius.circular(8)),
                child: Text('$newCount ${l10n.spacesNewBadge}',
                    style: TextStyle(
                        color: theme.colorScheme.onError,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SharedPoolPage())),
                child: Text(l10n.spacesViewAll,
                    style:
                        TextStyle(color: theme.colorScheme.onSurfaceVariant)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                  child: Text(l10n.spacesEmpty,
                      style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant))),
            )
          else
            ..._tasks.map(
              (task) => _SharedTaskCard(
                task: task,
                onIgnore: () => _ignoreTask(task),
                onAdd: () => _pullTask(task),
              ),
            ),
        ],
      ),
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
    final accent = space.type == 'class'
        ? theme.colorScheme.primary
        : theme.colorScheme.error;

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => SpaceDetailPage(space: space))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: accent, borderRadius: BorderRadius.circular(14)),
              child: Icon(
                  space.type == 'class'
                      ? Icons.school_outlined
                      : Icons.groups_outlined,
                  color: theme.colorScheme.onPrimary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(space.name,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: theme.colorScheme.onSurface)),
                  const SizedBox(height: 4),
                  Text(
                      '${l10n.spacesMembers(space.memberCount)} · ${space.type == 'class' ? l10n.spacesTypeClass : l10n.spacesTypeGroup}',
                      style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _SharedTaskCard extends StatelessWidget {
  const _SharedTaskCard({
    required this.task,
    required this.onIgnore,
    required this.onAdd,
  });

  final SharedTask task;
  final VoidCallback onIgnore;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(task.title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        height: 1.3,
                        color: theme.colorScheme.onSurface)),
              ),
              if (task.isImportant)
                Icon(Icons.star, color: theme.colorScheme.tertiary, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today,
                  size: 14, color: theme.colorScheme.error),
              const SizedBox(width: 6),
              Text(formatSharedDue(task.dueAt),
                  style: TextStyle(
                      color: theme.colorScheme.error,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                child: Text(task.postedBy.substring(0, 1),
                    style: TextStyle(
                        fontSize: 10, color: theme.colorScheme.onSurface)),
              ),
              const SizedBox(width: 8),
              Text(l10n.spacesPostedBy(task.postedBy),
                  style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
              const Spacer(),
              TextButton(
                onPressed: onIgnore,
                child: Text(l10n.spacesIgnore,
                    style: TextStyle(color: theme.colorScheme.primary)),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: onAdd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.surface,
                  foregroundColor: theme.colorScheme.onSurface,
                  elevation: 0,
                  side: BorderSide(
                      color: theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.6)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: Text(l10n.spacesAddToMyTodo,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
