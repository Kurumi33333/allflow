import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/data/sync/sync_diagnostics.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/settings/presentation/providers/sync_diagnostics_provider.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_diagnostics_widgets.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsSyncDiagnosticsPanel extends ConsumerStatefulWidget {
  const SettingsSyncDiagnosticsPanel({
    super.key,
    required this.onRetrySync,
    this.loadDiagnostics,
  });

  final Future<void> Function() onRetrySync;
  final Future<SyncDiagnostics> Function()? loadDiagnostics;

  @override
  ConsumerState<SettingsSyncDiagnosticsPanel> createState() =>
      _SettingsSyncDiagnosticsPanelState();
}

class _SettingsSyncDiagnosticsPanelState
    extends ConsumerState<SettingsSyncDiagnosticsPanel> {
  late Future<SyncDiagnostics> _diagnosticsFuture;
  bool _isRetrying = false;

  @override
  void initState() {
    super.initState();
    _diagnosticsFuture = _loadDiagnostics();
  }

  Future<SyncDiagnostics> _loadDiagnostics({bool refresh = false}) {
    final loader = widget.loadDiagnostics;
    if (loader != null) return loader();
    if (refresh) {
      ref.invalidate(syncDiagnosticsProvider);
    }
    return ref.read(syncDiagnosticsProvider.future);
  }

  void _refreshDiagnostics() {
    if (!mounted) return;
    setState(() {
      _diagnosticsFuture = _loadDiagnostics(refresh: true);
    });
  }

  Future<void> _retrySync() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    try {
      await widget.onRetrySync();
      if (!mounted) return;
      _refreshDiagnostics();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _isRetrying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          label: '立即重试同步',
          loading: _isRetrying,
          onPressed: _isRetrying ? null : _retrySync,
        ),
        const SizedBox(height: AppSpacing.md),
        FutureBuilder<SyncDiagnostics>(
          future: _diagnosticsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SettingsDiagnosticsLoading();
            }
            final data = snapshot.data;
            if (snapshot.hasError || data == null) {
              return SettingsDiagnosticsError(
                message: snapshot.error?.toString() ?? '同步诊断读取失败',
                onRefresh: _refreshDiagnostics,
              );
            }
            return _DiagnosticsSummary(
              diagnostics: data,
              onRefresh: _refreshDiagnostics,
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
  });

  final SyncDiagnostics diagnostics;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final lastError = diagnostics.lastError;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsDiagnosticsRow(
          label: '当前状态',
          value: _statusLabel(diagnostics),
          healthy: !diagnostics.runtimeStatus.isSyncing,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '待上传',
          value: '${diagnostics.pendingCount} 条',
          healthy: diagnostics.pendingCount == 0,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '失败队列',
          value: '${diagnostics.failedCount} 条',
          healthy: diagnostics.failedCount == 0,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '最近成功',
          value: _timeLabel(diagnostics.lastSuccessAt),
          healthy: true,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '最近失败',
          value: _timeLabel(diagnostics.lastFailureAt),
          healthy: diagnostics.lastFailureAt == null,
        ),
        const SizedBox(height: AppSpacing.xs),
        SettingsDiagnosticsRow(
          label: '最近错误',
          value: lastError == null || lastError.isEmpty ? '无' : lastError,
          healthy: lastError == null || lastError.isEmpty,
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: '刷新诊断',
          variant: AppActionVariant.secondary,
          size: AppActionSize.md,
          onPressed: onRefresh,
        ),
      ],
    );
  }

  String _statusLabel(SyncDiagnostics diagnostics) {
    final status = diagnostics.runtimeStatus;
    final progress = status.progress;
    final suffix = progress == null ? '' : ' ${(progress * 100).round()}%';
    return switch (status.phase) {
      SyncPhase.idle => diagnostics.hasOutstanding ? '等待同步' : '空闲',
      SyncPhase.pushing => '上传中$suffix',
      SyncPhase.pulling => '拉取中$suffix',
    };
  }

  String _timeLabel(DateTime? value) {
    if (value == null) return '无';
    return formatTaskListTime(value);
  }
}
