import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/home/presentation/widgets/today_capture_fab.dart';
import 'package:allflow/features/home/presentation/widgets/today_page_content.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';

class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key});

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  bool _showCompleted = true;
  final Set<String> _completingIds = {};
  final Set<String> _exitingIds = {};
  final Set<String> _enteringIds = {};

  List<Task> get _tasks => ref.watch(todayTasksProvider).value ?? const [];

  List<Task> get _overdue => _tasks.where((t) {
        final today = _normalizeDate(DateTime.now());
        final dueDay = _normalizeDate(t.dueAt);
        return !t.isCompleted && dueDay.isBefore(today);
      }).toList();

  List<Task> get _upcoming => _tasks.where((t) {
        final today = _normalizeDate(DateTime.now());
        final dueDay = _normalizeDate(t.dueAt);
        return !t.isCompleted && !dueDay.isBefore(today);
      }).toList();

  List<Task> get _completed => _tasks.where((t) => t.isCompleted).toList();

  DateTime _normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  void _toggleComplete(Task task) {
    ref.read(taskActionsProvider.notifier).toggleComplete(task);
  }

  void _handleCompleteTap(Task task) {
    if (_completingIds.contains(task.id)) return;
    setState(() {
      _completingIds.add(task.id);
      _exitingIds.add(task.id);
    });
    Future.delayed(AppMotion.checkComplete, () {
      _toggleComplete(task);
      if (mounted) {
        setState(() {
          _completingIds.remove(task.id);
          _exitingIds.remove(task.id);
          _enteringIds.add(task.id);
        });
        Future.delayed(AppMotion.taskEnter, () {
          if (mounted) {
            setState(() => _enteringIds.remove(task.id));
          }
        });
      }
    });
  }

  void _toggleImportant(Task task) {
    ref.read(taskActionsProvider.notifier).toggleImportant(task);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dateStr = DateFormat('M月d日 EEEE', 'zh_CN').format(now);
    final pendingCount = _tasks.where((t) => !t.isCompleted).length;

    return AppPageScaffold(
      title: context.l10n.commonToday,
      floatingActionButton: TodayCaptureFab(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CapturePage()),
        ),
      ),
      children: [
        TodayPageContent(
          dateStr: dateStr,
          pendingCount: pendingCount,
          sharedPendingCount: ref.watch(sharedTasksProvider).value?.length ?? 0,
          overdue: _overdue,
          upcoming: _upcoming,
          completed: _completed,
          showCompleted: _showCompleted,
          onCompletedToggle: () => setState(() => _showCompleted = !_showCompleted),
          onOpenSpaces: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SpacesPage()),
          ),
          onTaskOpen: _openTask,
          onTaskComplete: _handleCompleteTap,
          onTaskImportant: _toggleImportant,
          completingIds: _completingIds,
          exitingIds: _exitingIds,
          enteringIds: _enteringIds,
        ),
      ],
    );
  }

  void _openTask(Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EditTaskPage(task: task)),
    );
  }
}
