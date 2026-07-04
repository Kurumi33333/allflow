import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme_preset.dart';
import 'package:allflow/data/sync/sync_diagnostics.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_daily_summary_panel.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_notification_debug_panel.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_theme_selector.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_reminders_panel.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_sync_diagnostics_panel.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/services/notifications/notification_diagnostics.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:talker_flutter/talker_flutter.dart';

class SettingsPreferencesSection extends StatelessWidget {
  const SettingsPreferencesSection({
    super.key,
    required this.isDark,
    required this.l10n,
    required this.state,
    required this.isSaving,
    required this.onThemeModeSelected,
    required this.onThemePresetSelected,
    required this.onDailySummaryEnabledChanged,
    required this.onReduceMotionChanged,
    required this.onHighRefreshRateChanged,
    required this.onAddReminder,
    required this.onRemoveReminder,
    required this.onPickSummaryTime,
    required this.onResetReminders,
    required this.onSendDebugNotification,
    required this.onRequestExactAlarmPermission,
    this.loadNotificationDiagnostics,
    required this.onRetrySync,
    this.loadSyncDiagnostics,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final SettingsState state;
  final bool isSaving;
  final ValueChanged<ThemeMode> onThemeModeSelected;
  final ValueChanged<AppThemePreset> onThemePresetSelected;
  final ValueChanged<bool>? onDailySummaryEnabledChanged;
  final ValueChanged<bool>? onReduceMotionChanged;
  final ValueChanged<bool>? onHighRefreshRateChanged;
  final Future<void> Function(int minutes) onAddReminder;
  final ValueChanged<int> onRemoveReminder;
  final Future<void> Function() onPickSummaryTime;
  final Future<void> Function() onResetReminders;
  final Future<bool> Function() onSendDebugNotification;
  final Future<bool> Function() onRequestExactAlarmPermission;
  final Future<NotificationDiagnostics> Function()? loadNotificationDiagnostics;
  final Future<void> Function() onRetrySync;
  final Future<SyncDiagnostics> Function()? loadSyncDiagnostics;

  @override
  Widget build(BuildContext context) {
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;

    return SettingsSectionCard(
      isDark: isDark,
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
              l10n: l10n,
              onModeSelected: onThemeModeSelected,
              onPresetSelected: onThemePresetSelected,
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
            child: Consumer(
              builder: (context, ref, child) {
                final reminderState = ref.watch(settingsProvider);
                return SettingsRemindersPanel(
                  isDark: isDark,
                  reminders: reminderState.reminderLeadMinutes,
                  isSaving: isSaving,
                  onAddReminder: onAddReminder,
                  onRemoveReminder: onRemoveReminder,
                  onResetReminders: onResetReminders,
                );
              },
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
          icon: AppIcons.bug_report_outlined,
          title: '通知测试',
          trailingValue: '测试',
          onTap: () => _openDetail(
            context,
            title: '通知测试',
            child: SettingsNotificationDebugPanel(
              onSendDebugNotification: onSendDebugNotification,
              onRequestExactAlarmPermission: onRequestExactAlarmPermission,
              loadDiagnostics: loadNotificationDiagnostics,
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
          icon: AppIcons.restart_alt_outlined,
          title: '同步诊断',
          trailingValue: '诊断',
          onTap: () => _openDetail(
            context,
            title: '同步诊断',
            child: SettingsSyncDiagnosticsPanel(
              onRetrySync: onRetrySync,
              loadDiagnostics: loadSyncDiagnostics,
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
          icon: AppIcons.bug_report_outlined,
          title: '运行日志',
          trailingValue: '查看',
          onTap: () => Navigator.of(context).push(
            appSecondaryPageRoute(
              builder: (_) => TalkerScreen(
                talker: AppLog.talker,
                appBarTitle: '运行日志',
              ),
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
          icon: AppIcons.bolt_outlined,
          title: l10n.settingsHighRefreshRate,
          value: state.highRefreshRate,
          onChanged: onHighRefreshRateChanged,
          dense: true,
        ),
        Divider(
          height: 1,
          indent: AppActionTokens.settingsDividerIndent,
          color: dividerColor,
        ),
        SettingsActionRow(
          isDark: isDark,
          icon: AppIcons.summarize_outlined,
          title: l10n.settingsDailySummary,
          trailingValue:
              state.dailySummaryEnabled ? state.dailySummaryTimeLabel : '关闭',
          onTap: () => _openDetail(
            context,
            title: l10n.settingsDailySummary,
            wrapChild: false,
            child: Consumer(
              builder: (context, ref, child) {
                final summaryState = ref.watch(settingsProvider);
                return SettingsDailySummaryPanel(
                  isDark: isDark,
                  enabled: summaryState.dailySummaryEnabled,
                  timeLabel: summaryState.dailySummaryTimeLabel,
                  onEnabledChanged: onDailySummaryEnabledChanged,
                  onPickSummaryTime: onPickSummaryTime,
                );
              },
            ),
          ),
          trailing: SettingsChevron(isDark: isDark),
          dense: true,
        ),
      ],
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
    bool wrapChild = true,
  }) {
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => SettingsDetailPage(
          title: title,
          child: wrapChild
              ? AppCard(
                  padding: const EdgeInsets.all(AppSpacing.cardPadding),
                  borderRadius: AppRadius.pageOptionCard,
                  showShadow: false,
                  child: child,
                )
              : child,
        ),
      ),
    );
  }
}
