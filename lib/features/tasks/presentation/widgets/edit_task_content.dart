import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_notes_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_schedule_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_title_section.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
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
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal,
            AppSpacing.sm,
            AppSpacing.pageHorizontal,
            AppSpacing.none,
          ),
          child: AppPageHeader(
            title: l10n.editTaskTitle,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
          child: Row(
            children: [
              AppHeaderRoundIconAction(
                icon: AppIcons.arrow_back_ios_new,
                tooltip: '返回',
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              const Spacer(),
              if (onDelete != null) ...[
                AppHeaderRoundIconAction(
                  icon: AppIcons.delete_outline,
                  tooltip: l10n.commonDelete,
                  onPressed: onDelete,
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              AppHeaderRoundIconAction(
                icon: AppIcons.save_outlined,
                tooltip: l10n.commonSave,
                onPressed: onSave,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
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
