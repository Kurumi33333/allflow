import 'package:allflow/features/spaces/presentation/pages/shared_task_edit_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final space = Space(id: 'device-space', name: '项目小组', type: 'group');
  final task = SharedTask(
    id: 'device-task',
    title: '准备项目评审',
    spaceId: space.id,
    spaceName: space.name,
    dueAt: DateTime(2026, 10, 15, 18),
    createdBy: 'owner-id',
    assigneeId: 'member-id',
    status: SharedTaskStatus.inProgress,
  );

  testWidgets('releasing a task owner returns it to claimable state',
      (tester) async {
    final notifier = _ReadOnlySharedTasksNotifier();
    await tester.pumpWidget(_buildEditorApp(space, task, notifier));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('待认领'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('待认领'));
    await tester.pumpAndSettle();

    final segmentedButton = tester.widget<SegmentedButton<SharedTaskStatus>>(
      find.byType(SegmentedButton<SharedTaskStatus>),
    );
    expect(segmentedButton.selected, {SharedTaskStatus.open});

    await tester.tap(find.byTooltip('保存'));
    await tester.pumpAndSettle();

    expect(notifier.updatedTasks, hasLength(1));
    expect(notifier.updatedTasks.single.assigneeId, equals(null));
    expect(notifier.updatedTasks.single.status, SharedTaskStatus.open);
  });
}

Widget _buildEditorApp(
  Space space,
  SharedTask task,
  _ReadOnlySharedTasksNotifier notifier,
) {
  return ProviderScope(
    overrides: [
      sharedTasksProvider.overrideWith(() => notifier),
      spaceMembersProvider.overrideWith(
        (ref, _) => Stream.value(const <SpaceMember>[]),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('zh', 'CN'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: SharedTaskEditPage(space: space, initialSharedTask: task),
    ),
  );
}

class _ReadOnlySharedTasksNotifier extends SharedTasksNotifier {
  final updatedTasks = <SharedTask>[];

  @override
  Future<List<SharedTask>> build() async => const [];

  @override
  Future<SharedTask> updateSharedTask(SharedTask task) async {
    updatedTasks.add(task);
    return task;
  }
}
