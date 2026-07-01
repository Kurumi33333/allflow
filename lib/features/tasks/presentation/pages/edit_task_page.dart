import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_category_picker_sheet.dart';
import 'package:allflow/features/tasks/presentation/widgets/ai_raw_response_dialog.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_content.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_reminder_picker.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_recurrence_picker.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_source_text_dialog.dart';
import 'package:allflow/shared/widgets/app_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  List<int> _reminderLeadMinutes = List<int>.from(fallbackReminderLeadMinutes);
  TaskRecurrenceRule? _recurrenceRule;
  bool _didEditReminders = false;

  @override
  void initState() {
    super.initState();
    final currentUserId = currentUserIdOrLocal();
    _task = widget.task ??
        widget.initialDraft ??
        Task(
          id: 'new_${DateTime.now().millisecondsSinceEpoch}',
          userId: currentUserId,
          title: '',
          dueAt: _dueAt,
        );
    _dueAt = _task.dueAt;
    _recurrenceRule = _task.recurrenceRule;
    _titleController = TextEditingController(text: _task.title);
    if (widget.task != null) {
      AppLog.fireAndReport(
        _loadTaskReminders(),
        module: 'task',
        operation: 'load task reminders failed',
      );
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
    final captureSource = ref.watch(
      captureDraftsProvider.select(
        (state) => (
          sourceText: state.sourceText,
          aiRawResponse: state.aiRawResponse,
        ),
      ),
    );
    final fallbackAiRaw = (captureSource.sourceText != null &&
            captureSource.sourceText == _task.sourceText)
        ? captureSource.aiRawResponse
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
              recurrenceRule: _recurrenceRule,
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
              onPickCategory: _pickCategory,
              onPickDeadline: _pickDeadline,
              onPickReminders: _pickReminders,
              onPickRecurrence: _pickRecurrence,
              onShowSourceText: _showSourceTextDialog,
              onShowAiRawResponse: () =>
                  showAiRawResponseDialog(context, resolvedAiRaw),
              hasSourceText: hasSourceText,
              hasAiRawResponse: hasAiRawResponse,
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
      recurrenceRule: _recurrenceRule,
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
      Navigator.of(context).pop(widget.initialDraft != null);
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
    final time = await showAppTimePicker(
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

  Future<void> _pickCategory(_) async {
    final selected = await showTaskCategoryPickerSheet(
      context: context,
      selected: TaskCategoryPresets.categoryForTask(_task),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _task = _task.copyWith(courseName: selected.name);
    });
  }

  Future<void> _pickReminders() async {
    final selected = await showEditTaskReminderPicker(
      context: context,
      dueAt: _dueAt,
      initialLeadMinutes: _reminderLeadMinutes,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _didEditReminders = true;
      _reminderLeadMinutes = normalizeRequiredTaskReminderLeadMinutes(
        selected,
      );
    });
  }

  Future<void> _pickRecurrence() async {
    final selected = await showEditTaskRecurrencePicker(
      context: context,
      initialRule: _recurrenceRule,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _recurrenceRule = selected.rule;
    });
  }

  Future<void> _loadTaskReminders() async {
    try {
      final reminders =
          await ref.read(reminderRepositoryProvider).getByTaskId(_task.id);
      final leadMinutes = reminders.map(
        (reminder) => _task.dueAt.difference(reminder.remindAt).inMinutes,
      );
      if (!mounted) return;
      if (_didEditReminders) return;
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
    await showAppSourceTextDialog(context, title: '原文', text: source);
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
