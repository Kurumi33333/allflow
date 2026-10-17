import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'dart:async';

import 'package:allflow/core/providers/active_now_provider.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/home/presentation/widgets/overdue_review_sheet.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

class _FakeTodayTasksNotifier extends TodayTasksNotifier {
  _FakeTodayTasksNotifier(this._tasks);

  final List<Task> _tasks;

  @override
  Future<List<Task>> build() async => _tasks;

  List<Task> get tasksForTest => state.valueOrNull ?? _tasks;

  void replaceTaskForTest(Task updatedTask) {
    state = AsyncValue.data([
      for (final task in state.value ?? _tasks)
        if (task.id == updatedTask.id) updatedTask else task,
    ]);
  }
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('empty overdue review shows one concise empty message',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier(const []),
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
          theme: AppTheme.light,
          home: Scaffold(
            body: OverdueReviewSheet(
              initialNow: DateTime(2026, 10, 10, 12),
              onTaskTap: (_) {},
              onReschedule: (_, __) async {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('逾期整理'), findsOneWidget);
    expect(find.text('今天没有需要整理的逾期任务。'), findsOneWidget);
    expect(find.text('逾期任务已整理完。'), findsNothing);
    expect(find.text('全部顺延'), findsNothing);
  });

  testWidgets('reschedule failure uses shared feedback and keeps task visible',
      (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 10, 12);
    final task = Task(
      id: 'overdue-1',
      userId: 'user-1',
      title: '逾期任务',
      dueAt: now.subtract(const Duration(days: 1)),
    );
    var rescheduleCalls = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier([task]),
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
          theme: AppTheme.light,
          home: Scaffold(
            body: OverdueReviewSheet(
              initialNow: now,
              onTaskTap: (_) {},
              onReschedule: (_, __) async {
                rescheduleCalls++;
                throw StateError('storage unavailable');
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('顺延到明天'));
    await tester.pumpAndSettle();

    expect(rescheduleCalls, 1);
    expect(find.text('改期失败，请重试。'), findsOneWidget);
    expect(find.text('逾期任务'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bulk reschedule processes tasks in order and blocks repeat taps',
      (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 10, 12);
    final tasks = [
      Task(
        id: 'newer',
        userId: 'user-1',
        title: '较近的逾期任务',
        dueAt: now.subtract(const Duration(days: 1)),
      ),
      Task(
        id: 'older',
        userId: 'user-1',
        title: '较早的逾期任务',
        dueAt: now.subtract(const Duration(days: 2)),
      ),
    ];
    final firstReschedule = Completer<void>();
    final rescheduledIds = <String>[];
    late _FakeTodayTasksNotifier taskNotifier;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(
            () => taskNotifier = _FakeTodayTasksNotifier(tasks),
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
          theme: AppTheme.light,
          home: Scaffold(
            body: OverdueReviewSheet(
              initialNow: now,
              onTaskTap: (_) {},
              onReschedule: (task, rescheduleDueAt) async {
                rescheduledIds.add(task.id);
                if (task.id == 'older') await firstReschedule.future;
                taskNotifier.replaceTaskForTest(
                  task.copyWith(dueAt: rescheduleDueAt),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('全部顺延'));
    await tester.pump();

    expect(rescheduledIds, ['older']);
    expect(find.widgetWithText(AppButton, '处理中'), findsNWidgets(3));
    expect(find.text('全部顺延'), findsNothing);

    firstReschedule.complete();
    await tester.pumpAndSettle();

    expect(rescheduledIds, ['older', 'newer']);
    expect(find.text('全部顺延'), findsNothing);
    expect(find.text('今天没有需要整理的逾期任务。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bulk reschedule can be undone with original task times', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 10, 12);
    final tasks = [
      Task(
        id: 'morning',
        userId: 'user-1',
        title: '早上的逾期任务',
        dueAt: DateTime(2026, 10, 8, 9, 15),
      ),
      Task(
        id: 'evening',
        userId: 'user-1',
        title: '晚上的逾期任务',
        dueAt: DateTime(2026, 10, 9, 19, 5),
      ),
    ];
    late _FakeTodayTasksNotifier taskNotifier;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(
            () => taskNotifier = _FakeTodayTasksNotifier(tasks),
          ),
          activeNowProvider.overrideWith((ref) => Stream.value(now)),
        ],
        child: _localizedOverdueTestApp(
          OverdueReviewSheet(
            initialNow: now,
            onTaskTap: (_) {},
            onReschedule: (task, dueAt) async {
              taskNotifier.replaceTaskForTest(task.copyWith(dueAt: dueAt));
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('全部顺延'));
    await tester.pumpAndSettle();

    expect(
      taskNotifier.tasksForTest.map((task) => task.dueAt).toList(),
      [DateTime(2026, 10, 11, 9, 15), DateTime(2026, 10, 11, 19, 5)],
    );
    expect(find.text('撤销'), findsOneWidget);
    await tester.tap(find.text('撤销'));
    await tester.pumpAndSettle();

    expect(
      taskNotifier.tasksForTest.map((task) => task.dueAt).toList(),
      [DateTime(2026, 10, 8, 9, 15), DateTime(2026, 10, 9, 19, 5)],
    );
    expect(find.text('已恢复 2 项任务的原定时间。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bulk reschedule continues after a failure and retries only it',
      (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 10, 12);
    final tasks = [
      Task(
        id: 'newer',
        userId: 'user-1',
        title: '较近的逾期任务',
        dueAt: now.subtract(const Duration(days: 1)),
      ),
      Task(
        id: 'older',
        userId: 'user-1',
        title: '较早的逾期任务',
        dueAt: now.subtract(const Duration(days: 2)),
      ),
    ];
    late _FakeTodayTasksNotifier taskNotifier;
    var failNewerOnce = true;
    final rescheduledIds = <String>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(
            () => taskNotifier = _FakeTodayTasksNotifier(tasks),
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
          theme: AppTheme.light,
          home: Scaffold(
            body: OverdueReviewSheet(
              initialNow: now,
              onTaskTap: (_) {},
              onReschedule: (task, rescheduleDueAt) async {
                rescheduledIds.add(task.id);
                if (task.id == 'newer' && failNewerOnce) {
                  failNewerOnce = false;
                  throw StateError('temporary failure');
                }
                taskNotifier.replaceTaskForTest(
                  task.copyWith(dueAt: rescheduleDueAt),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('全部顺延'));
    await tester.pumpAndSettle();

    expect(rescheduledIds, ['older', 'newer']);
    expect(find.text('已改期 1 项，1 项仍逾期，可重试。'), findsOneWidget);
    expect(find.text('较早的逾期任务'), findsNothing);
    expect(find.text('较近的逾期任务'), findsOneWidget);

    await tester.tap(find.text('全部顺延'));
    await tester.pumpAndSettle();

    expect(rescheduledIds, ['older', 'newer', 'newer']);
    expect(find.text('今天没有需要整理的逾期任务。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'selected overdue tasks move to a chosen date and keep each original time',
      (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 10, 12);
    final tasks = [
      Task(
        id: 'morning',
        userId: 'user-1',
        title: '早上的逾期任务',
        dueAt: DateTime(2026, 10, 8, 9, 15),
      ),
      Task(
        id: 'afternoon',
        userId: 'user-1',
        title: '下午的逾期任务',
        dueAt: DateTime(2026, 10, 9, 14, 40),
      ),
      Task(
        id: 'evening',
        userId: 'user-1',
        title: '晚上的逾期任务',
        dueAt: DateTime(2026, 10, 9, 19, 5),
      ),
    ];
    late _FakeTodayTasksNotifier taskNotifier;
    final rescheduledDueAt = <String, DateTime>{};

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(
            () => taskNotifier = _FakeTodayTasksNotifier(tasks),
          ),
          activeNowProvider.overrideWith((ref) => Stream.value(now)),
        ],
        child: _localizedOverdueTestApp(
          OverdueReviewSheet(
            initialNow: now,
            onTaskTap: (_) {},
            onReschedule: (task, dueAt) async {
              rescheduledDueAt[task.id] = dueAt;
              taskNotifier.replaceTaskForTest(task.copyWith(dueAt: dueAt));
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('批量改期'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('overdue-selection-morning')));
    final scrollable = find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('overdue-selection-evening')),
      200,
      scrollable: scrollable,
    );
    await tester.tap(find.byKey(const ValueKey('overdue-selection-evening')));
    await tester.pumpAndSettle();

    expect(find.text('已选 2 项'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('overdue-move-selected-button')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app-date-time-picker')), findsOneWidget);

    tester
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(DateTime(2026, 10, 12));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('app-date-time-picker-done')));
    await tester.pumpAndSettle();

    expect(rescheduledDueAt['morning'], DateTime(2026, 10, 12, 9, 15));
    expect(rescheduledDueAt['evening'], DateTime(2026, 10, 12, 19, 5));
    expect(rescheduledDueAt.containsKey('afternoon'), isFalse);
    expect(find.text('下午的逾期任务'), findsOneWidget);
    expect(find.text('早上的逾期任务'), findsNothing);
    expect(find.text('晚上的逾期任务'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('selected reschedule keeps failed tasks selected for retry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 10, 12);
    final tasks = [
      Task(
        id: 'older',
        userId: 'user-1',
        title: '较早的逾期任务',
        dueAt: DateTime(2026, 10, 8, 9),
      ),
      Task(
        id: 'newer',
        userId: 'user-1',
        title: '较近的逾期任务',
        dueAt: DateTime(2026, 10, 9, 10),
      ),
    ];
    late _FakeTodayTasksNotifier taskNotifier;
    var failOlderOnce = true;
    final rescheduledIds = <String>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(
            () => taskNotifier = _FakeTodayTasksNotifier(tasks),
          ),
          activeNowProvider.overrideWith((ref) => Stream.value(now)),
        ],
        child: _localizedOverdueTestApp(
          OverdueReviewSheet(
            initialNow: now,
            onTaskTap: (_) {},
            onReschedule: (task, dueAt) async {
              rescheduledIds.add(task.id);
              if (task.id == 'older' && failOlderOnce) {
                failOlderOnce = false;
                throw StateError('temporary failure');
              }
              taskNotifier.replaceTaskForTest(task.copyWith(dueAt: dueAt));
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('批量改期'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('全选'));
    await tester.pumpAndSettle();
    expect(find.text('已选 2 项'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('overdue-move-selected-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('app-date-time-picker-done')));
    await tester.pumpAndSettle();

    expect(rescheduledIds, ['older', 'newer']);
    expect(find.text('已改期 1 项，1 项仍逾期，可重试。'), findsOneWidget);
    expect(find.text('较早的逾期任务'), findsOneWidget);
    expect(find.text('较近的逾期任务'), findsNothing);
    expect(find.text('已选 1 项'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(
            find.byKey(const ValueKey('overdue-move-selected-button')),
          )
          .onPressed,
      isNotNull,
    );

    await tester.tap(
      find.byKey(const ValueKey('overdue-move-selected-button')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('app-date-time-picker-done')));
    await tester.pumpAndSettle();

    expect(rescheduledIds, ['older', 'newer', 'older']);
    expect(find.text('今天没有需要整理的逾期任务。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('English bulk reschedule controls fit a narrow phone sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 10, 12);
    final task = Task(
      id: 'overdue-1',
      userId: 'user-1',
      title: 'Overdue task',
      dueAt: DateTime(2026, 10, 9, 9),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier([task]),
          ),
          activeNowProvider.overrideWith((ref) => Stream.value(now)),
        ],
        child: _localizedOverdueTestApp(
          OverdueReviewSheet(
            initialNow: now,
            onTaskTap: (_) {},
            onReschedule: (_, __) async {},
          ),
          locale: const Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Review overdue'), findsOneWidget);
    expect(find.text('All tomorrow'), findsOneWidget);
    expect(
      (tester.getRect(find.text('Select')).center.dy -
              tester.getRect(find.text('All tomorrow')).center.dy)
          .abs(),
      lessThan(1),
    );
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();

    expect(find.text('Select all'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(
      (tester.getRect(find.text('Select all')).center.dy -
              tester.getRect(find.text('Cancel')).center.dy)
          .abs(),
      lessThan(1),
    );
    expect(find.text('Choose date · 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'bulk reschedule does not report retry when write persisted first',
      (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 10, 12);
    final task = Task(
      id: 'overdue-1',
      userId: 'user-1',
      title: '已写入的逾期任务',
      dueAt: now.subtract(const Duration(days: 1)),
    );
    late _FakeTodayTasksNotifier taskNotifier;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(
            () => taskNotifier = _FakeTodayTasksNotifier([task]),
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
          theme: AppTheme.light,
          home: Scaffold(
            body: OverdueReviewSheet(
              initialNow: now,
              onTaskTap: (_) {},
              onReschedule: (task, rescheduleDueAt) async {
                taskNotifier.replaceTaskForTest(
                  task.copyWith(dueAt: rescheduleDueAt),
                );
                throw StateError('sync queue write failed after local write');
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('全部顺延'));
    await tester.pumpAndSettle();

    expect(find.text('今天没有需要整理的逾期任务。'), findsOneWidget);
    expect(find.text('顺延失败，请重试。'), findsNothing);
    expect(find.textContaining('仍逾期'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('review can reach and reschedule overdue tasks beyond 200',
      (tester) async {
    tester.view.physicalSize = const Size(400, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 10, 12);
    final tasks = List.generate(
      205,
      (index) => Task(
        id: 'overdue-$index',
        userId: 'user-1',
        title: '逾期任务 $index',
        dueAt: now.subtract(Duration(days: 205 - index)),
      ),
    );
    final rescheduledIds = <String>[];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier(tasks),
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
          theme: AppTheme.light,
          home: Scaffold(
            body: OverdueReviewSheet(
              initialNow: now,
              onTaskTap: (_) {},
              onReschedule: (task, _) async => rescheduledIds.add(task.id),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('逾期任务 0'), findsOneWidget);
    expect(find.text('逾期任务 204'), findsNothing);

    final scrollable = find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('逾期任务 204'),
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('逾期任务 204'), findsOneWidget);
    final taskRow = find
        .ancestor(
          of: find.text('逾期任务 204'),
          matching: find.byType(Row),
        )
        .first;
    await tester.tap(
      find.descendant(of: taskRow, matching: find.text('顺延到明天')),
    );
    await tester.pumpAndSettle();

    expect(rescheduledIds, ['overdue-204']);
    expect(tester.takeException(), isNull);
  });
}

Widget _localizedOverdueTestApp(
  Widget child, {
  Locale locale = const Locale('zh', 'CN'),
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: AppTheme.light,
    home: Scaffold(body: child),
  );
}
