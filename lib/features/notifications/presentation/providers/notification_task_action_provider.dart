import 'package:allflow/core/logging/app_log.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/notifications/data/notification_task_action_handler.dart';
import 'package:allflow/features/tasks/presentation/providers/task_refresh_coordinator.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationTaskActionProvider = Provider<void>((ref) {
  AppLog.fireAndReport(
    NotificationService.instance.initialize(),
    module: 'notification',
    operation: 'initialize notification service failed',
  );
  final database = ref.watch(appDatabaseProvider);
  var disposed = false;
  final subscription =
      NotificationService.instance.notificationResponses.listen(
    (response) => AppLog.fireAndReport(
      _handleNotificationResponse(
        ref,
        response,
        database: database,
        isDisposed: () => disposed,
      ),
      module: 'notification',
      operation: 'foreground notification action failed',
    ),
  );
  ref.onDispose(() {
    disposed = true;
    subscription.cancel();
  });
});

Future<void> _handleNotificationResponse(
  Ref ref,
  NotificationResponse response, {
  required AppDatabase database,
  required bool Function() isDisposed,
}) async {
  final taskId = taskIdFromNotificationPayload(response.payload);
  if (taskId == null) return;

  await handleNotificationTaskAction(response, database: database);
  if (isDisposed()) return;
  ref.read(taskRefreshCoordinatorProvider).refreshTasks();
}
