import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/space_task_templates_provider.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/features/tasks/data/personal_category_rule_store.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_category_picker_sheet.dart';
import 'package:allflow/features/tasks/presentation/widgets/ai_raw_response_dialog.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_content.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_reminder_picker.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_recurrence_picker.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_template_name_dialog.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_template_picker_sheet.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:allflow/models/space_task_template.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_source_text_dialog.dart';
import 'package:allflow/shared/widgets/app_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum _EditTaskTemplateAction { apply, savePersonal }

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
  late Task _originalTask;
  late final TextEditingController _titleController;
  final _unsavedChanges = ValueNotifier(false);
  DateTime _dueAt = DateTime.now().add(const Duration(days: 1));
  List<int> _reminderLeadMinutes = List<int>.from(fallbackReminderLeadMinutes);
  List<int> _originalReminderLeadMinutes =
      List<int>.from(fallbackReminderLeadMinutes);
  TaskRecurrenceRule? _recurrenceRule;
  bool _didEditReminders = false;
  bool _remindersLoaded = false;
  bool _allowPop = false;
  bool _isConfirmingDiscard = false;
  Future<void>? _remindersLoad;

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
    _originalTask = _task;
    _dueAt = _task.dueAt;
    _recurrenceRule = _task.recurrenceRule;
    _titleController = TextEditingController(text: _task.title);
    _titleController.addListener(_refreshUnsavedChanges);
    if (widget.task != null) {
      final remindersLoad = _loadTaskReminders();
      _remindersLoad = remindersLoad;
      AppLog.fireAndReport(
        remindersLoad,
        module: 'task',
        operation: 'load task reminders failed',
      );
    }
  }

  @override
  void dispose() {
    _titleController.removeListener(_refreshUnsavedChanges);
    _titleController.dispose();
    _unsavedChanges.dispose();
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
    final page = AppLargeTitlePageScaffold(
      title: context.l10n.editTaskTitle,
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: '返回',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      actions: [
        AppHeaderRoundMenuAction<_EditTaskTemplateAction>(
          icon: AppIcons.auto_awesome,
          tooltip: context.l10n.spaceTaskTemplatesMenu,
          items: [
            AppHeaderRoundMenuActionItem(
              value: _EditTaskTemplateAction.apply,
              label: context.l10n.spaceTaskTemplatesApply,
              icon: AppIcons.auto_awesome,
            ),
            AppHeaderRoundMenuActionItem(
              value: _EditTaskTemplateAction.savePersonal,
              label: context.l10n.spaceTaskTemplatesSavePersonal,
              icon: AppIcons.save_outlined,
            ),
          ],
          onSelected: (action) {
            switch (action) {
              case _EditTaskTemplateAction.apply:
                _chooseTemplate();
              case _EditTaskTemplateAction.savePersonal:
                _saveAsTemplate();
            }
          },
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
              onSetDeadlineDay: _setDeadlineDay,
              onSave: _saveTask,
              onToggleImportant: () => _updateEditorState(() =>
                  _task = _task.copyWith(isImportant: !_task.isImportant)),
              onToggleCompleted: () => _updateEditorState(() {
                final nextCompleted = !_task.isCompleted;
                _task = _task.copyWith(
                  isCompleted: nextCompleted,
                  status:
                      nextCompleted ? TaskStatus.completed : TaskStatus.pending,
                  completedAt: nextCompleted ? DateTime.now() : null,
                );
              }),
              onDelete: widget.task != null ? _confirmDelete : null,
              showTaskChecklist: true,
              onChecklistChanged: (items) => _updateEditorState(
                () => _task = _task.copyWith(checklistItems: items),
              ),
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
    return ValueListenableBuilder<bool>(
      valueListenable: _unsavedChanges,
      builder: (context, hasUnsavedChanges, child) => PopScope<Object?>(
        canPop: _allowPop || !hasUnsavedChanges,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _confirmDiscardChanges();
        },
        child: child!,
      ),
      child: page,
    );
  }

  Future<void> _saveTask() async {
    await _remindersLoad;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final reminderFailureMessage = context.l10n.taskReminderSchedulingFailed;
    void onReminderSchedulingFailed() {
      messenger.showSnackBar(
        SnackBar(content: Text(reminderFailureMessage)),
      );
    }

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
        onReminderSchedulingFailed: onReminderSchedulingFailed,
      );
    } else {
      await actions.updateTask(
        updated,
        reminderLeadMinutes:
            _remindersLoaded || _didEditReminders ? _reminderLeadMinutes : null,
        onReminderSchedulingFailed: onReminderSchedulingFailed,
      );
    }
    await _learnManualCategory(updated);
    if (mounted) {
      await _popEditor(result: widget.initialDraft != null);
    }
  }

  Future<void> _learnManualCategory(Task saved) async {
    final name = saved.courseName.trim();
    if (name == _originalTask.courseName.trim()) return;
    final store = ref.read(personalCategoryRuleStoreProvider);
    final category = TaskCategoryPresets.byName(name);
    if (name.isEmpty) {
      await store.remove(saved.title);
    } else if (category != null) {
      await store.record(saved.title, category.key);
    }
  }

  bool get _hasUnsavedChanges {
    final original = _originalTask;
    if (_titleController.text.trim() != original.title.trim() ||
        _dueAt != original.dueAt ||
        _task.courseId != original.courseId ||
        _task.courseName != original.courseName ||
        _task.isImportant != original.isImportant ||
        _task.isCompleted != original.isCompleted ||
        _task.status != original.status ||
        _task.completedAt != original.completedAt ||
        _task.note != original.note ||
        !_sameRecurrenceRule(_recurrenceRule, original.recurrenceRule) ||
        !_sameChecklistItems(_task.checklistItems, original.checklistItems)) {
      return true;
    }

    if (!_didEditReminders) return false;
    if (widget.task != null && !_remindersLoaded) return true;
    return !_sameReminderLeadMinutes(
      _reminderLeadMinutes,
      _originalReminderLeadMinutes,
    );
  }

  void _refreshUnsavedChanges() {
    if (!mounted) return;
    final hasChanges = _hasUnsavedChanges;
    if (_unsavedChanges.value != hasChanges) {
      _unsavedChanges.value = hasChanges;
    }
  }

  void _updateEditorState(VoidCallback update) {
    setState(update);
    _refreshUnsavedChanges();
  }

  Future<void> _confirmDiscardChanges() async {
    if (_isConfirmingDiscard || !mounted) return;
    _isConfirmingDiscard = true;
    final shouldDiscard = await showAppConfirmDialog(
      context: context,
      title: context.l10n.editTaskUnsavedChangesTitle,
      message: context.l10n.editTaskUnsavedChangesMessage,
      confirmLabel: context.l10n.editTaskDiscardChanges,
      cancelLabel: context.l10n.editTaskContinueEditing,
      destructive: true,
    );
    if (!mounted) return;
    _isConfirmingDiscard = false;
    if (shouldDiscard) await _popEditor();
  }

  Future<void> _popEditor({Object? result}) async {
    if (!mounted) return;
    setState(() => _allowPop = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop(result);
  }

  bool _sameRecurrenceRule(
    TaskRecurrenceRule? first,
    TaskRecurrenceRule? second,
  ) {
    if (first == null || second == null) return first == second;
    return first.type == second.type &&
        first.interval == second.interval &&
        first.unit == second.unit;
  }

  bool _sameChecklistItems(
    List<TaskChecklistItem> first,
    List<TaskChecklistItem> second,
  ) {
    if (first.length != second.length) return false;
    for (var index = 0; index < first.length; index++) {
      final a = first[index];
      final b = second[index];
      if (a.id != b.id ||
          a.title != b.title ||
          a.isCompleted != b.isCompleted) {
        return false;
      }
    }
    return true;
  }

  bool _sameReminderLeadMinutes(List<int> first, List<int> second) {
    if (first.length != second.length) return false;
    final sortedFirst = [...first]..sort();
    final sortedSecond = [...second]..sort();
    for (var index = 0; index < sortedFirst.length; index++) {
      if (sortedFirst[index] != sortedSecond[index]) return false;
    }
    return true;
  }

  Future<void> _chooseTemplate() async {
    final selected = await showAppBottomSheet<SpaceTaskTemplate>(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final templates = ref.watch(spaceTaskTemplatesProvider);
          return TaskTemplatePickerSheet(
            personalTemplates: [
              for (final template in templates)
                if (!template.isBuiltIn) template,
            ],
            builtInTemplates: [
              for (final template in templates)
                if (template.isBuiltIn) template,
            ],
            onCanDelete: (template) => !template.isBuiltIn,
            onDelete: (template) => ref
                .read(spaceTaskTemplatesProvider.notifier)
                .removeTemplate(template.id),
          );
        },
      ),
    );
    if (selected == null || !mounted) return;
    final dueAt = selected.dueAtFrom(DateTime.now());
    _updateEditorState(() {
      _titleController.text = selected.title;
      _dueAt = dueAt;
      _reminderLeadMinutes = schedulableTaskReminderLeadMinutes(
        dueAt: dueAt,
        now: DateTime.now(),
        leadMinutes: _reminderLeadMinutes,
      );
      _task = _task.copyWith(
        title: selected.title,
        note: selected.note,
        isImportant: selected.isImportant,
        dueAt: dueAt,
      );
    });
  }

  Future<void> _saveAsTemplate() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      showAppFeedbackSnackBar(
        context,
        context.l10n.spaceTaskTemplatesTitleRequired,
      );
      return;
    }
    final name = await showTaskTemplateNameDialog(
      context: context,
      title: context.l10n.spaceTaskTemplatesSavePersonalTitle,
      initialName: title,
    );
    if (name == null || !mounted) return;
    try {
      await ref.read(spaceTaskTemplatesProvider.notifier).saveTemplate(
            name: name,
            title: title,
            note: _task.note ?? '',
            isImportant: _task.isImportant,
            dueAt: _dueAt,
          );
      if (mounted) {
        showAppFeedbackSnackBar(
          context,
          context.l10n.spaceTaskTemplatesSavedPersonal,
        );
      }
    } catch (error) {
      if (mounted) {
        showAppFeedbackSnackBar(
          context,
          '${context.l10n.spaceTaskTemplatesSaveFailed}: $error',
        );
      }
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
    _setDueAt(
        DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _setDeadlineDay(DateTime day) {
    _setDueAt(
        DateTime(day.year, day.month, day.day, _dueAt.hour, _dueAt.minute));
  }

  void _setDueAt(DateTime dueAt) {
    _updateEditorState(() {
      _dueAt = dueAt;
      _reminderLeadMinutes = schedulableTaskReminderLeadMinutes(
        dueAt: dueAt,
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
    _updateEditorState(() {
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
    _updateEditorState(() {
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
    _updateEditorState(() {
      _recurrenceRule = selected.rule;
    });
  }

  Future<void> _loadTaskReminders() async {
    try {
      final reminders =
          await ref.read(reminderRepositoryProvider).getByTaskId(_task.id);
      _remindersLoaded = true;
      final leadMinutes = reminders.map(
        (reminder) => _task.dueAt.difference(reminder.remindAt).inMinutes,
      );
      _originalReminderLeadMinutes = schedulableTaskReminderLeadMinutes(
        dueAt: _originalTask.dueAt,
        now: DateTime.now(),
        leadMinutes: leadMinutes,
      );
      if (!mounted) return;
      if (_didEditReminders) {
        _refreshUnsavedChanges();
        return;
      }
      _updateEditorState(() {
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
    if (mounted) await _popEditor();
  }
}
