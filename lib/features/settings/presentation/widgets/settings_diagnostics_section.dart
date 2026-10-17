import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/data/sync/sync_diagnostics.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_interactive_sections.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_notification_debug_panel.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_sync_diagnostics_panel.dart';
import 'package:allflow/services/notifications/notification_diagnostics.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:flutter/material.dart';
import 'package:talker_flutter/talker_flutter.dart';

class SettingsDiagnosticsSection extends StatelessWidget {
  const SettingsDiagnosticsSection({
    super.key,
    required this.isDark,
    required this.onSendDebugNotification,
    required this.onRequestExactAlarmPermission,
    this.loadNotificationDiagnostics,
    required this.onRetrySync,
    this.loadSyncDiagnostics,
  });

  final bool isDark;
  final Future<NotificationTestResult> Function() onSendDebugNotification;
  final Future<bool> Function() onRequestExactAlarmPermission;
  final Future<NotificationDiagnostics> Function()? loadNotificationDiagnostics;
  final Future<void> Function() onRetrySync;
  final Future<SyncDiagnostics> Function()? loadSyncDiagnostics;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;

    return SettingsSectionCard(
      isDark: isDark,
      children: [
        SettingsActionRow(
          isDark: isDark,
          icon: AppIcons.notifications_active_outlined,
          badgeColor: SettingsIconBadge.red,
          title: l10n.settingsDiagnosticsNotificationTest,
          trailingValue: l10n.settingsDiagnosticsTest,
          onTap: () => openSettingsDetail(
            context,
            title: l10n.settingsDiagnosticsNotificationTest,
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
          badgeColor: SettingsIconBadge.teal,
          title: l10n.settingsDiagnosticsSync,
          trailingValue: l10n.settingsDiagnosticsDiagnose,
          onTap: () => openSettingsDetail(
            context,
            title: l10n.settingsDiagnosticsSync,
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
          icon: AppIcons.notes_outlined,
          badgeColor: SettingsIconBadge.gray,
          title: l10n.settingsDiagnosticsRunLog,
          trailingValue: l10n.settingsDiagnosticsView,
          onTap: () => Navigator.of(context).push(
            appSecondaryPageRoute(
              builder: (_) => TalkerScreen(
                talker: AppLog.talker,
                appBarTitle: l10n.settingsDiagnosticsRunLog,
              ),
            ),
          ),
          trailing: SettingsChevron(isDark: isDark),
          dense: true,
        ),
      ],
    );
  }
}
