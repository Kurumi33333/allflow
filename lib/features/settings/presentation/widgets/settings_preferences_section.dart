import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_reminders_panel.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SettingsPreferencesSection extends StatelessWidget {
  const SettingsPreferencesSection({
    super.key,
    required this.isDark,
    required this.l10n,
    required this.state,
    required this.isSaving,
    required this.themeExpanded,
    required this.remindersExpanded,
    required this.remindersDescending,
    required this.reminders,
    required this.reminderInputController,
    required this.reminderFilterController,
    required this.onToggleTheme,
    required this.onToggleReminders,
    required this.onThemeModeSelected,
    required this.onDailySummaryEnabledChanged,
    required this.onReduceMotionChanged,
    required this.onReminderFilterChanged,
    required this.onToggleRemindersDescending,
    required this.onAddReminder,
    required this.onRemoveReminder,
    required this.onPickSummaryTime,
    required this.onResetReminders,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final SettingsState state;
  final bool isSaving;
  final bool themeExpanded;
  final bool remindersExpanded;
  final bool remindersDescending;
  final List<int> reminders;
  final TextEditingController reminderInputController;
  final TextEditingController reminderFilterController;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleReminders;
  final ValueChanged<ThemeMode> onThemeModeSelected;
  final ValueChanged<bool>? onDailySummaryEnabledChanged;
  final ValueChanged<bool>? onReduceMotionChanged;
  final ValueChanged<String> onReminderFilterChanged;
  final VoidCallback onToggleRemindersDescending;
  final Future<void> Function() onAddReminder;
  final ValueChanged<int> onRemoveReminder;
  final Future<void> Function() onPickSummaryTime;
  final Future<void> Function() onResetReminders;

  @override
  Widget build(BuildContext context) {
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;

    return AppCard(
      padding: EdgeInsets.zero,
      borderRadius: AppRadius.sm,
      showShadow: false,
      backgroundColor: isDark ? AppColors.darkSurfaceRaised : AppColors.card,
      child: Column(
        children: [
          SettingsExpandableTile(
            isDark: isDark,
            icon: AppIcons.palette_outlined,
            title: l10n.settingsAppTheme,
            subtitle: state.themeLabel,
            expanded: themeExpanded,
            onToggle: onToggleTheme,
            child: SettingsThemeSelector(
              isDark: isDark,
              l10n: l10n,
              selectedMode: state.themeMode,
              onModeSelected: onThemeModeSelected,
            ),
          ),
          Divider(height: 1, indent: 56, color: dividerColor),
          SettingsExpandableTile(
            isDark: isDark,
            icon: AppIcons.notifications_outlined,
            title: l10n.settingsDefaultReminders,
            subtitle: state.reminderSummary,
            expanded: remindersExpanded,
            onToggle: onToggleReminders,
            child: SettingsRemindersPanel(
              isDark: isDark,
              reminders: reminders,
              remindersDescending: remindersDescending,
              isSaving: isSaving,
              dailySummaryTimeLabel: state.dailySummaryTimeLabel,
              reminderInputController: reminderInputController,
              reminderFilterController: reminderFilterController,
              onReminderFilterChanged: onReminderFilterChanged,
              onToggleRemindersDescending: onToggleRemindersDescending,
              onAddReminder: onAddReminder,
              onRemoveReminder: onRemoveReminder,
              onPickSummaryTime: onPickSummaryTime,
              onResetReminders: onResetReminders,
            ),
          ),
          Divider(height: 1, indent: 56, color: dividerColor),
          SettingsSwitchRow(
            isDark: isDark,
            icon: AppIcons.motion_photos_off_outlined,
            title: '减少动态效果',
            subtitle: '低端机、列表过长或用户偏好时降低动画',
            value: state.reduceMotion,
            onChanged: onReduceMotionChanged,
          ),
          Divider(height: 1, indent: 56, color: dividerColor),
          SettingsSwitchRow(
            isDark: isDark,
            icon: AppIcons.summarize_outlined,
            title: l10n.settingsDailySummary,
            subtitle: state.dailySummaryTimeLabel,
            value: state.dailySummaryEnabled,
            onChanged: onDailySummaryEnabledChanged,
          ),
        ],
      ),
    );
  }
}

