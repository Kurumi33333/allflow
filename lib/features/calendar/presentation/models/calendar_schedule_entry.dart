import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';

class CalendarScheduleEntry {
  const CalendarScheduleEntry.personal(this.task) : sharedTask = null;

  const CalendarScheduleEntry.shared(this.sharedTask) : task = null;

  final Task? task;
  final SharedTask? sharedTask;

  String get id => task?.id ?? sharedTask!.id;
  String get title => task?.title ?? sharedTask!.title;
  DateTime get dueAt => (task?.dueAt ?? sharedTask!.dueAt).toLocal();
  bool get isCompleted =>
      task?.isCompleted ?? sharedTask!.status == SharedTaskStatus.completed;
  bool get isShared => sharedTask != null;
  String? get spaceName => sharedTask?.spaceName;
}
