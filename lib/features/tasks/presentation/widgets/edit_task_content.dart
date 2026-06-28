import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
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
    required this.onSave,
    required this.onToggleImportant,
    required this.onToggleCompleted,
    required this.onPickCategory,
    required this.onPickDeadline,
    required this.onPickReminders,
    required this.onShowSourceText,
    required this.onShowAiRawResponse,
    required this.hasSourceText,
    required this.hasAiRawResponse,
    this.showCompletedToggle = true,
    this.showCategoryPicker = true,
    this.scrollable = true,
  });

  final Task task;
  final bool isDark;
  final TextEditingController titleController;
  final DateTime dueAt;
  final List<int> reminderLeadMinutes;
  final VoidCallback onSave;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final ValueChanged<TaskCategory> onPickCategory;
  final VoidCallback onPickDeadline;
  final VoidCallback onPickReminders;
  final VoidCallback onShowSourceText;
  final VoidCallback onShowAiRawResponse;
  final bool hasSourceText;
  final bool hasAiRawResponse;
  final bool showCompletedToggle;
  final bool showCategoryPicker;
  final bool scrollable;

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
              onPickCategory: onPickCategory,
              showCompletedToggle: showCompletedToggle,
              showCategoryPicker: showCategoryPicker,
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.sectionGap),
      EditTaskScheduleSection(
        isDark: isDark,
        dueAt: dueAt,
        reminderLeadMinutes: reminderLeadMinutes,
        onPickDeadline: onPickDeadline,
        onPickReminders: onPickReminders,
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
    if (!scrollable) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      );
    }
    return ListView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppPageLayoutTokens.appBarHeaderActionContentInset(context),
        AppSpacing.pageHorizontal,
        AppSpacing.lg,
      ),
      children: children,
    );
  }
}
