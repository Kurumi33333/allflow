import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/data/mock_data.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/models/shared_task.dart';

class SharedPoolPage extends ConsumerStatefulWidget {
  const SharedPoolPage({super.key});

  @override
  @override
  ConsumerState<SharedPoolPage> createState() => _SharedPoolPageState();
}

class _SharedPoolPageState extends ConsumerState<SharedPoolPage> {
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
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l10n.spacesSharedPool,
            style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.bold)),
        centerTitle: false,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: _tasks.isEmpty
          ? Center(
              child: Text(l10n.spacesEmpty,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
            )
          : ListView(
              padding: const EdgeInsets.all(24),
              children: _tasks
                  .map(
                    (task) => _SharedTaskCard(
                      task: task,
                      onIgnore: () => _ignoreTask(task),
                      onAdd: () => _pullTask(task),
                    ),
                  )
                  .toList(),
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
