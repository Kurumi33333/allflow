class SpaceTaskTemplate {
  const SpaceTaskTemplate({
    required this.id,
    required this.name,
    required this.title,
    required this.note,
    required this.isImportant,
    required this.daysFromNow,
    required this.hour,
    required this.minute,
    this.spaceId,
    this.createdBy,
    this.isBuiltIn = false,
  });

  final String id;
  final String name;
  final String title;
  final String note;
  final bool isImportant;
  final int daysFromNow;
  final int hour;
  final int minute;
  final String? spaceId;
  final String? createdBy;
  final bool isBuiltIn;

  bool get isShared => spaceId != null && !isBuiltIn;

  DateTime dueAtFrom(DateTime now) {
    return DateTime(
      now.year,
      now.month,
      now.day + daysFromNow,
      hour,
      minute,
    );
  }

  factory SpaceTaskTemplate.fromJson(Map<String, dynamic> json) {
    return SpaceTaskTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      title: json['title'] as String,
      note: json['note'] as String? ?? '',
      isImportant: json['is_important'] as bool? ?? false,
      daysFromNow: (json['days_from_now'] as num?)?.toInt() ?? 1,
      hour: (json['hour'] as num?)?.toInt() ?? 9,
      minute: (json['minute'] as num?)?.toInt() ?? 0,
      spaceId: json['space_id'] as String?,
      createdBy: json['created_by'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'title': title,
        'note': note,
        'is_important': isImportant,
        'days_from_now': daysFromNow,
        'hour': hour,
        'minute': minute,
        if (spaceId != null) 'space_id': spaceId,
        if (createdBy != null) 'created_by': createdBy,
      };
}
