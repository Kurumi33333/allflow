import 'package:allflow/data/sync/sync_runtime_status.dart';

class SyncDiagnostics {
  const SyncDiagnostics({
    required this.runtimeStatus,
    required this.pendingCount,
    required this.failedCount,
    this.lastSuccessAt,
    this.lastFailureAt,
    this.lastError,
  });

  final SyncRuntimeStatus runtimeStatus;
  final int pendingCount;
  final int failedCount;
  final DateTime? lastSuccessAt;
  final DateTime? lastFailureAt;
  final String? lastError;

  bool get hasOutstanding => pendingCount > 0 || failedCount > 0;
}
