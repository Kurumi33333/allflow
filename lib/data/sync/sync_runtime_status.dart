enum SyncPhase {
  idle,
  pushing,
  pulling,
}

class SyncRuntimeStatus {
  const SyncRuntimeStatus({
    required this.phase,
    this.completed = 0,
    this.total,
  });

  const SyncRuntimeStatus.idle()
      : phase = SyncPhase.idle,
        completed = 0,
        total = null;

  final SyncPhase phase;
  final int completed;
  final int? total;

  bool get isSyncing => phase != SyncPhase.idle;

  double? get progress {
    if (total == null || total! <= 0) return null;
    final value = completed / total!;
    if (value < 0) return 0;
    if (value > 1) return 1;
    return value;
  }

  SyncRuntimeStatus copyWith({
    SyncPhase? phase,
    int? completed,
    int? total,
    bool clearTotal = false,
  }) {
    return SyncRuntimeStatus(
      phase: phase ?? this.phase,
      completed: completed ?? this.completed,
      total: clearTotal ? null : (total ?? this.total),
    );
  }
}
