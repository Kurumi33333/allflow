import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_reminders_panel.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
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
    required this.remindersDescending,
    required this.reminders,
    required this.reminderInputController,
    required this.reminderFilterController,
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
  final bool remindersDescending;
  final List<int> reminders;
  final TextEditingController reminderInputController;
  final TextEditingController reminderFilterController;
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
      borderRadius: AppRadius.pageOptionCard,
      showShadow: false,
      backgroundColor: isDark ? AppColors.darkSurfaceRaised : AppColors.card,
      child: Column(
        children: [
          SettingsActionRow(
            isDark: isDark,
            icon: AppIcons.palette_outlined,
            title: l10n.settingsAppTheme,
            trailingValue: _themeLabel(state.themeMode),
            onTap: () => _openDetail(
              context,
              title: l10n.settingsAppTheme,
              child: SettingsThemeSelector(
                isDark: isDark,
                l10n: l10n,
                selectedMode: state.themeMode,
                onModeSelected: onThemeModeSelected,
              ),
            ),
            trailing: SettingsChevron(isDark: isDark),
            dense: true,
          ),
          Divider(
            height: 1,
            indent: AppActionTokens.settingsDividerIndent,
            color: dividerColor,
          ),
          SettingsActionRow(
            isDark: isDark,
            icon: AppIcons.notifications_outlined,
            title: l10n.settingsDefaultReminders,
            trailingValue: _reminderCountLabel(state),
            onTap: () => _openDetail(
              context,
              title: l10n.settingsDefaultReminders,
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
            trailing: SettingsChevron(isDark: isDark),
            dense: true,
          ),
          Divider(
            height: 1,
            indent: AppActionTokens.settingsDividerIndent,
            color: dividerColor,
          ),
          SettingsSwitchRow(
            isDark: isDark,
            icon: AppIcons.motion_photos_off_outlined,
            title: l10n.settingsReduceMotion,
            value: state.reduceMotion,
            onChanged: onReduceMotionChanged,
            dense: true,
          ),
          Divider(
            height: 1,
            indent: AppActionTokens.settingsDividerIndent,
            color: dividerColor,
          ),
          SettingsSwitchRow(
            isDark: isDark,
            icon: AppIcons.summarize_outlined,
            title: l10n.settingsDailySummary,
            value: state.dailySummaryEnabled,
            onChanged: onDailySummaryEnabledChanged,
            dense: true,
          ),
        ],
      ),
    );
  }

  String _reminderCountLabel(SettingsState state) {
    return l10n.settingsReminderCount(state.reminderLeadMinutes.length);
  }

  String _themeLabel(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.system => l10n.settingsFollowSystem,
      ThemeMode.light => l10n.settingsThemeLight,
      ThemeMode.dark => l10n.settingsThemeDark,
    };
  }

  void _openDetail(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => SettingsDetailPage(
          isDark: isDark,
          title: title,
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            borderRadius: AppRadius.pageOptionCard,
            showShadow: false,
            backgroundColor:
                isDark ? AppColors.darkSurfaceRaised : AppColors.card,
            child: child,
          ),
        ),
      ),
    );
  }
}
