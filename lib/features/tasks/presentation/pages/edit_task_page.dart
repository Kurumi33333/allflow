import 'dart:async';

import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/ai_raw_response_dialog.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_content.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_reminder_picker.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class EditTaskPage extends ConsumerStatefulWidget {
  const EditTaskPage({
    super.key,
    this.task,
    this.initialDraft,
    this.aiRawResponse,
  }) : assert(task == null || initialDraft == null,
            'task 与 initialDraft 互斥：task 已入库，initialDraft 仅预填');

  /// 已入库任务，进入"编辑模式"。
  final Task? task;

  /// 仅用于预填字段的草稿，不视为已入库；点击保存才会 createTask。
  final Task? initialDraft;
  final String? aiRawResponse;

  @override
  ConsumerState<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends ConsumerState<EditTaskPage> {
  late Task _task;
  late final TextEditingController _titleController;
  DateTime _dueAt = DateTime.now().add(const Duration(days: 1));
  List<int> _reminderLeadMinutes = const [];

  @override
  void initState() {
    super.initState();
    final currentUserId = _resolveCurrentUserId();
    _task = widget.task ??
        widget.initialDraft ??
        Task(
          id: 'new_${DateTime.now().millisecondsSinceEpoch}',
          userId: currentUserId,
          title: '',
          dueAt: _dueAt,
        );
    _dueAt = _task.dueAt;
    _titleController = TextEditingController(text: _task.title);
    if (widget.task != null) {
      unawaited(_loadTaskReminders());
    }
  }

  String _resolveCurrentUserId() {
    try {
      return Supabase.instance.client.auth.currentUser?.id ?? 'local_user';
    } catch (_) {
      return 'local_user';
    }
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
    return AppLargeTitlePageScaffold(
      title: context.l10n.editTaskTitle,
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: '返回',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      actions: [
        if (widget.task != null)
          AppHeaderRoundIconAction(
            icon: AppIcons.delete_outline,
            tooltip: context.l10n.commonDelete,
            onPressed: _confirmDelete,
          ),
        AppHeaderRoundIconAction(
          icon: AppIcons.save_outlined,
          tooltip: context.l10n.commonSave,
          onPressed: _saveTask,
        ),
      ],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.sm,
            AppSpacing.pageHorizontal,
            AppSpacing.lg,
          ),
          sliver: SliverToBoxAdapter(
            child: EditTaskContent(
              task: _task,
              isDark: isDark,
              titleController: _titleController,
              dueAt: _dueAt,
              reminderLeadMinutes: _reminderLeadMinutes,
              onSave: _saveTask,
              onToggleImportant: () => setState(() =>
                  _task = _task.copyWith(isImportant: !_task.isImportant)),
              onToggleCompleted: () => setState(() {
                final nextCompleted = !_task.isCompleted;
                _task = _task.copyWith(
                  isCompleted: nextCompleted,
                  status:
                      nextCompleted ? TaskStatus.completed : TaskStatus.pending,
                  completedAt: nextCompleted ? DateTime.now() : null,
                );
              }),
              onPickDeadline: _pickDeadline,
              onPickReminders: _pickReminders,
              onShowSourceText: _showSourceTextDialog,
              onShowAiRawResponse: () =>
                  showAiRawResponseDialog(context, resolvedAiRaw),
              hasSourceText: hasSourceText,
              hasAiRawResponse: hasAiRawResponse,
              scrollable: false,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _saveTask() async {
    final updated = _task.copyWith(
      title: _titleController.text.trim(),
      dueAt: _dueAt,
      updatedAt: DateTime.now(),
    );
    final actions = ref.read(taskActionsProvider.notifier);
    if (widget.task == null) {
      await actions.createTask(
        updated,
        reminderLeadMinutes: _reminderLeadMinutes,
      );
    } else {
      await actions.updateTask(
        updated,
        reminderLeadMinutes: _reminderLeadMinutes,
      );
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
    setState(() {
      _dueAt =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
      _reminderLeadMinutes = schedulableTaskReminderLeadMinutes(
        dueAt: _dueAt,
        now: DateTime.now(),
        leadMinutes: _reminderLeadMinutes,
      );
    });
  }

  Future<void> _pickReminders() async {
    final selected = await showEditTaskReminderPicker(
      context: context,
      dueAt: _dueAt,
      initialLeadMinutes: _reminderLeadMinutes,
    );
    if (selected == null || !mounted) return;
    setState(() => _reminderLeadMinutes = selected);
  }

  Future<void> _loadTaskReminders() async {
    try {
      final reminders =
          await ref.read(reminderRepositoryProvider).getByTaskId(_task.id);
      final leadMinutes = reminders.map(
        (reminder) => _task.dueAt.difference(reminder.remindAt).inMinutes,
      );
      if (!mounted) return;
      setState(() {
        _reminderLeadMinutes = schedulableTaskReminderLeadMinutes(
          dueAt: _dueAt,
          now: DateTime.now(),
          leadMinutes: leadMinutes,
        );
      });
    } catch (_) {
      // Widget tests without a local database override should still render.
    }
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
          backgroundColor:
              isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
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

  Future<void> _confirmDelete() async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: context.l10n.editTaskDeleteTitle,
      message: context.l10n.editTaskDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await ref.read(taskActionsProvider.notifier).deleteTask(_task.id);
    if (mounted) Navigator.of(context).maybePop();
  }
}
