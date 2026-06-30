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
  });

  final Task task;
  final bool isDark;
  final TextEditingController titleController;
  final DateTime dueAt;
  final List<int> reminderLeadMinutes;
  final TaskRecurrenceRule? recurrenceRule;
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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final children = <Widget>[
      EditTaskSectionCard(
        isDark: isDark,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.cardPadding,
          AppSpacing.cardPadding,
          AppSpacing.cardPadding,
          AppSpacing.sm,
        ),
        child: Column(
          children: [
            EditTaskTitleSection(
              isDark: isDark,
              titleController: titleController,
            ),
            EditTaskDivider(isDark: isDark),
            EditTaskPropertiesSection(
              isDark: isDark,
              task: task,
              onToggleImportant: onToggleImportant,
              onToggleCompleted: onToggleCompleted,
              showCompletedToggle: showCompletedToggle,
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.sectionGap),
      EditTaskScheduleSection(
        isDark: isDark,
        dueAt: dueAt,
        reminderLeadMinutes: reminderLeadMinutes,
        recurrenceRule: recurrenceRule,
        category: showCategoryPicker
            ? TaskCategoryPresets.categoryForTask(task)
            : null,
        onPickCategory: showCategoryPicker ? onPickCategory : null,
        onPickDeadline: onPickDeadline,
        onPickReminders: onPickReminders,
        onPickRecurrence: onPickRecurrence,
        showRecurrencePicker: showRecurrencePicker,
      ),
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
