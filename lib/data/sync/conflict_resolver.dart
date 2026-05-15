class ConflictResolver {
  /// Last-write-wins: compare updated_at, keep the newer version.
  Map<String, dynamic> resolve({
    required Map<String, dynamic> local,
    required Map<String, dynamic> remote,
  }) {
    final localUpdated = DateTime.parse(
      local['updated_at'] as String,
    );
    final remoteUpdated = DateTime.parse(
      remote['updated_at'] as String,
    );
    return localUpdated.isAfter(remoteUpdated) ? local : remote;
  }

  /// Returns true if remote wins (remote should overwrite local).
  bool remoteWins({
    required Map<String, dynamic> local,
    required Map<String, dynamic> remote,
  }) {
    final localUpdated = DateTime.parse(
      local['updated_at'] as String,
    );
    final remoteUpdated = DateTime.parse(
      remote['updated_at'] as String,
    );
    return remoteUpdated.isAfter(localUpdated);
  }
}
