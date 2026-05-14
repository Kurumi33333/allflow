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

  @override
  void initState() {
    super.initState();
    _task = widget.task ?? mockTasks.first;
    _titleController = TextEditingController(text: _task.title);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Edit Task', style: TextStyle(color: Colors.black)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => debugPrint('Save task: ${_titleController.text}'),
            child: const Text(
              'Save',
              style: TextStyle(
                color: Color(0xFF5D5FEF),
                fontWeight: FontWeight.bold,
              ),
            ),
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
                const Icon(Icons.email, size: 24, color: Colors.black87),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintStyle: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _task.isImportant = !_task.isImportant),
                  child: _buildChip(Icons.star, 'Important', _task.isImportant),
                ),
                const SizedBox(width: 12),
                _buildChip(null, _task.isCompleted ? 'Completed' : 'Pending', false),
              ],
            ),
            const SizedBox(height: 32),
            _buildEditRow(
              icon: Icons.calendar_today_outlined,
              label: 'Deadline',
              value: formatTaskSubtitle(_task.dueAt),
              onTap: () => debugPrint('Edit deadline'),
            ),
            const SizedBox(height: 16),
            _buildEditRow(
              icon: Icons.school_outlined,
              label: 'Course',
              value: _task.courseName,
              onTap: () => debugPrint('Edit course'),
            ),
            const SizedBox(height: 16),
            _buildEditRow(
              icon: Icons.notifications_none_outlined,
              label: 'Reminders',
              value: '1 day before, 2 hours before',
              onTap: () => debugPrint('Edit reminders'),
            ),
            const SizedBox(height: 40),
            const Row(
              children: [
                Icon(Icons.notes, size: 20, color: Colors.grey),
                SizedBox(width: 12),
                Text(
                  'Notes',
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.email, size: 20, color: Colors.black87),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(_task.note ?? 'No notes', style: const TextStyle(fontSize: 15)),
                ),
              ],
            ),
            const SizedBox(height: 48),
            const Center(
              child: Text(
                'Source Context',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
              ),
              child: Column(
                children: [
                  Text(
                    'Extracted from QQ Group notification',
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _task.sourceText ?? 'No source text available.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(IconData? icon, String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.orange : Colors.black,
            ),
            const SizedBox(width: 8),
          ],
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildEditRow({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF0EFFF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFF5D5FEF), size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}
