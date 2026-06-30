class SharedTaskUpdateEvent {
  const SharedTaskUpdateEvent({
    required this.id,
    required this.sharedTaskId,
    required this.updatedBy,
    required this.changedFields,
    required this.createdAt,
  });

  final String id;
  final String sharedTaskId;
  final String updatedBy;
  final List<String> changedFields;
  final DateTime createdAt;
}
