import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/settings/presentation/providers/notification_diagnostics_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_diagnostics_widgets.dart';
import 'package:allflow/services/notifications/notification_diagnostics.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsNotificationDebugPanel extends ConsumerStatefulWidget {
  const SettingsNotificationDebugPanel({
    super.key,
    required this.onSendDebugNotification,
    required this.onRequestExactAlarmPermission,
    this.loadDiagnostics,
  });

  final Future<NotificationTestResult> Function() onSendDebugNotification;
  final Future<bool> Function() onRequestExactAlarmPermission;
  final Future<NotificationDiagnostics> Function()? loadDiagnostics;

  @override
  ConsumerState<SettingsNotificationDebugPanel> createState() =>
      _SettingsNotificationDebugPanelState();
}

class _SettingsNotificationDebugPanelState
    extends ConsumerState<SettingsNotificationDebugPanel>
    with WidgetsBindingObserver {
  bool _isSending = false;
  bool _isRequestingExactAlarm = false;
  Future<NotificationDiagnostics>? _injectedDiagnosticsFuture;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final loader = widget.loadDiagnostics;
    if (loader != null) _injectedDiagnosticsFuture = loader();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _refreshDiagnostics();
  }

  void _refreshDiagnostics() {
    if (!mounted) return;
    final loader = widget.loadDiagnostics;
    if (loader != null) {
      final future = loader();
      setState(() {
        _injectedDiagnosticsFuture = future;
      });
    } else {
      ref.invalidate(notificationDiagnosticsProvider);
    }
  }

  Future<void> _send() async {
    if (_isSending) return;
    setState(() => _isSending = true);
    try {
      final result = await widget.onSendDebugNotification();
      if (!mounted) return;
      final l10n = context.l10n;
      final message = switch (result) {
        NotificationTestResult.submitted =>
          l10n.settingsDiagnosticsTestNotificationSubmitted,
        NotificationTestResult.permissionDenied =>
          l10n.settingsDiagnosticsNotificationPermissionDenied,
        NotificationTestResult.serviceUnavailable =>
          l10n.settingsDiagnosticsNotificationServiceUnavailable,
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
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

  Future<void> _requestExactAlarmPermission() async {
    if (_isRequestingExactAlarm) return;
    setState(() => _isRequestingExactAlarm = true);
    try {
      final granted = await widget.onRequestExactAlarmPermission();
      if (!mounted) return;
      final l10n = context.l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            granted
                ? l10n.settingsDiagnosticsExactAlarmEnabled
                : l10n.settingsDiagnosticsExactAlarmNotGranted,
          ),
        ),
      );
      _refreshDiagnostics();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isRequestingExactAlarm = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final diagnosticsFuture = widget.loadDiagnostics == null
        ? ref.watch(notificationDiagnosticsProvider.future)
        : _injectedDiagnosticsFuture!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: l10n.settingsDiagnosticsSendTestNotification,
          loading: _isSending,
          onPressed: _isSending ? null : _send,
        ),
        const SizedBox(height: AppSpacing.md),
        FutureBuilder<NotificationDiagnostics>(
          future: diagnosticsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SettingsDiagnosticsLoading();
            }
            final data = snapshot.data;
            if (snapshot.hasError || data == null) {
              return SettingsDiagnosticsError(
                message: snapshot.error?.toString() ??
                    l10n.settingsDiagnosticsNotificationReadFailed,
                onRefresh: _refreshDiagnostics,
              );
            }
            return _DiagnosticsSummary(
              diagnostics: data,
              onRefresh: _refreshDiagnostics,
              isRequestingExactAlarm: _isRequestingExactAlarm,
              onRequestExactAlarmPermission: _requestExactAlarmPermission,
            );
          },
        ),
      ],
    );
  }
}

class _DiagnosticsSummary extends StatelessWidget {
  const _DiagnosticsSummary({
    required this.diagnostics,
    required this.onRefresh,
    required this.isRequestingExactAlarm,
    required this.onRequestExactAlarmPermission,
  });

  final NotificationDiagnostics diagnostics;
  final VoidCallback onRefresh;
  final bool isRequestingExactAlarm;
  final VoidCallback onRequestExactAlarmPermission;

