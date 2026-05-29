import 'dart:convert';

import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_content.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_info_dialog.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditTaskPage extends ConsumerStatefulWidget {
  const EditTaskPage({super.key, this.task, this.aiRawResponse});

  final Task? task;
  final String? aiRawResponse;

  @override
  ConsumerState<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends ConsumerState<EditTaskPage> {
  late final Task _task;
  late final TextEditingController _titleController;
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
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final captureState = ref.watch(captureDraftsProvider);
    final fallbackAiRaw = (captureState.sourceText != null &&
            captureState.sourceText == _task.sourceText)
        ? captureState.aiRawResponse
        : null;
    final resolvedAiRaw = widget.aiRawResponse ?? fallbackAiRaw;
    final hasSourceText =
        _task.sourceText != null && _task.sourceText!.trim().isNotEmpty;
    final hasAiRawResponse =
        resolvedAiRaw != null && resolvedAiRaw.trim().isNotEmpty;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.surface,
      body: SafeArea(
        child: EditTaskContent(
          task: _task,
          isDark: isDark,
          titleController: _titleController,
          dueAt: _dueAt,
          onSave: _saveTask,
          onToggleImportant: () =>
              setState(() => _task.isImportant = !_task.isImportant),
          onToggleCompleted: () =>
              setState(() => _task.isCompleted = !_task.isCompleted),
          onPickDeadline: _pickDeadline,
          onShowInfo: _showInfo,
          onShowSourceText: _showSourceTextDialog,
          onShowAiRawResponse: () => _showAiRawResponseDialog(resolvedAiRaw),
          hasSourceText: hasSourceText,
          hasAiRawResponse: hasAiRawResponse,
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
      courseName: _task.courseName,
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
    setState(() => _dueAt =
        DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _showInfo(String message) {
    showDialog<void>(
      context: context,
      builder: (_) => EditTaskInfoDialog(message: message),
    );
  }

  Future<void> _showAiRawResponseDialog(String? rawResponse) async {
    final display = _formatAiRawResponse(rawResponse);
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurfaceRaised : Colors.white,
          title: const Text('AI 原始返回'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: SelectableText(
                display,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ),
          ),
          actions: [
            AppButton(
              onPressed: () => Navigator.of(ctx).pop(),
              label: '关闭',
              variant: AppActionVariant.tertiary,
              size: AppActionSize.sm,
              expand: false,
            ),
          ],
        );
      },
    );
  }

  Future<void> _showSourceTextDialog() async {
    final source =
        (_task.sourceText == null || _task.sourceText!.trim().isEmpty)
            ? '暂无原文。'
            : _task.sourceText!;
    await showDialog<void>(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? AppColors.darkSurfaceRaised : Colors.white,
          title: const Text('原文'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: SelectableText(
                source,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ),
          ),
          actions: [
            AppButton(
              onPressed: () => Navigator.of(ctx).pop(),
              label: '关闭',
              variant: AppActionVariant.tertiary,
              size: AppActionSize.sm,
              expand: false,
            ),
          ],
        );
      },
    );
  }

  String _formatAiRawResponse(String? rawResponse) {
    if (rawResponse == null || rawResponse.trim().isEmpty) {
      return '暂无 AI 原始返回。';
    }
    try {
      final decoded = jsonDecode(rawResponse);
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(decoded);
    } catch (_) {
      return rawResponse;
    }
  }
}
