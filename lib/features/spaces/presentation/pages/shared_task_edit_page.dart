import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_content.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_reminder_picker.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/notifications/notification_scheduler.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_source_text_dialog.dart';
import 'package:allflow/shared/widgets/app_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/auth/current_user.dart';

class SharedTaskEditPage extends ConsumerStatefulWidget {
  const SharedTaskEditPage({
    super.key,
    required this.space,
    this.initialDraft,
    this.initialSharedTask,
    this.aiRawResponse,
  });

  final Space space;
  final Task? initialDraft;
  final SharedTask? initialSharedTask;
  final String? aiRawResponse;

  @override
  ConsumerState<SharedTaskEditPage> createState() => _SharedTaskEditPageState();
}

class _SharedTaskEditPageState extends ConsumerState<SharedTaskEditPage> {
  late Task _draft;
  late final TextEditingController _titleController;
  DateTime _dueAt = DateTime.now().add(const Duration(days: 1));
  List<int> _reminderLeadMinutes = List<int>.from(fallbackReminderLeadMinutes);

  bool get _isEditing => widget.initialSharedTask != null;

  @override
  void initState() {
    super.initState();
    final sharedTask = widget.initialSharedTask;
    _draft = sharedTask != null
        ? Task(
            id: sharedTask.id,
            userId: sharedTask.createdBy,
            title: sharedTask.title,
            dueAt: sharedTask.dueAt,
            courseName: sharedTask.spaceName,
            isImportant: sharedTask.isImportant,
            note: sharedTask.note,
            sourceText: sharedTask.sourceText,
            spaceId: sharedTask.spaceId,
            createdAt: sharedTask.createdAt,
            updatedAt: sharedTask.updatedAt,
          )
        : widget.initialDraft ??
            Task(
              id: 'new_shared_${DateTime.now().millisecondsSinceEpoch}',
              userId: currentUserIdOrLocal(),
              title: '',
              dueAt: _dueAt,
              courseName: widget.space.name,
              spaceId: widget.space.id,
            );
    _dueAt = _draft.dueAt;
    _titleController = TextEditingController(text: _draft.title);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasSourceText =
        _draft.sourceText != null && _draft.sourceText!.trim().isNotEmpty;
    final hasAiRawResponse =
        widget.aiRawResponse != null && widget.aiRawResponse!.trim().isNotEmpty;
    return AppLargeTitlePageScaffold(
      title: _isEditing
          ? context.l10n.sharedTaskEditTitle
          : context.l10n.sharedTaskCreateTitle,
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: '返回',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      actions: [
        AppHeaderRoundIconAction(
          icon: AppIcons.save_outlined,
          tooltip: context.l10n.commonSave,
          onPressed: _save,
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
              task: _draft,
              isDark: isDark,
              titleController: _titleController,
              dueAt: _dueAt,
              reminderLeadMinutes: _reminderLeadMinutes,
              onSave: _save,
              onToggleImportant: () => setState(
                () =>
                    _draft = _draft.copyWith(isImportant: !_draft.isImportant),
              ),
              onToggleCompleted: () {},
              onPickCategory: (_) {},
              onPickDeadline: _pickDeadline,
              onPickReminders: _pickReminders,
              recurrenceRule: null,
              onPickRecurrence: () {},
              onShowSourceText: _showSourceTextDialog,
              onShowAiRawResponse: _showAiRawResponseDialog,
              hasSourceText: hasSourceText,
              hasAiRawResponse: hasAiRawResponse,
              showCompletedToggle: false,
              showCategoryPicker: false,
              showRecurrencePicker: false,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;
    final userId = currentUserIdOrLocal();
    final existing = widget.initialSharedTask;
    final sharedTask = SharedTask(
      id: existing?.id ?? '',
      title: title,
      spaceId: widget.space.id,
      spaceName: widget.space.name,
      dueAt: _dueAt,
      isImportant: _draft.isImportant,
      note: _draft.note,
      sourceText: _draft.sourceText,
      sourceVisible: existing?.sourceVisible ?? true,
      createdBy: existing?.createdBy ?? userId,
      updatedBy: _isEditing ? userId : existing?.updatedBy,
      pulledCount: existing?.pulledCount ?? 0,
      postedBy: existing?.postedBy ?? _publisherName(userId),
      createdAt: existing?.createdAt,
    );
    SharedTask saved;
    if (_isEditing) {
      saved = await ref
          .read(sharedTasksProvider.notifier)
          .updateSharedTask(sharedTask);
    } else {
      saved = await ref
          .read(sharedTasksProvider.notifier)
          .addSharedTask(sharedTask);
    }
    final reminderTask = Task(
      id: saved.id,
      userId: userId,
      title: saved.title,
      dueAt: saved.dueAt,
    );
    final effectiveLeadMinutes = schedulableTaskReminderLeadMinutes(
      dueAt: saved.dueAt,
      now: DateTime.now(),
      leadMinutes: _reminderLeadMinutes,
    );
    AppLog.fireAndReport(
      _syncRemindersForSavedTask(reminderTask, effectiveLeadMinutes),
      module: 'shared-task',
      operation: 'sync saved shared task reminders failed',
    );
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _syncRemindersForSavedTask(
    Task task,
    Iterable<int> leadMinutes,
  ) async {
    try {
      await ref.read(reminderRepositoryProvider).replaceForTask(
            task: task,
            leadMinutes: leadMinutes,
          );
      await NotificationScheduler.instance.rebuildForTask(
        task,
        leadMinutes: leadMinutes,
      );
    } catch (_) {
      // Shared task save already succeeded; notification setup must not block return.
    }
  }

  Future<void> _pickDeadline() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dueAt,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showAppTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueAt),
    );
    if (time == null) return;
    setState(() {
      _dueAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _reminderLeadMinutes = schedulableTaskReminderLeadMinutes(
        dueAt: _dueAt,
        now: DateTime.now(),
        leadMinutes: _reminderLeadMinutes,
      );
      _draft = _draft.copyWith(dueAt: _dueAt);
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
      _reminderLeadMinutes = normalizeRequiredTaskReminderLeadMinutes(selected);
    });
  }

  String _publisherName(String fallbackUserId) {
    final name = ref.read(settingsProvider).displayName.trim();
    return name.isEmpty ? fallbackUserId : name;
  }

  Future<void> _showSourceTextDialog() async {
    await showAppSourceTextDialog(
      context,
      title: '原文',
      text: _draft.sourceText ?? '暂无原文。',
    );
  }

  Future<void> _showAiRawResponseDialog() async {
    await showAppSourceTextDialog(
      context,
      title: '识别结果',
      text: widget.aiRawResponse ?? '暂无识别结果。',
    );
  }
}
