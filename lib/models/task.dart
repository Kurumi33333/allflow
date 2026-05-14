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
  final String title;
  final String courseName;
  final DateTime dueAt;
  bool isImportant;
  bool isCompleted;
  final String? sourceText;
  final String? note;
}
