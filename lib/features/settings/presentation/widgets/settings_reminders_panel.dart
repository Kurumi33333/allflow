import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SettingsRemindersPanel extends StatelessWidget {
  const SettingsRemindersPanel({
    super.key,
    required this.isDark,
    required this.reminders,
    required this.remindersDescending,
    required this.isSaving,
    required this.dailySummaryTimeLabel,
    required this.reminderInputController,
    required this.reminderFilterController,
    required this.onReminderFilterChanged,
    required this.onToggleRemindersDescending,
    required this.onAddReminder,
    required this.onRemoveReminder,
    required this.onPickSummaryTime,
    required this.onResetReminders,
  });

  final bool isDark;
  final List<int> reminders;
  final bool remindersDescending;
  final bool isSaving;
  final String dailySummaryTimeLabel;
  final TextEditingController reminderInputController;
  final TextEditingController reminderFilterController;
  final ValueChanged<String> onReminderFilterChanged;
  final VoidCallback onToggleRemindersDescending;
  final Future<void> Function() onAddReminder;
  final ValueChanged<int> onRemoveReminder;
  final Future<void> Function() onPickSummaryTime;
  final Future<void> Function() onResetReminders;

  @override
  Widget build(BuildContext context) {
    final query = reminderFilterController.text.trim().toLowerCase();
    final filtered = reminders.where((value) {
      final label = formatReminderLead(value).toLowerCase();
      return query.isEmpty ||
          label.contains(query) ||
          value.toString().contains(query);
    }).toList()
      ..sort((a, b) => remindersDescending ? b.compareTo(a) : a.compareTo(b));
    final sectionTitleColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '已有提醒',
              style: AppTypography.captionBold.copyWith(color: sectionTitleColor),
            ),
            const Spacer(),
            IconButton(
              tooltip: remindersDescending ? '升序' : '降序',
              onPressed: onToggleRemindersDescending,
              icon: Icon(
                remindersDescending ? AppIcons.south : AppIcons.north,
                size: 18,
              ),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: reminderFilterController,
                onChanged: onReminderFilterChanged,
                decoration: InputDecoration(
                  labelText: '筛选提醒',
                  prefixIcon: Icon(AppIcons.search_outlined, size: 18),
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (filtered.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurfaceSecondary
                  : AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Text(
              '没有匹配项',
              style: TextStyle(
                color: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
              ),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: filtered
                .map(
                  (value) => Chip(
                    label: Text(formatReminderLead(value)),
                    onDeleted: isSaving ? null : () => onRemoveReminder(value),
                    deleteIconColor: isDark
                        ? AppColors.darkTextTertiary
                        : AppColors.textTertiary,
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: AppSpacing.md),
        Text(
          '新增与摘要',
          style: AppTypography.captionBold.copyWith(color: sectionTitleColor),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: reminderInputController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '新增提醒(分钟)',
                  hintText: '例如 30',
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            ElevatedButton(
              onPressed: isSaving ? null : () => onAddReminder(),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: const Text('添加'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isSaving ? null : () => onPickSummaryTime(),
                icon: Icon(AppIcons.schedule_outlined, size: 18),
                label: Text('摘要时间 $dailySummaryTimeLabel'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isSaving ? null : () => onResetReminders(),
                icon: Icon(AppIcons.restart_alt_outlined, size: 18),
                label: const Text('重置提醒'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}






