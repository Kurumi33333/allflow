import 'package:allflow/models/shared_task_update_event.dart';

class SpaceRecentActivity {
  const SpaceRecentActivity({
    required this.spaceId,
    required this.taskTitle,
    required this.event,
  });

  final String spaceId;
  final String taskTitle;
  final SharedTaskUpdateEvent event;
}
