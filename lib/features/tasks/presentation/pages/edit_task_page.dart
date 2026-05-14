import 'package:flutter/material.dart';
import 'package:allflow/data/mock_data.dart';
import 'package:allflow/models/task.dart';

class EditTaskPage extends StatefulWidget {
  const EditTaskPage({super.key, this.task});

  final Task? task;

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  late final Task _task;
  late final TextEditingController _titleController;
  late final TextEditingController _courseController;

  @override
  void initState() {
    super.initState();
    _task = widget.task ?? mockTasks.first;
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
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface), onPressed: () => Navigator.of(context).pop()),
        title: Text('Edit Task', style: TextStyle(color: theme.colorScheme.onSurface)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _task.title = _titleController.text.trim();
                _task.courseName = _courseController.text.trim();
              });
              Navigator.of(context).pop();
            },
            child: Text('Save', style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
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
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface),
                    decoration: InputDecoration(border: InputBorder.none, hintStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurfaceVariant)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Icon(Icons.school_outlined, size: 20, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _courseController,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface),
                    decoration: InputDecoration(border: InputBorder.none, hintText: 'Course', hintStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _task.isImportant = !_task.isImportant),
                  child: _buildChip(theme, Icons.star, 'Important', _task.isImportant),
                ),
                const SizedBox(width: 12),
                GestureDetector(
                  onTap: () => setState(() => _task.isCompleted = !_task.isCompleted),
                  child: _buildChip(theme, null, _task.isCompleted ? 'Completed' : 'Pending', _task.isCompleted),
                ),
              ],
            ),

            const SizedBox(height: 32),
            _buildEditRow(theme, icon: Icons.calendar_today_outlined, label: 'Deadline', value: formatTaskSubtitle(_task.dueAt), onTap: () => debugPrint('Edit deadline')),
            const SizedBox(height: 16),
            _buildEditRow(theme, icon: Icons.school_outlined, label: 'Course', value: _task.courseName, onTap: () => debugPrint('Edit course')),
            const SizedBox(height: 16),
            _buildEditRow(theme, icon: Icons.notifications_none_outlined, label: 'Reminders', value: '1 day before, 2 hours before', onTap: () => debugPrint('Edit reminders')),
            const SizedBox(height: 40),
            Row(
              children: [
                Icon(Icons.notes, size: 20, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 12),
                Text('Notes', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.email, size: 20, color: theme.colorScheme.onSurface),
                const SizedBox(width: 12),
                Expanded(child: Text(_task.note ?? 'No notes', style: TextStyle(fontSize: 15, color: theme.colorScheme.onSurface))),
              ],
            ),
            const SizedBox(height: 48),
            Center(child: Text('Source Context', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold, fontSize: 13))),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6))),
              child: Column(
                children: [
                  Text('Extracted from QQ Group notification', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
                  const SizedBox(height: 12),
                  Text(_task.sourceText ?? 'No source text available.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.5, fontStyle: FontStyle.italic, color: theme.colorScheme.onSurface)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(ThemeData theme, IconData? icon, String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6))),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: isSelected ? Colors.orange : theme.colorScheme.onSurface),
            const SizedBox(width: 8),
          ],
          Text(label, style: TextStyle(fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface)),
        ],
      ),
    );
  }

  Widget _buildEditRow(ThemeData theme, {required IconData icon, required String label, required String value, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: theme.colorScheme.primary, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 11, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant, size: 20),
          ],
        ),
      ),
    );
  }
}
