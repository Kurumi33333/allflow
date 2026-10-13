import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/space_task_templates_provider.dart';
import 'package:allflow/features/tasks/domain/task_reminder_options.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_content.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_reminder_picker.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_template_name_dialog.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_template_picker_sheet.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/models/space_task_template.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/services/notifications/notification_scheduler.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_source_text_dialog.dart';
import 'package:allflow/shared/widgets/app_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';

enum _SharedTaskTemplateAction { apply, savePersonal, saveToSpace }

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
  String? _assigneeId;
  SharedTaskStatus _taskStatus = SharedTaskStatus.open;
  bool _isSaving = false;

  bool get _isEditing => widget.initialSharedTask != null;

  @override
  void initState() {
    super.initState();
    final sharedTask = widget.initialSharedTask;
    _assigneeId = sharedTask?.assigneeId;
    final existingStatus = sharedTask?.status ?? SharedTaskStatus.open;
    if (existingStatus == SharedTaskStatus.open && _assigneeId != null) {
      _taskStatus = SharedTaskStatus.inProgress;
    } else if (existingStatus == SharedTaskStatus.inProgress &&
        _assigneeId == null) {
      _taskStatus = SharedTaskStatus.open;
    } else {
      _taskStatus = existingStatus;
    }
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
    final l10n = context.l10n;
    final hasSourceText =
        _draft.sourceText != null && _draft.sourceText!.trim().isNotEmpty;
    final hasAiRawResponse =
        widget.aiRawResponse != null && widget.aiRawResponse!.trim().isNotEmpty;
    final members =
        (ref.watch(spaceMembersProvider(widget.space.id)).valueOrNull ??
                const <SpaceMember>[])
            .where((member) => member.status == SpaceMemberStatus.active)
            .toList(growable: false);
    return AppLargeTitlePageScaffold(
      title: _isEditing ? l10n.sharedTaskEditTitle : l10n.sharedTaskCreateTitle,
      leading: AppHeaderRoundIconAction(
        icon: AppIcons.arrow_back_ios_new,
        tooltip: '返回',
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      actions: [
        AppHeaderRoundMenuAction<_SharedTaskTemplateAction>(
          icon: AppIcons.auto_awesome,
          tooltip: context.l10n.spaceTaskTemplatesMenu,
          items: [
            AppHeaderRoundMenuActionItem(
              value: _SharedTaskTemplateAction.apply,
              label: context.l10n.spaceTaskTemplatesApply,
              icon: AppIcons.auto_awesome,
            ),
            AppHeaderRoundMenuActionItem(
              value: _SharedTaskTemplateAction.savePersonal,
              label: context.l10n.spaceTaskTemplatesSavePersonal,
              icon: AppIcons.save_outlined,
            ),
            AppHeaderRoundMenuActionItem(
              value: _SharedTaskTemplateAction.saveToSpace,
              label: context.l10n.spaceTaskTemplatesSaveToSpace,
              icon: AppIcons.save_outlined,
            ),
          ],
          onSelected: (action) {
            switch (action) {
              case _SharedTaskTemplateAction.apply:
                _chooseTemplate();
              case _SharedTaskTemplateAction.savePersonal:
                _saveAsTemplate(toSpace: false);
              case _SharedTaskTemplateAction.saveToSpace:
                _saveAsTemplate(toSpace: true);
            }
          },
        ),
        AppHeaderRoundIconAction(
          icon: AppIcons.save_outlined,
          tooltip: context.l10n.commonSave,
          onPressed: _isSaving ? null : _save,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EditTaskContent(
                  task: _draft,
                  isDark: isDark,
                  titleController: _titleController,
                  dueAt: _dueAt,
                  reminderLeadMinutes: _reminderLeadMinutes,
                  onSetDeadlineDay: _setDeadlineDay,
                  onSave: _save,
                  onToggleImportant: () => setState(
                    () => _draft =
                        _draft.copyWith(isImportant: !_draft.isImportant),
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
                const SizedBox(height: AppSpacing.xl),
                _buildResponsibilitySection(members),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _chooseTemplate() async {
    AppLog.fireAndReport(
      ref.read(syncSchedulerProvider).pullNow(),
      module: 'spaces',
      operation: 'refresh space task templates failed',
    );
    final selected = await showAppBottomSheet<SpaceTaskTemplate>(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final personal = ref.watch(spaceTaskTemplatesProvider);
          final shared = ref
                  .watch(sharedSpaceTaskTemplatesProvider(widget.space.id))
                  .valueOrNull ??
              const <SpaceTaskTemplate>[];
          final currentUserId = currentUserIdOrLocal();
          final activeMembers =
              ref.watch(spaceMembersProvider(widget.space.id)).valueOrNull ??
                  const <SpaceMember>[];
          final canManageSpaceTemplates =
              widget.space.ownerId == currentUserId ||
                  activeMembers.any(
                    (member) =>
                        member.userId == currentUserId &&
                        member.status == SpaceMemberStatus.active &&
                        member.role != SpaceMemberRole.member,
                  );
          return TaskTemplatePickerSheet(
            personalTemplates: [
              for (final template in personal)
                if (!template.isBuiltIn) template,
            ],
            builtInTemplates: [
              for (final template in personal)
                if (template.isBuiltIn) template,
            ],
            sharedTemplates: shared,
            showSharedSection: true,
            onCanDelete: (template) => template.isShared
                ? template.createdBy == currentUserId || canManageSpaceTemplates
                : !template.isBuiltIn,
            onDelete: (template) => _removeTemplate(ref, template),
          );
        },
      ),
    );
    if (selected == null || !mounted) return;
    final dueAt = selected.dueAtFrom(DateTime.now());
    setState(() {
      _titleController.text = selected.title;
      _dueAt = dueAt;
      _reminderLeadMinutes = schedulableTaskReminderLeadMinutes(
        dueAt: dueAt,
        now: DateTime.now(),
        leadMinutes: _reminderLeadMinutes,
      );
      _draft = _draft.copyWith(
        title: selected.title,
        note: selected.note,
        isImportant: selected.isImportant,
        dueAt: dueAt,
      );
    });
  }

  Future<void> _removeTemplate(
    WidgetRef ref,
    SpaceTaskTemplate template,
  ) async {
    try {
      if (template.isShared) {
        await ref.read(spaceTaskTemplateRepositoryProvider).remove(
              template: template,
              userId: currentUserIdOrLocal(),
            );
        AppLog.fireAndReport(
          ref.read(syncSchedulerProvider).syncNow(),
          module: 'spaces',
          operation: 'sync removed space task template failed',
        );
      } else {
        await ref
            .read(spaceTaskTemplatesProvider.notifier)
            .removeTemplate(template.id);
      }
    } catch (error) {
      if (mounted) showAppFeedbackSnackBar(context, error.toString());
    }
  }

  Future<void> _saveAsTemplate({required bool toSpace}) async {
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
      title: toSpace
          ? context.l10n.spaceTaskTemplatesSaveSpaceTitle
          : context.l10n.spaceTaskTemplatesSavePersonalTitle,
      initialName: title,
    );
    if (name == null || !mounted) return;
    try {
      if (toSpace) {
        await ref.read(spaceTaskTemplateRepositoryProvider).save(
              template: SpaceTaskTemplate(
                id: '',
                name: name,
                title: title,
                note: _draft.note ?? '',
                isImportant: _draft.isImportant,
                daysFromNow: _daysFromNow(_dueAt),
                hour: _dueAt.hour,
                minute: _dueAt.minute,
                spaceId: widget.space.id,
              ),
              userId: currentUserIdOrLocal(),
            );
        AppLog.fireAndReport(
          ref.read(syncSchedulerProvider).syncNow(),
          module: 'spaces',
          operation: 'sync space task template failed',
        );
      } else {
        await ref.read(spaceTaskTemplatesProvider.notifier).saveTemplate(
              name: name,
              title: title,
              note: _draft.note ?? '',
              isImportant: _draft.isImportant,
              dueAt: _dueAt,
            );
      }
      if (mounted) {
        showAppFeedbackSnackBar(
          context,
          toSpace
              ? context.l10n.spaceTaskTemplatesSavedSpace
              : context.l10n.spaceTaskTemplatesSavedPersonal,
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

  int _daysFromNow(DateTime dueAt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDate = DateTime(dueAt.year, dueAt.month, dueAt.day);
    return dueDate.difference(today).inDays.clamp(0, 3650).toInt();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      showAppFeedbackSnackBar(context, context.l10n.sharedTaskTitleRequired);
      return;
    }

    setState(() => _isSaving = true);
    try {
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
        assigneeId: _assigneeId,
        status: _taskStatus,
        updatedBy: _isEditing ? userId : existing?.updatedBy,
        pulledCount: existing?.pulledCount ?? 0,
        postedBy: existing?.postedBy ?? _publisherName(userId),
        createdAt: existing?.createdAt,
      );
      final saved = _isEditing
          ? await ref
              .read(sharedTasksProvider.notifier)
              .updateSharedTask(sharedTask)
          : await ref
              .read(sharedTasksProvider.notifier)
              .addSharedTask(sharedTask);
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
      if (mounted) Navigator.of(context).pop(true);
    } catch (error, stackTrace) {
      AppLog.error('shared-task', 'save shared task failed', error, stackTrace);
      if (mounted) {
        showAppFeedbackSnackBar(
          context,
          context.l10n.sharedTaskSaveFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildResponsibilitySection(List<SpaceMember> members) {
    final memberIds = members.map((member) => member.userId).toSet();
    final selectedAssignee = _assigneeId ?? '';
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '负责人和跟进状态',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        SegmentedButton<SharedTaskStatus>(
          segments: [
            const ButtonSegment(
              value: SharedTaskStatus.open,
              label: Text('待认领'),
            ),
            ButtonSegment(
              value: SharedTaskStatus.inProgress,
              label: Text('进行中'),
              enabled: _assigneeId != null,
            ),
            const ButtonSegment(
              value: SharedTaskStatus.completed,
              label: Text('已完成'),
            ),
          ],
          selected: {_taskStatus},
          onSelectionChanged: (selection) => setState(() {
            _taskStatus = selection.first;
            if (_taskStatus == SharedTaskStatus.open) _assigneeId = null;
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<String>(
          initialValue: selectedAssignee,
          decoration: const InputDecoration(labelText: '负责人'),
          items: [
            const DropdownMenuItem(value: '', child: Text('未分配')),
            if (_assigneeId != null && !memberIds.contains(_assigneeId))
              DropdownMenuItem(
                value: _assigneeId,
                child: const Text('已离开空间的成员'),
              ),
            for (final member in members)
              DropdownMenuItem(
                value: member.userId,
                child: Text(
                  member.displayName?.trim().isNotEmpty == true
                      ? member.displayName!.trim()
                      : '未命名成员',
                ),
              ),
          ],
          onChanged: (value) => setState(() {
            _assigneeId = value == null || value.isEmpty ? null : value;
            if (_assigneeId == null &&
                _taskStatus == SharedTaskStatus.inProgress) {
              _taskStatus = SharedTaskStatus.open;
            } else if (_assigneeId != null &&
                _taskStatus == SharedTaskStatus.open) {
              _taskStatus = SharedTaskStatus.inProgress;
            }
          }),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '负责人完成自己的待办后，空间任务会同步标记为已完成。',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
        ),
      ],
    );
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
    _setDueAt(
        DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _setDeadlineDay(DateTime day) {
    _setDueAt(
        DateTime(day.year, day.month, day.day, _dueAt.hour, _dueAt.minute));
  }

  void _setDueAt(DateTime dueAt) {
    setState(() {
      _dueAt = dueAt;
      _reminderLeadMinutes = schedulableTaskReminderLeadMinutes(
        dueAt: dueAt,
        now: DateTime.now(),
        leadMinutes: _reminderLeadMinutes,
      );
      _draft = _draft.copyWith(dueAt: dueAt);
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
