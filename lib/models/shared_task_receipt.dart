enum ReceiptStatus {
  pending,
  pulled,
  ignored,
}

class SharedTaskReceipt {
  SharedTaskReceipt({
    required this.id,
    required this.sharedTaskId,
    required this.userId,
    this.status = ReceiptStatus.pending,
    this.personalTaskId,
    this.pulledAt,
    this.ignoredAt,
  });

  final String id;
  final String sharedTaskId;
  final String userId;
  final ReceiptStatus status;
  final String? personalTaskId;
  final DateTime? pulledAt;
  final DateTime? ignoredAt;
}
