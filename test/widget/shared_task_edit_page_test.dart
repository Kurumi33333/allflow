import 'dart:async';

import 'package:allflow/features/spaces/presentation/pages/shared_task_edit_page.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/features/spaces/presentation/providers/spaces_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/space.dart';
import 'package:allflow/models/space_member.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final space = Space(id: 'space-1', name: '项目小组', type: 'group');
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  testWidgets('empty task title shows validation and does not save',
      (tester) async {
    final notifier = _FakeSharedTasksNotifier();
    await tester.pumpWidget(
      _buildTestApp(space: space, notifier: notifier, prefs: prefs),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '  ');
    await tester.tap(find.byTooltip('保存'));
    await tester.pumpAndSettle();

    expect(find.text('请先填写任务标题。'), findsOneWidget);
    expect(find.byType(SharedTaskEditPage), findsOneWidget);
    expect(notifier.updatedTasks, isEmpty);
  });

  testWidgets('template menu separates personal and space sharing',
      (tester) async {
    final notifier = _FakeSharedTasksNotifier();
    await tester.pumpWidget(
      _buildTestApp(space: space, notifier: notifier, prefs: prefs),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('任务模板'));
    await tester.pumpAndSettle();

    expect(find.text('保存为个人模板'), findsOneWidget);
    expect(find.text('保存到当前空间'), findsOneWidget);
  });

  testWidgets('setting status to open clears the assignee before saving',
      (tester) async {
    final notifier = _FakeSharedTasksNotifier();
    await tester.pumpWidget(
      _buildTestApp(
        space: space,
        notifier: notifier,
        prefs: prefs,
        task: _existingTask(space).copyWith(
          assigneeId: 'member-1',
          status: SharedTaskStatus.inProgress,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('待认领'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('待认领'));
    await tester.pumpAndSettle();

    final segmentedButton = tester.widget<SegmentedButton<SharedTaskStatus>>(
      find.byType(SegmentedButton<SharedTaskStatus>),
    );
    expect(segmentedButton.selected, {SharedTaskStatus.open});
    expect(
      segmentedButton.segments
          .singleWhere(
              (segment) => segment.value == SharedTaskStatus.inProgress)
          .enabled,
      isFalse,
    );

    await tester.tap(find.byTooltip('保存'));
    await tester.pumpAndSettle();

    expect(notifier.updatedTasks, hasLength(1));
    expect(notifier.updatedTasks.single.assigneeId, isNull);
    expect(notifier.updatedTasks.single.status, SharedTaskStatus.open);
  });

  testWidgets('save failure stays on page and allows retry', (tester) async {
    final pendingUpdate = Completer<SharedTask>();
    final notifier = _FakeSharedTasksNotifier(updateCompleter: pendingUpdate);
    await tester.pumpWidget(
      _buildTestApp(
        space: space,
        notifier: notifier,
        prefs: prefs,
        task: _existingTask(space),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('保存'));
    await tester.pump();

    expect(notifier.updatedTasks, hasLength(1));
    expect(
      _saveButton(tester).onPressed,
      isNull,
    );

    pendingUpdate.completeError(StateError('network unavailable'));
    await tester.pumpAndSettle();

    expect(find.text('协同任务保存失败，请重试。'), findsOneWidget);
    expect(find.byType(SharedTaskEditPage), findsOneWidget);
    expect(
      _saveButton(tester).onPressed,
      isNotNull,
    );
  });
}

AppIconButton _saveButton(WidgetTester tester) => tester.widget<AppIconButton>(
      find.byWidgetPredicate(
        (widget) =>
            widget is AppIconButton && widget.icon == AppIcons.save_outlined,
      ),
    );

Widget _buildTestApp({
  required Space space,
  required _FakeSharedTasksNotifier notifier,
  required SharedPreferences prefs,
  SharedTask? task,
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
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
      home: SharedTaskEditPage(
        space: space,
        initialSharedTask: task,
      ),
    ),
  );
}

SharedTask _existingTask(Space space) => SharedTask(
      id: 'shared-1',
      title: '准备项目评审',
      spaceId: space.id,
      spaceName: space.name,
      dueAt: DateTime(2026, 10, 15, 18),
      createdBy: 'owner-id',
      postedBy: '群主',
    );

class _FakeSharedTasksNotifier extends SharedTasksNotifier {
  _FakeSharedTasksNotifier({this.updateCompleter});

  final Completer<SharedTask>? updateCompleter;
  final updatedTasks = <SharedTask>[];

  @override
  Future<List<SharedTask>> build() async => const [];

  @override
  Future<SharedTask> updateSharedTask(SharedTask task) {
    updatedTasks.add(task);
    return updateCompleter?.future ?? Future.value(task);
  }
}
