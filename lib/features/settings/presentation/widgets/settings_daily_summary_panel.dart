import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SettingsDailySummaryPanel extends StatelessWidget {
  const SettingsDailySummaryPanel({
    super.key,
    required this.isDark,
    required this.enabled,
    required this.timeLabel,
    required this.onEnabledChanged,
    required this.onPickSummaryTime,
  });

  final bool isDark;
  final bool enabled;
  final String timeLabel;
  final ValueChanged<bool>? onEnabledChanged;
  final Future<void> Function() onPickSummaryTime;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SettingsSectionCard(
          isDark: isDark,
          children: [
            SettingsSwitchRow(
              isDark: isDark,
              icon: AppIcons.summarize_outlined,
              title: '启用每日摘要',
              value: enabled,
              onChanged: onEnabledChanged,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.blockGap),
        SettingsSectionCard(
          isDark: isDark,
          children: [
            SettingsActionRow(
              isDark: isDark,
              icon: AppIcons.schedule_outlined,
              title: '摘要时间',
              trailingValue: timeLabel,
              onTap: onPickSummaryTime,
              trailing: SettingsChevron(isDark: isDark),
              dense: true,
            ),
          ],
        ),
      ],
    );
  }
}
