import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/features/courses/presentation/providers/courses_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/models/task.dart';

class EditTaskPage extends ConsumerStatefulWidget {
  const EditTaskPage({super.key, this.task});

  final Task? task;

  @override
  @override
  ConsumerState<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends ConsumerState<EditTaskPage> {
  late final Task _task;
  late final TextEditingController _titleController;
  late final TextEditingController _courseController;
  DateTime _dueAt = DateTime.now().add(const Duration(days: 1));

  @override
  void initState() {
    super.initState();
    _task = widget.task ?? Task(
        id: 'new_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'local_user',
        title: '',
        dueAt: _dueAt,
      );
    _dueAt = _task.dueAt;
    _titleController = TextEditingController(text: _task.title);
    _courseController = TextEditingController(text: _task.courseName);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _courseController.dispose();
    super.dispose();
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
            onPressed: () => Navigator.of(context).pop()),
        title: Text(l10n.editTaskTitle,
            style: TextStyle(color: theme.colorScheme.onSurface)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              final updated = Task(
                id: _task.id,
                userId: _task.userId,
                title: _titleController.text.trim(),
                dueAt: _dueAt,
                courseId: _task.courseId,
                courseName: _courseController.text.trim(),
                isImportant: _task.isImportant,
                isCompleted: _task.isCompleted,
                status: _task.status,
                completedAt: _task.completedAt,
                note: _task.note,
                sourceId: _task.sourceId,
                sourceText: _task.sourceText,
                createdAt: _task.createdAt,
                updatedAt: DateTime.now(),
              );
              ref.read(taskActionsProvider.notifier).updateTask(updated);
              Navigator.of(context).pop();
            },
            child: Text(l10n.commonSave,
                style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.email, size: 24, color: theme.colorScheme.onSurface),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurface),
                    decoration: InputDecoration(
                        border: InputBorder.none,
                        hintStyle: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.school_outlined,
                    size: 20, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _courseController,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: theme.colorScheme.onSurface),
                    decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: l10n.editTaskCourse,
                        hintStyle: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                GestureDetector(
                  onTap: () =>
                      setState(() => _task.isImportant = !_task.isImportant),
                  child: _buildChip(theme, Icons.star, l10n.editTaskImportant,
                      _task.isImportant),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () =>
                      setState(() => _task.isCompleted = !_task.isCompleted),
                  child: _buildChip(
                      theme,
                      null,
                      _task.isCompleted
                          ? l10n.editTaskCompleted
                          : l10n.editTaskPending,
                      _task.isCompleted),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildEditRow(theme,
                icon: Icons.calendar_today_outlined,
                label: l10n.editTaskDeadline,
                value: formatTaskSubtitle(_dueAt),
                onTap: _pickDeadline),
            const SizedBox(height: 16),
            _buildEditRow(theme,
                icon: Icons.school_outlined,
                label: l10n.editTaskCourse,
                value: _task.courseName,
                onTap: _pickCourse),
            const SizedBox(height: 16),
            _buildEditRow(theme,
                icon: Icons.notifications_none_outlined,
                label: l10n.editTaskReminders,
                value: l10n.editTaskReminderValue,
                onTap: () => _showInfo(context, l10n.editTaskReminders)),
            const SizedBox(height: 40),
            Row(
              children: [
                Icon(Icons.notes,
                    size: 20, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Text(l10n.editTaskNotes,
                    style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.email, size: 20, color: theme.colorScheme.onSurface),
                const SizedBox(width: 12),
                Expanded(
                    child: Text(_task.note ?? l10n.editTaskNoNotes,
                        style: TextStyle(
                            fontSize: 15, color: theme.colorScheme.onSurface))),
              ],
            ),
            const SizedBox(height: 48),
            Center(
                child: Text(l10n.editTaskSourceContext,
                    style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.bold,
                        fontSize: 13))),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.6))),
              child: Column(
                children: [
                  Text(l10n.editTaskSourceLabel,
                      style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12)),
                  const SizedBox(height: 12),
                  Text(_task.sourceText ?? l10n.editTaskNoSourceText,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          fontStyle: FontStyle.italic,
                          color: theme.colorScheme.onSurface)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueAt,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;
    setState(() => _dueAt = DateTime(date.year, date.month, date.day, _dueAt.hour, _dueAt.minute));
  }

  Future<void> _pickCourse() async {
    final courses = ref.read(coursesProvider).value ?? const [];
    if (courses.isEmpty) {
      _showInfo(context, '暂无可选课程');
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        children: courses
            .map(
              (course) => ListTile(
                title: Text(course.name),
                onTap: () => Navigator.of(sheetContext).pop(course.name),
              ),
            )
            .toList(),
      ),
    );
    if (picked != null) {
      setState(() => _courseController.text = picked);
    }
  }

  void _showInfo(BuildContext context, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('OK')),
        ],
      ),
    );
  }

  Widget _buildChip(
      ThemeData theme, IconData? icon, String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6))),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon,
                size: 16,
                color:
                    isSelected ? Colors.orange : theme.colorScheme.onSurface),
            const SizedBox(width: 8),
          ],
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: theme.colorScheme.onSurface)),
        ],
      ),
    );
  }

  Widget _buildEditRow(ThemeData theme,
      {required IconData icon,
      required String label,
      required String value,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color:
                      theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: theme.colorScheme.primary, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: theme.colorScheme.onSurface)),
                ],
              ),
            ),
            Icon(Icons.chevron_right,
                color: theme.colorScheme.onSurfaceVariant, size: 20),
          ],
        ),
      ),
    );
  }
}
