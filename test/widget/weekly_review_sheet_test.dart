import 'package:allflow/core/providers/active_now_provider.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/home/presentation/widgets/weekly_review_sheet.dart';
import 'package:allflow/features/tasks/presentation/providers/today_tasks_provider.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeTodayTasksNotifier extends TodayTasksNotifier {
  _FakeTodayTasksNotifier(this._tasks);

  final List<Task> _tasks;

  @override
  Future<List<Task>> build() async => _tasks;
}

void main() {
  testWidgets('weekly review counts created, completed, and overdue tasks',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 11, 12);
    final tasks = [
      Task(
        id: 'completed-within-week',
        userId: 'user-1',
        title: '本周完成且新建',
        dueAt: DateTime(2026, 10, 5, 12),
        isCompleted: true,
        completedAt: DateTime(2026, 10, 6, 12),
        createdAt: DateTime(2026, 10, 5, 9),
      ),
      Task(
        id: 'completed-existing',
        userId: 'user-1',
        title: '本周完成的旧任务',
        dueAt: DateTime(2026, 10, 1, 12),
        isCompleted: true,
        updatedAt: DateTime(2026, 10, 7, 12),
        createdAt: DateTime(2026, 10, 1, 9),
      ),
      Task(
        id: 'created-this-week',
        userId: 'user-1',
        title: '本周新建',
        dueAt: DateTime(2026, 10, 12, 12),
        createdAt: DateTime(2026, 10, 9, 9),
      ),
      Task(
        id: 'overdue',
        userId: 'user-1',
        title: '逾期待办',
        dueAt: DateTime(2026, 10, 4, 12),
        createdAt: DateTime(2026, 10, 1, 9),
      ),
    ];

    final openedDates = <DateTime>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeNowProvider.overrideWith((ref) => Stream.value(now)),
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier(tasks),
          ),
          activityTasksProvider.overrideWith(
            (ref, range) => Stream.value(tasks),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: WeeklyReviewSheet(
              initialNow: now,
              onOpenCalendarDate: openedDates.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('本周回顾'), findsOneWidget);
    _expectMetric(tester, '完成', '2');
    _expectMetric(tester, '新建', '2');
    _expectMetric(tester, '逾期待办', '1');
    await tester.tap(
      find.byKey(const ValueKey('weekly-review-day-2026-10-07')),
    );
    expect(openedDates, [DateTime(2026, 10, 7)]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('weekly review shows date numbers when there are no completions',
      (tester) async {
    tester.view.physicalSize = const Size(400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final now = DateTime(2026, 10, 12, 12);
    final openedDates = <DateTime>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeNowProvider.overrideWith((ref) => Stream.value(now)),
          todayTasksProvider.overrideWith(
            () => _FakeTodayTasksNotifier(const []),
          ),
          activityTasksProvider.overrideWith(
            (ref, range) => Stream.value(const <Task>[]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: WeeklyReviewSheet(
              initialNow: now,
              onOpenCalendarDate: openedDates.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('暂无记录'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('weekly-review-day-2026-10-14')),
    );

    expect(openedDates, [DateTime(2026, 10, 14)]);
    expect(tester.takeException(), isNull);
  });
}

void _expectMetric(WidgetTester tester, String label, String value) {
  final metric = find.ancestor(
    of: find.text(label),
    matching: find.byType(Expanded),
  );
  expect(
    find.descendant(of: metric.first, matching: find.text(value)),
    findsOneWidget,
  );
}
