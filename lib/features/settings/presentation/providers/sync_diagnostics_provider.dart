import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/data/local/app_database.dart' as local;
import 'package:allflow/data/sync/sync_diagnostics.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final syncDiagnosticsProvider =
    FutureProvider.autoDispose<SyncDiagnostics>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final status = ref.watch(syncStatusProvider).valueOrNull ??
      const SyncRuntimeStatus.idle();
  final recentFuture = db.syncOperationDao.getRecent();
  final outstandingFuture = db.syncOperationDao.getOutstanding();

  return buildSyncDiagnostics(
    status: status,
    recent: await recentFuture,
    outstanding: await outstandingFuture,
  );
}, dependencies: [appDatabaseProvider, syncStatusProvider]);

SyncDiagnostics buildSyncDiagnostics({
  required SyncRuntimeStatus status,
  required Iterable<local.SyncOperation> recent,
  Iterable<local.SyncOperation>? outstanding,
}) {
  final sortedRecent = [...recent]
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  final sortedOutstanding = [...(outstanding ?? sortedRecent)]
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  var pendingCount = 0;
  var failedCount = 0;
  DateTime? lastSuccessAt;
  DateTime? lastFailureAt;
  String? lastError;

  for (final op in sortedOutstanding) {
    switch (op.status) {
      case 'pending':
        pendingCount += 1;
        break;
      case 'failed':
        failedCount += 1;
        lastFailureAt ??= op.updatedAt;
        lastError ??= op.lastError;
        break;
    }
  }

  for (final op in sortedRecent) {
    switch (op.status) {
      case 'success':
        lastSuccessAt ??= op.updatedAt;
        break;
    }
  }

  return SyncDiagnostics(
    runtimeStatus: status,
    pendingCount: pendingCount,
    failedCount: failedCount,
    lastSuccessAt: lastSuccessAt,
    lastFailureAt: lastFailureAt,
    lastError: lastError,
  );
}
