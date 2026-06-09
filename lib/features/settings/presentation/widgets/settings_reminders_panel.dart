import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/settings_utils.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

class SettingsRemindersPanel extends StatelessWidget {
  const SettingsRemindersPanel({
    super.key,
    required this.isDark,
    required this.reminders,
    required this.isSaving,
    required this.onAddReminder,
    required this.onRemoveReminder,
    required this.onResetReminders,
  });

  final bool isDark;
  final List<int> reminders;
  final bool isSaving;
  final Future<void> Function(int minutes) onAddReminder;
  final ValueChanged<int> onRemoveReminder;
  final Future<void> Function() onResetReminders;

  @override
  Widget build(BuildContext context) {
    final sectionTitleColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final helperColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '系统兜底规则',
          style: AppTypography.captionBold.copyWith(color: sectionTitleColor),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '系统会始终保留兜底提醒，可按需开启额外提醒',
          style: AppTypography.meta.copyWith(color: helperColor),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final value in fallbackReminderLeadMinutes)
          _ReminderRuleRow(
            isDark: isDark,
            label: formatReminderLead(value),
          ),
        const SizedBox(height: AppSpacing.md),
        Text(
          '额外提醒',
          style: AppTypography.captionBold.copyWith(color: sectionTitleColor),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '系统会在到期时间不足时自动跳过过早提醒',
          style: AppTypography.meta.copyWith(color: helperColor),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final value in extraReminderLeadMinuteOptions)
          SettingsSwitchRow(
            isDark: isDark,
            icon: AppIcons.notifications_active_outlined,
            title: formatExtraReminderOptionLabel(value),
            value: reminders.contains(value),
            onChanged: isSaving
                ? null
                : (selected) {
                    if (selected) {
                      onAddReminder(value);
                    } else {
                      onRemoveReminder(value);
                    }
                  },
            dense: true,
          ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          onPressed: isSaving ? null : () => onResetReminders(),
          leading: Icon(AppIcons.restart_alt_outlined),
          label: '重置为兜底规则',
          variant: AppActionVariant.tertiary,
          size: AppActionSize.sm,
        ),
      ],
    );
  }
}

class _ReminderRuleRow extends StatelessWidget {
  const _ReminderRuleRow({
    required this.isDark,
    required this.label,
  });

  final bool isDark;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final metaColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textTertiary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            AppIcons.shield_outlined,
            color: metaColor,
            size: AppIconTokens.iconSizeSm,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMedium.copyWith(color: textColor),
            ),
          ),
          Text(
            '兜底',
            style: AppTypography.meta.copyWith(color: metaColor),
          ),
        ],
      ),
    );
  }
}
