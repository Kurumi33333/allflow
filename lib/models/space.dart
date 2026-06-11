class Space {
  Space({
    required this.id,
    required this.name,
    required this.type,
    this.ownerId,
    this.inviteCode,
    this.memberCount = 0,
    this.deletedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String name;
  final String type;
  final String? ownerId;
  final String? inviteCode;
  final int memberCount;
  DateTime? deletedAt;
  DateTime createdAt;
  DateTime updatedAt;

  String get resolvedInviteCode {
    final code = inviteCode?.trim();
    if (code != null && code.isNotEmpty) return code;
    return spaceInviteCodeFromId(id);
  }
}

String spaceInviteCodeFromId(String id) {
  const inviteCodeLength = 8;
  final normalized = id.replaceAll('-', '');
  final end = normalized.length < inviteCodeLength
      ? normalized.length
      : inviteCodeLength;
  return normalized.substring(0, end).toUpperCase();
}
