import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/data/mock_data.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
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
  List<SharedTask> get _tasks => ref.watch(sharedTasksProvider).value ?? mockSharedTasks;

  void _ignoreTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).ignoreTask(task.id);
  }

  void _pullTask(SharedTask task) {
    ref.read(sharedTasksProvider.notifier).pullTask(task);
    debugPrint('Add to My Todo: ${task.title}');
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
            onPressed: () => debugPrint('Add space tapped'),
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
                onPressed: () => debugPrint('Join Code tapped'),
                child: Text(l10n.spacesJoinCode,
                    style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...mockSpaces.map((space) => _SpaceCard(space: space)),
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
