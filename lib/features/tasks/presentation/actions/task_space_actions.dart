import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/features/settings/presentation/providers/settings_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_feedback_snack_bar.dart';
import 'package:allflow/shared/widgets/space_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> sendTaskToSpace({
  required BuildContext context,
  required WidgetRef ref,
  required Task task,
}) async {
  final space = await showSpacePickerSheet(context);
  if (space == null || !context.mounted) return;
  await moveTaskToSpace(
    context: context,
    ref: ref,
    task: task,
    space: space,
  );
}

Future<void> moveTaskToSpace({
  required BuildContext context,
  required WidgetRef ref,
  required Task task,
  required Space space,
}) async {
  final sharedTask = SharedTask.fromTask(
    task,
    spaceId: space.id,
    spaceName: space.name,
    createdBy: currentUserIdOrLocal(),
    postedBy: publisherNameFrom(ref.read(settingsProvider).displayName),
  );
  await ref.read(sharedTasksProvider.notifier).addSharedTask(sharedTask);
  await ref.read(taskActionsProvider.notifier).deleteTask(task.id);
  if (!context.mounted) return;
  showAppFeedbackSnackBar(context, '已发送到 ${space.name}，本地任务已移除');
}
