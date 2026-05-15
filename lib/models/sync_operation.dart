enum SyncOp {
  create,
  update,
  delete,
}

enum SyncStatus {
  pending,
  syncing,
  success,
  failed,
}

class SyncOperation {
  SyncOperation({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.payloadJson,
    this.status = SyncStatus.pending,
    this.retryCount = 0,
    this.lastError,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String entityType;
  final String entityId;
  final SyncOp operation;
  final String payloadJson;
  SyncStatus status;
  int retryCount;
  String? lastError;
  DateTime createdAt;
  DateTime updatedAt;
}
