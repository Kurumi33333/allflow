class SpaceTaskStats {
  const SpaceTaskStats({
    required this.pendingCount,
    required this.completedCount,
  });

  static const empty = SpaceTaskStats(pendingCount: 0, completedCount: 0);

  final int pendingCount;
  final int completedCount;
}
