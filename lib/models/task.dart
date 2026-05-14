class Task {
  Task({
    required this.id,
    required this.title,
    required this.courseName,
    required this.dueAt,
    this.isImportant = false,
    this.isCompleted = false,
    this.sourceText,
    this.note,
  });

  final String id;
  String title;
  String courseName;
  DateTime dueAt;
  bool isImportant;
  bool isCompleted;
  String? sourceText;
  String? note;
}
