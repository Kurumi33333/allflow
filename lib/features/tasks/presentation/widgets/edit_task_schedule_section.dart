import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskScheduleSection extends StatelessWidget {
  const EditTaskScheduleSection({
    super.key,
    required this.isDark,
    required this.dueAt,
    required this.reminderLeadMinutes,
    required this.recurrenceRule,
    this.category,
    this.onPickCategory,
    required this.onPickDeadline,
    required this.onPickReminders,
    required this.onPickRecurrence,
    this.showRecurrencePicker = true,
  });

  final bool isDark;
  final DateTime dueAt;
  final List<int> reminderLeadMinutes;
  final TaskRecurrenceRule? recurrenceRule;
  final TaskCategory? category;
  final ValueChanged<TaskCategory>? onPickCategory;
  final VoidCallback onPickDeadline;
  final VoidCallback onPickReminders;
  final VoidCallback onPickRecurrence;
  final bool showRecurrencePicker;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EditTaskSectionCard(
      isDark: isDark,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          if (category case final category?) ...[
            EditTaskRow(
              isDark: isDark,
              icon: AppTaskCategoryTokens.icon(category.key),
              label: '任务分类',
              value: category.name,
              onTap: () => onPickCategory?.call(category),
            ),
            EditTaskDivider(isDark: isDark),
          ],
          EditTaskRow(
            isDark: isDark,
            icon: AppIcons.calendar_today_outlined,
            label: l10n.editTaskDeadline,
            value: formatTaskSubtitle(dueAt),
            onTap: onPickDeadline,
          ),
          EditTaskDivider(isDark: isDark),
          EditTaskRow(
            isDark: isDark,
            icon: AppIcons.notifications_outlined,
            label: l10n.editTaskReminders,
            value: _reminderSummary(),
            onTap: onPickReminders,
          ),
          if (showRecurrencePicker) ...[
            EditTaskDivider(isDark: isDark),
            EditTaskRow(
              isDark: isDark,
              icon: AppIcons.restart_alt_outlined,
              label: '重复',
              value: recurrenceRule?.label ?? '不重复',
              onTap: onPickRecurrence,
            ),
          ],
        ],
      ),
    );
  }

  String _reminderSummary() {
    if (reminderLeadMinutes.isEmpty) return '未设置';
    return reminderLeadMinutes.map(formatReminderLead).join('、');
  }
}
