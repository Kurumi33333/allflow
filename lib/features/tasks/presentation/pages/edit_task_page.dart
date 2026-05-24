import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/courses/presentation/providers/courses_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_content.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_course_picker_sheet.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_info_dialog.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditTaskPage extends ConsumerStatefulWidget {
  const EditTaskPage({super.key, this.task});

  final Task? task;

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
    _task = widget.task ??
        Task(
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: EditTaskContent(
          task: _task,
          isDark: isDark,
          titleController: _titleController,
          courseController: _courseController,
          dueAt: _dueAt,
          onSave: _saveTask,
          onToggleImportant: () => setState(() => _task.isImportant = !_task.isImportant),
          onToggleCompleted: () => setState(() => _task.isCompleted = !_task.isCompleted),
          onPickDeadline: _pickDeadline,
          onPickCourse: _pickCourse,
          onShowInfo: _showInfo,
        ),
      ),
    );
  }

  Future<void> _saveTask() async {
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
    final actions = ref.read(taskActionsProvider.notifier);
    if (widget.task == null) {
      await actions.createTask(updated);
    } else {
      await actions.updateTask(updated);
    }
    if (mounted) {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueAt,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueAt),
    );
    if (time == null) return;
    setState(() => _dueAt = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _pickCourse() async {
    final courses = ref.read(coursesProvider).value ?? const [];
    if (courses.isEmpty) {
      _showInfo('暂无可选课程');
      return;
    }
    final picked = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.sm),
        ),
      ),
      builder: (_) => EditTaskCoursePickerSheet(
        isDark: Theme.of(context).brightness == Brightness.dark,
      ),
    );
    if (picked != null) {
      setState(() => _courseController.text = picked);
    }
  }

  void _showInfo(String message) {
    showDialog<void>(
      context: context,
      builder: (_) => EditTaskInfoDialog(message: message),
    );
  }
}
