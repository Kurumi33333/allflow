import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_notes_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_schedule_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_title_section.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_checklist_section.dart';
import 'package:flutter/material.dart';

class EditTaskContent extends StatelessWidget {
  const EditTaskContent({
    super.key,
    required this.task,
    required this.isDark,
    required this.titleController,
    required this.dueAt,
    required this.reminderLeadMinutes,
    required this.recurrenceRule,
    required this.onSetDeadlineDay,
    required this.onSave,
    required this.onToggleImportant,
    required this.onToggleCompleted,
    required this.onPickCategory,
    required this.onPickDeadline,
    required this.onPickReminders,
    required this.onPickRecurrence,
    required this.onShowSourceText,
    required this.onShowAiRawResponse,
    required this.hasSourceText,
    required this.hasAiRawResponse,
    this.showCompletedToggle = true,
    this.showCategoryPicker = true,
    this.showRecurrencePicker = true,
    this.showTaskChecklist = false,
    this.onChecklistChanged,
  }) : assert(!showTaskChecklist || onChecklistChanged != null);

  final Task task;
  final bool isDark;
  final TextEditingController titleController;
  final DateTime dueAt;
  final List<int> reminderLeadMinutes;
  final TaskRecurrenceRule? recurrenceRule;
  final ValueChanged<DateTime> onSetDeadlineDay;
  final VoidCallback onSave;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final ValueChanged<TaskCategory> onPickCategory;
  final VoidCallback onPickDeadline;
  final VoidCallback onPickReminders;
  final VoidCallback onPickRecurrence;
  final VoidCallback onShowSourceText;
  final VoidCallback onShowAiRawResponse;
  final bool hasSourceText;
  final bool hasAiRawResponse;
  final bool showCompletedToggle;
  final bool showCategoryPicker;
  final bool showRecurrencePicker;
  final bool showTaskChecklist;
  final ValueChanged<List<TaskChecklistItem>>? onChecklistChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPadding,
        ),
        child: EditTaskTitleSection(
          isDark: isDark,
          titleController: titleController,
        ),
      ),
      const SizedBox(height: AppSpacing.blockGap),
      EditTaskSectionCard(
        isDark: isDark,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            EditTaskScheduleSection(
              isDark: isDark,
              dueAt: dueAt,
              isCompleted: task.isCompleted,
              reminderLeadMinutes: reminderLeadMinutes,
              recurrenceRule: recurrenceRule,
              onSetDeadlineDay: onSetDeadlineDay,
              category: showCategoryPicker
                  ? TaskCategoryPresets.categoryForTask(task)
                  : null,
              onPickCategory: showCategoryPicker ? onPickCategory : null,
              onPickDeadline: onPickDeadline,
              onPickReminders: onPickReminders,
              onPickRecurrence: onPickRecurrence,
              showRecurrencePicker: showRecurrencePicker,
            ),
            EditTaskDivider(isDark: isDark),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.cardPadding,
              ),
              child: EditTaskPropertiesSection(
                isDark: isDark,
                task: task,
                onToggleImportant: onToggleImportant,
                onToggleCompleted: onToggleCompleted,
                showCompletedToggle: showCompletedToggle,
              ),
            ),
          ],
        ),
      ),
      if (showTaskChecklist) ...[
        const SizedBox(height: AppSpacing.sectionGap),
        TaskChecklistSection(
          items: task.checklistItems,
          onChanged: onChecklistChanged!,
        ),
      ],
      const SizedBox(height: AppSpacing.sectionGap),
      EditTaskNotesSection(
        isDark: isDark,
        note: task.note,
        noNotesText: l10n.editTaskNoNotes,
        onShowSourceText: onShowSourceText,
        onShowAiRawResponse: onShowAiRawResponse,
        showSourceTextAction: hasSourceText,
        showAiRawAction: hasAiRawResponse,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}
