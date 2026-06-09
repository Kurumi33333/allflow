import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskScheduleSection extends StatelessWidget {
  const EditTaskScheduleSection({
    super.key,
    required this.isDark,
    required this.dueAt,
    required this.reminderLeadMinutes,
    required this.onPickDeadline,
    required this.onPickReminders,
  });

  final bool isDark;
  final DateTime dueAt;
  final List<int> reminderLeadMinutes;
  final VoidCallback onPickDeadline;
  final VoidCallback onPickReminders;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EditTaskSectionCard(
      isDark: isDark,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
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
        ],
      ),
    );
  }

  String _reminderSummary() {
    if (reminderLeadMinutes.isEmpty) return '未设置';
    return reminderLeadMinutes.map(formatReminderLead).join('、');
  }
}
