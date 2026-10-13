import 'package:allflow/features/spaces/presentation/pages/shared_pool_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/shared/widgets/shared_task_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSharedTasksNotifier extends SharedTasksNotifier {
  _FakeSharedTasksNotifier(this._tasks);

  final List<SharedTask> _tasks;

  @override
  Future<List<SharedTask>> build() async => _tasks;
}

void main() {
  const currentUser = 'local_user';

  testWidgets('filters responsibility and groups tasks by space', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _buildTestApp([
        _task(
          id: 'unclaimed',
          title: '准备课程资料',
          spaceId: 'alpha',
          spaceName: '课程组',
        ),
        _task(
          id: 'mine',
          title: '整理本周计划',
          spaceId: 'beta',
          spaceName: '学习小组',
          assigneeId: currentUser,
          status: SharedTaskStatus.inProgress,
        ),
        _task(
          id: 'other',
          title: '其他成员的任务',
          spaceId: 'gamma',
          spaceName: '项目组',
          assigneeId: 'another-user',
          status: SharedTaskStatus.inProgress,
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SharedTaskCard), findsNWidgets(2));
    expect(find.text('准备课程资料'), findsOneWidget);
    expect(find.text('整理本周计划'), findsOneWidget);
    expect(find.text('其他成员的任务'), findsNothing);
    expect(find.text('课程组'), findsOneWidget);
    expect(find.text('学习小组'), findsOneWidget);

    await tester.tap(find.text('待认领'));
    await tester.pumpAndSettle();

    expect(find.text('准备课程资料'), findsOneWidget);
    expect(find.text('整理本周计划'), findsNothing);
    expect(find.text('学习小组'), findsNothing);
    expect(find.byType(SharedTaskCard), findsOneWidget);

    await tester.tap(find.text('我负责'));
    await tester.pumpAndSettle();

    expect(find.text('准备课程资料'), findsNothing);
    expect(find.text('整理本周计划'), findsOneWidget);
    expect(find.text('标记完成'), findsOneWidget);
    expect(find.text('课程组'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows a clear empty state for an empty responsibility filter', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp([
        _task(
          id: 'unclaimed',
          title: '准备课程资料',
          spaceId: 'alpha',
          spaceName: '课程组',
        ),
      ]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('我负责'));
    await tester.pumpAndSettle();

    expect(find.text('当前没有分配给你的任务'), findsOneWidget);
    expect(find.byType(SharedTaskCard), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

SharedTask _task({
  required String id,
  required String title,
  required String spaceId,
  required String spaceName,
  String? assigneeId,
  SharedTaskStatus status = SharedTaskStatus.open,
}) {
  return SharedTask(
    id: id,
    title: title,
    spaceId: spaceId,
    spaceName: spaceName,
    dueAt: DateTime(2026, 10, 13, 17),
    createdBy: 'publisher',
    assigneeId: assigneeId,
    status: status,
    postedBy: '发布者',
  );
}

Widget _buildTestApp(List<SharedTask> tasks) {
  return ProviderScope(
    overrides: [
      sharedTasksProvider.overrideWith(
        () => _FakeSharedTasksNotifier(tasks),
      ),
      activeSpaceMembersProvider.overrideWith(
        (ref) => Stream.value(const <SpaceMember>[]),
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
      home: const SharedPoolPage(),
    ),
  );
}
