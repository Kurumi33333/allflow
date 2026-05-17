import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  bool _showCompleted = false;

  List<Task> get _tasks => ref.watch(todayTasksProvider).value ?? const [];

  List<Task> get _overdue => _tasks.where((t) {
        final today = DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        );
        final dueDay = DateTime(t.dueAt.year, t.dueAt.month, t.dueAt.day);
        return !t.isCompleted && dueDay.isBefore(today);
      }).toList();

  List<Task> get _today => _tasks.where((t) {
        final today = DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
        );
        final dueDay = DateTime(t.dueAt.year, t.dueAt.month, t.dueAt.day);
        return !t.isCompleted && dueDay.isAtSameMomentAs(today);
      }).toList();

  List<Task> get _completed => _tasks.where((t) => t.isCompleted).toList();

  void _toggleComplete(Task task) {
    ref.read(taskActionsProvider.notifier).toggleComplete(task);
  }

  void _toggleImportant(Task task) {
    ref.read(taskActionsProvider.notifier).toggleImportant(task);
  }

  void _removeTask(Task task) {
    ref.read(taskActionsProvider.notifier).deleteTask(task.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  const SizedBox(height: 12),
                  _buildPendingBanner(context),
                  const SizedBox(height: 32),
                  if (_overdue.isNotEmpty) ...[
                    _buildSectionHeader(
                        context, l10n.todayOverdue, '${_overdue.length}'),
                    const SizedBox(height: 12),
                    ..._overdue.map((task) => _buildTaskCard(context, task)),
                  ] else
                  _EmptyState(
                      icon: Icons.schedule,
                      message: l10n.todayNoOverdueTasks,
                      buttonLabel: l10n.todayAddTask,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const CapturePage()),
                        );
                      },
                    ),
                  if (_today.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    _buildSectionHeader(
                        context, l10n.commonToday, '${_today.length}'),
                    const SizedBox(height: 12),
                    ..._today.map((task) => _buildTaskCard(context, task)),
                  ] else
                    _EmptyState(
                      icon: Icons.today_outlined,
                      message: l10n.todayNoTasksToday,
                      buttonLabel: l10n.todayCapture,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const CapturePage()),
                        );
                      },
                    ),
                  const SizedBox(height: 24),
                  _buildCompletedSection(),
                  if (_showCompleted) ...[
                    const SizedBox(height: 12),
                    if (_completed.isEmpty)
                      _EmptyState(
                        icon: Icons.check_circle_outline,
                        message: l10n.todayNoCompletedTasks,
                        buttonLabel: l10n.commonHide,
                        onPressed: () => setState(() => _showCompleted = false),
                      )
                    else
                      ..._completed
                          .map((task) => _buildTaskCard(context, task)),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CapturePage()),
          );
        },
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(
          l10n.todayCapture,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }

  Widget _buildTaskCard(BuildContext context, Task task) {
    return _TaskCard(
      task: task,
      subtitleColor: Colors.red,
      onToggleComplete: () => _toggleComplete(task),
      onToggleImportant: () => _toggleImportant(task),
      onDelete: () => _removeTask(task),
      onOpen: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => EditTaskPage(task: task)),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final l10n = context.l10n;
    final dateStr = DateFormat('M月d日 EEEE', 'zh_CN').format(now);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateStr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  l10n.commonToday,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const CalendarPage()),
              );
            },
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: theme.colorScheme.primary,
            radius: 18,
            child: const Text(
              'AR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingBanner(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final sharedTasks = ref.watch(sharedTasksProvider).value ?? [];
    final count = sharedTasks.length;
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SpacesPage()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.groups,
                color: theme.colorScheme.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.todaySharedPending(count),
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    l10n.todaySharedPendingSubtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, String count) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: theme.colorScheme.onSurface),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            count,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface),
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: () => setState(() => _showCompleted = !_showCompleted),
          child: Text(_showCompleted ? l10n.commonHide : l10n.commonShow),
        ),
      ],
    );
  }

  Widget _buildCompletedSection() {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => setState(() => _showCompleted = !_showCompleted),
      child: Row(
        children: [
          Icon(Icons.keyboard_arrow_down,
              color: theme.colorScheme.onSurfaceVariant, size: 20),
          const SizedBox(width: 8),
          Text(
            context.l10n.todayCompletedCount(_completed.length),
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.subtitleColor,
    required this.onToggleComplete,
    required this.onToggleImportant,
    required this.onDelete,
    required this.onOpen,
  });

  final Task task;
  final Color subtitleColor;
  final VoidCallback onToggleComplete;
  final VoidCallback onToggleImportant;
  final VoidCallback onDelete;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onOpen,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onToggleComplete,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: task.isCompleted
                        ? Colors.green
                        : Colors.grey.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(6),
                  color: task.isCompleted ? Colors.green : null,
                ),
                child: task.isCompleted
                    ? Icon(Icons.check,
                        size: 16, color: theme.colorScheme.onPrimary)
                    : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      decoration:
                          task.isCompleted ? TextDecoration.lineThrough : null,
                      color: task.isCompleted
                          ? theme.colorScheme.onSurfaceVariant
                          : theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatTaskSubtitle(task.dueAt),
                    style: TextStyle(
                      color: subtitleColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onToggleImportant,
              child: Icon(
                task.isImportant ? Icons.star : Icons.star_border,
                color: task.isImportant
                    ? theme.colorScheme.tertiary
                    : theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.message,
    required this.buttonLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String message;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:
            theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: theme.colorScheme.onSurfaceVariant, size: 24),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant, fontSize: 12),
          ),
          TextButton(
            onPressed: onPressed,
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}
