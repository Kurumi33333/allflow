import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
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

  final Future<bool> Function() onSendDebugNotification;
  final Future<bool> Function() onRequestExactAlarmPermission;
  final Future<NotificationDiagnostics> Function()? loadDiagnostics;

  @override
  ConsumerState<SettingsNotificationDebugPanel> createState() =>
      _SettingsNotificationDebugPanelState();
}

class _SettingsNotificationDebugPanelState
    extends ConsumerState<SettingsNotificationDebugPanel> {
  bool _isSending = false;
  bool _isRequestingExactAlarm = false;
  late Future<NotificationDiagnostics> _diagnosticsFuture;

  @override
  void initState() {
    super.initState();
    _diagnosticsFuture = _loadDiagnostics();
  }

  Future<NotificationDiagnostics> _loadDiagnostics({bool refresh = false}) {
    final loader = widget.loadDiagnostics;
    if (loader != null) return loader();
    if (refresh) {
      ref.invalidate(notificationDiagnosticsProvider);
    }
    return ref.read(notificationDiagnosticsProvider.future);
  }

  void _refreshDiagnostics() {
    if (!mounted) return;
    setState(() {
      _diagnosticsFuture = _loadDiagnostics(refresh: true);
    });
  }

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

  Future<void> _requestExactAlarmPermission() async {
    if (_isRequestingExactAlarm) return;
    setState(() => _isRequestingExactAlarm = true);
    try {
      final granted = await widget.onRequestExactAlarmPermission();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(granted ? '精确闹钟权限已开启' : '未获得精确闹钟权限，不保证准时'),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: '发送测试通知',
          loading: _isSending,
          onPressed: _isSending ? null : _send,
        ),
        const SizedBox(height: AppSpacing.md),
        FutureBuilder<NotificationDiagnostics>(
          future: _diagnosticsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SettingsDiagnosticsLoading();
            }
            final data = snapshot.data;
            if (snapshot.hasError || data == null) {
              return SettingsDiagnosticsError(
                message: snapshot.error?.toString() ?? '诊断读取失败',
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsDiagnosticsRow(
          label: '通知权限',
          value: diagnostics.notificationsEnabled ? '已开启' : '未开启',
          healthy: diagnostics.notificationsEnabled,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '调度模式',
          value: diagnostics.scheduleModeLabel,
          healthy: diagnostics.exactAlarmReady,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '精确闹钟权限',
          value: diagnostics.exactAlarmPermissionGranted ? '已授权' : '未授权',
          healthy: diagnostics.exactAlarmReady,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '准时性',
          value: diagnostics.exactAlarmReady ? '正常' : '不保证准时',
          healthy: diagnostics.exactAlarmReady,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '系统待触发',
          value: '${diagnostics.systemPendingCount} 条',
          healthy: diagnostics.systemPendingCount > 0 ||
              diagnostics.localFutureReminderCount == 0,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '本地未来提醒',
          value: '${diagnostics.localFutureReminderCount} 条',
          healthy: true,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '下个提醒',
          value:
              nextReminderAt == null ? '无' : formatTaskListTime(nextReminderAt),
          healthy: true,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '下个通知 ID',
          value: diagnostics.nextNotificationId?.toString() ?? '无',
          healthy: true,
        ),
        const SizedBox(height: AppSpacing.md),
        if (!diagnostics.exactAlarmPermissionGranted) ...[
          AppButton(
            label: '开启精确闹钟权限',
            loading: isRequestingExactAlarm,
            onPressed:
                isRequestingExactAlarm ? null : onRequestExactAlarmPermission,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppButton(
          label: '刷新诊断',
          variant: AppActionVariant.secondary,
          size: AppActionSize.md,
          onPressed: onRefresh,
        ),
      ],
    );
  }
}
