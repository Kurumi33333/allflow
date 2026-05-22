import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_actions.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_header.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_notes_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_schedule_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_source_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_title_section.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';

class EditTaskContent extends StatelessWidget {
  const EditTaskContent({
    super.key,
    required this.task,
    required this.isDark,
    required this.titleController,
    required this.courseController,
    required this.dueAt,
    required this.onSave,
    required this.onToggleImportant,
    required this.onToggleCompleted,
    required this.onPickDeadline,
    required this.onPickCourse,
    required this.onShowInfo,
  });

  final Task task;
  final bool isDark;
  final TextEditingController titleController;
  final TextEditingController courseController;
  final DateTime dueAt;
  final VoidCallback onSave;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final VoidCallback onPickDeadline;
  final VoidCallback onPickCourse;
  final void Function(String message) onShowInfo;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        EditTaskHeader(
          isDark: isDark,
          title: l10n.editTaskTitle,
          onSave: onSave,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
            children: [
              EditTaskTitleSection(
                isDark: isDark,
                task: task,
                titleController: titleController,
                courseController: courseController,
                onToggleImportant: onToggleImportant,
                onToggleCompleted: onToggleCompleted,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              EditTaskScheduleSection(
                isDark: isDark,
                task: task,
                dueAt: dueAt,
                onPickDeadline: onPickDeadline,
                onPickCourse: onPickCourse,
                onShowInfo: onShowInfo,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              EditTaskNotesSection(
                isDark: isDark,
                note: task.note,
                noNotesText: l10n.editTaskNoNotes,
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              EditTaskSourceSection(
                isDark: isDark,
                sourceText: task.sourceText,
                noSourceText: l10n.editTaskNoSourceText,
              ),
              const SizedBox(height: AppSpacing.xl),
              EditTaskActions(isDark: isDark, label: l10n.commonSave, onPressed: onSave),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }
}
