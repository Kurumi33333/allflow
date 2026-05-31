import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_notes_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_schedule_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_title_section.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/app_page_header.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskContent extends StatelessWidget {
  const EditTaskContent({
    super.key,
    required this.task,
    required this.isDark,
    required this.titleController,
    required this.dueAt,
    required this.onSave,
    required this.onToggleImportant,
    required this.onToggleCompleted,
    required this.onPickDeadline,
    required this.onShowInfo,
    required this.onShowSourceText,
    required this.onShowAiRawResponse,
    required this.hasSourceText,
    required this.hasAiRawResponse,
    this.onDelete,
  });

  final Task task;
  final bool isDark;
  final TextEditingController titleController;
  final DateTime dueAt;
  final VoidCallback onSave;
  final VoidCallback onToggleImportant;
  final VoidCallback onToggleCompleted;
  final VoidCallback onPickDeadline;
  final void Function(String message) onShowInfo;
  final VoidCallback onShowSourceText;
  final VoidCallback onShowAiRawResponse;
  final bool hasSourceText;
  final bool hasAiRawResponse;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        AppPageHeader(
          onBack: () => Navigator.of(context).maybePop(),
          title: l10n.editTaskTitle,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onDelete != null)
                AppIconButton(
                  icon: AppIcons.delete_outline,
                  tooltip: l10n.commonDelete,
                  variant: AppActionVariant.tertiary,
                  onPressed: onDelete,
                ),
              AppButton(
                onPressed: onSave,
                label: l10n.commonSave,
                variant: AppActionVariant.secondary,
                size: AppActionSize.sm,
                expand: false,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageHorizontal,
            ),
            children: [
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
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sectionGap),
              EditTaskScheduleSection(
                isDark: isDark,
                dueAt: dueAt,
                onPickDeadline: onPickDeadline,
                onShowInfo: onShowInfo,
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
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ],
    );
  }
}
