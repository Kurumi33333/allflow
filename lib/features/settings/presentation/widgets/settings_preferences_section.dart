import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_reminders_panel.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/core/theme/app_icons.dart';

class SettingsPreferencesSection extends StatelessWidget {
  const SettingsPreferencesSection({
    super.key,
    required this.isDark,
    required this.l10n,
    required this.state,
    required this.isSaving,
    required this.onThemeModeSelected,
    required this.onDailySummaryEnabledChanged,
    required this.onReduceMotionChanged,
    required this.onHighRefreshRateChanged,
    required this.onAddReminder,
    required this.onRemoveReminder,
    required this.onPickSummaryTime,
    required this.onResetReminders,
    required this.onSendDebugNotification,
  });

  final bool isDark;
  final AppLocalizations l10n;
  final SettingsState state;
  final bool isSaving;
  final ValueChanged<ThemeMode> onThemeModeSelected;
  final ValueChanged<bool>? onDailySummaryEnabledChanged;
  final ValueChanged<bool>? onReduceMotionChanged;
  final ValueChanged<bool>? onHighRefreshRateChanged;
  final Future<void> Function(int minutes) onAddReminder;
  final ValueChanged<int> onRemoveReminder;
  final Future<void> Function() onPickSummaryTime;
  final Future<void> Function() onResetReminders;
  final Future<bool> Function() onSendDebugNotification;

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
                l10n: l10n,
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
            trailingValue: 'Debug',
            onTap: () => _openDetail(
              context,
              title: '通知测试',
              child: SettingsNotificationDebugPanel(
                onSendDebugNotification: onSendDebugNotification,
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
        AppCard(
          padding: EdgeInsets.zero,
          borderRadius: AppRadius.pageOptionCard,
          showShadow: false,
          backgroundColor:
              isDark ? AppColors.darkSurfaceRaised : AppColors.card,
          child: SettingsSwitchRow(
            isDark: isDark,
            icon: AppIcons.summarize_outlined,
            title: '启用每日摘要',
            value: enabled,
            onChanged: onEnabledChanged,
            dense: true,
          ),
        ),
        const SizedBox(height: AppSpacing.blockGap),
        AppCard(
          padding: EdgeInsets.zero,
          borderRadius: AppRadius.pageOptionCard,
          showShadow: false,
          backgroundColor:
              isDark ? AppColors.darkSurfaceRaised : AppColors.card,
          child: SettingsActionRow(
            isDark: isDark,
            icon: AppIcons.schedule_outlined,
            title: '摘要时间',
            trailingValue: timeLabel,
            onTap: onPickSummaryTime,
            trailing: SettingsChevron(isDark: isDark),
            dense: true,
          ),
        ),
      ],
    );
  }
}

class SettingsNotificationDebugPanel extends StatefulWidget {
  const SettingsNotificationDebugPanel({
    super.key,
    required this.onSendDebugNotification,
  });

  final Future<bool> Function() onSendDebugNotification;

  @override
  State<SettingsNotificationDebugPanel> createState() =>
      _SettingsNotificationDebugPanelState();
}

class _SettingsNotificationDebugPanelState
    extends State<SettingsNotificationDebugPanel> {
  bool _isSending = false;

  Future<void> _send() async {
    if (_isSending) return;
    setState(() => _isSending = true);
    try {
      final sent = await widget.onSendDebugNotification();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(sent ? '测试通知已发送' : '通知权限未开启'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: '发送测试通知',
      loading: _isSending,
      onPressed: _isSending ? null : _send,
    );
  }
}
