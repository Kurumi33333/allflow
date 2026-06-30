import 'dart:async';

import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/features/notifications/data/notification_task_action_handler.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationTaskActionProvider = Provider<void>((ref) {
  unawaited(NotificationService.instance.initialize());
  final database = ref.watch(appDatabaseProvider);
  final subscription =
      NotificationService.instance.notificationResponses.listen(
    (response) => unawaited(
      handleNotificationTaskAction(response, database: database),
    ),
  );
  ref.onDispose(subscription.cancel);
});