  @override
  Widget build(BuildContext context) {
    final nextReminderAt = diagnostics.nextReminderAt;
    final lastActionAt = diagnostics.lastActionAt;
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.borderSubtle;
    final headingColor =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    SettingsDiagnosticsRow row({
      required String label,
      required String value,
      required bool healthy,
      bool expandedValue = false,
    }) {
      return SettingsDiagnosticsRow(
        label: label,
        value: value,
        healthy: healthy,
        grouped: true,
        expandedValue: expandedValue,
      );
    }

    Widget group({
      required String title,
      required List<Widget> rows,
      bool first = false,
    }) {
      return Padding(
        padding: EdgeInsets.only(top: first ? 0 : AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.cardPadding,
                0,
                AppSpacing.cardPadding,
                AppSpacing.xs,
              ),
              child: Text(
                title,
                style: AppTypography.labelBold.copyWith(color: headingColor),
              ),
            ),
            for (var index = 0; index < rows.length; index++) ...[
              if (index > 0)
                Divider(
                  height: 1,
                  indent: AppSpacing.cardPadding,
                  color: dividerColor,
                ),
              rows[index],
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        group(
          title: l10n.settingsDiagnosticsSystemCapabilities,
          first: true,
          rows: [
            row(
              label: l10n.settingsDiagnosticsNotificationPermission,
              value: diagnostics.notificationsEnabled
                  ? l10n.settingsDiagnosticsEnabled
                  : l10n.settingsDiagnosticsDisabled,
              healthy: diagnostics.notificationsEnabled,
            ),
            row(
              label: l10n.settingsDiagnosticsScheduleMode,
              value: diagnostics.exactAlarmReady
                  ? _localizedScheduleMode(
                      context, diagnostics.scheduleModeLabel)
                  : context.l10n.notificationScheduleModeUnavailable,
              healthy: diagnostics.exactAlarmReady,
            ),
            row(
              label: l10n.settingsDiagnosticsExactAlarmPermission,
              value: diagnostics.exactAlarmPermissionGranted
                  ? l10n.settingsDiagnosticsGranted
                  : l10n.settingsDiagnosticsNotGranted,
              healthy: diagnostics.exactAlarmReady,
            ),
            row(
              label: l10n.settingsDiagnosticsDeliveryTiming,
              value: diagnostics.exactAlarmReady
                  ? l10n.settingsDiagnosticsReady
                  : l10n.settingsDiagnosticsNotGuaranteedTimely,
              healthy: diagnostics.exactAlarmReady,
            ),
          ],
        ),
        if (!diagnostics.exactAlarmPermissionGranted) ...[
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: l10n.settingsDiagnosticsEnableExactAlarm,
            variant: AppActionVariant.secondary,
            size: AppActionSize.md,
            loading: isRequestingExactAlarm,
            onPressed:
                isRequestingExactAlarm ? null : onRequestExactAlarmPermission,
          ),
        ],
        group(
          title: l10n.settingsDiagnosticsReminderQueue,
          rows: [
            row(
              label: l10n.settingsDiagnosticsSystemPending,
              value: l10n.settingsDiagnosticsItemCount(
                diagnostics.systemPendingCount,
              ),
              healthy: diagnostics.systemPendingCount > 0 ||
                  diagnostics.localFutureReminderCount == 0,
            ),
            row(
              label: l10n.settingsDiagnosticsFutureLocalReminders,
              value: l10n.settingsDiagnosticsItemCount(
                diagnostics.localFutureReminderCount,
              ),
              healthy: true,
            ),
            row(
              label: l10n.settingsDiagnosticsNextReminder,
              value: nextReminderAt == null
                  ? l10n.settingsDiagnosticsNoValue
                  : formatSettingsDiagnosticsTime(context, nextReminderAt),
              healthy: true,
            ),
            row(
              label: l10n.settingsDiagnosticsNextNotificationId,
              value: diagnostics.nextNotificationId?.toString() ??
                  l10n.settingsDiagnosticsNoValue,
              healthy: true,
            ),
          ],
        ),
        group(
          title: l10n.settingsDiagnosticsDeviceAndRecentActions,
          rows: [
            row(
              label: l10n.settingsDiagnosticsBackgroundRestrictions,
              value: l10n.settingsDiagnosticsCheckManually,
              healthy: true,
            ),
            row(
              label: l10n.settingsDiagnosticsMostRecentAction,
              value:
                  diagnostics.lastActionId ?? l10n.settingsDiagnosticsNoValue,
              healthy: diagnostics.lastActionError == null,
            ),
            row(
              label: l10n.settingsDiagnosticsActionResult,
              value: _localizedActionOutcome(
                  context, diagnostics.lastActionOutcome),
              healthy: diagnostics.lastActionError == null,
            ),
            row(
              label: l10n.settingsDiagnosticsActionTask,
              value: diagnostics.lastActionTaskId ??
                  l10n.settingsDiagnosticsNoValue,
              healthy: true,
            ),
            row(
              label: l10n.settingsDiagnosticsActionTime,
              value: lastActionAt == null
                  ? l10n.settingsDiagnosticsNoValue
                  : formatSettingsDiagnosticsTime(context, lastActionAt),
              healthy: true,
            ),
            if (diagnostics.lastActionError != null)
              row(
                label: l10n.settingsDiagnosticsActionError,
                value: diagnostics.lastActionError!,
                healthy: false,
                expandedValue: true,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        SettingsDiagnosticsGuidance(
          title: l10n.settingsDiagnosticsBackgroundGuidanceTitle,
          message: l10n.settingsDiagnosticsBackgroundGuidanceMessage,
        ),
        const SizedBox(height: AppSpacing.md),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: l10n.settingsDiagnosticsRefresh,
          variant: AppActionVariant.secondary,
          size: AppActionSize.md,
          onPressed: onRefresh,
        ),
      ],
    );
  }
}

String _localizedScheduleMode(BuildContext context, String mode) {
  final l10n = context.l10n;
  return switch (mode) {
    'exactAllowWhileIdle' => l10n.settingsDiagnosticsExactAlarmWhileIdle,
    'unavailable' => l10n.notificationScheduleModeUnavailable,
    _ => mode,
  };
}

String _localizedActionOutcome(BuildContext context, String? outcome) {
  final l10n = context.l10n;
  return switch (outcome?.trim()) {
    '完成成功' || 'completed' => l10n.settingsNotificationActionCompleted,
    '稍后提醒成功' || 'snoozed' => l10n.settingsNotificationActionSnoozed,
    '已忽略' || 'ignored' => l10n.settingsNotificationActionIgnored,
    '无效负载' || 'invalidPayload' => l10n.settingsNotificationActionInvalidPayload,
    '未知动作' || 'unsupportedAction' => l10n.settingsNotificationActionUnsupported,
    '处理失败' || 'failed' => l10n.settingsNotificationActionFailed,
    null || '' => l10n.settingsDiagnosticsNoValue,
    final value => value,
  };
}
