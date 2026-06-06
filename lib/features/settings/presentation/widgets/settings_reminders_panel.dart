import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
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
              style:
                  AppTypography.captionBold.copyWith(color: sectionTitleColor),
            ),
            const Spacer(),
            AppIconButton(
              onPressed: onToggleRemindersDescending,
              icon: remindersDescending ? AppIcons.south : AppIcons.north,
              tooltip: remindersDescending ? '升序' : '降序',
              size: AppActionSize.sm,
              variant: AppActionVariant.tertiary,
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
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md3, vertical: AppSpacing.md3),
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
            decoration: ShapeDecoration(
              color: isDark
                  ? AppColors.darkSurfaceSecondary
                  : AppColors.surfaceSecondary,
              shape: AppShapes.smoothRect(AppRadius.xs),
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
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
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
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md3, vertical: AppSpacing.md3),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppButton(
              onPressed: isSaving ? null : () => onAddReminder(),
              label: '添加',
              size: AppActionSize.sm,
              expand: false,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: AppButton(
                onPressed: isSaving ? null : () => onPickSummaryTime(),
                leading: Icon(AppIcons.schedule_outlined, size: 18),
                label: '摘要时间 $dailySummaryTimeLabel',
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton(
                onPressed: isSaving ? null : () => onResetReminders(),
                leading: Icon(AppIcons.restart_alt_outlined, size: 18),
                label: '重置提醒',
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
