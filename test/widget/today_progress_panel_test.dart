import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/features/home/presentation/widgets/today_progress_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows empty pending state when no pending tasks',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TodayProgressPanel(
            done: 0,
            total: 1,
            progress: 0,
            todayPending: 0,
            sharedPending: 0,
          ),
        ),
      ),
    );

    expect(find.text('今日待办'), findsOneWidget);
    expect(find.text('今日没有待办任务'), findsOneWidget);
    expect(find.text('添加任务'), findsNothing);
  });

  testWidgets('centers the empty-state text vertically', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TodayProgressPanel(
            done: 0,
            total: 1,
            progress: 0,
            todayPending: 0,
            sharedPending: 0,
          ),
        ),
      ),
    );

    final centeredColumn = find.ancestor(
      of: find.text('今日待办'),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Column &&
            widget.mainAxisAlignment == MainAxisAlignment.center,
      ),
    );

    expect(centeredColumn, findsOneWidget);
  });

  testWidgets('shows progress state when pending tasks exist', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TodayProgressPanel(
            done: 1,
            total: 3,
            progress: 0.33,
            todayPending: 2,
            sharedPending: 1,
          ),
        ),
      ),
    );

    expect(find.text('今日进度'), findsOneWidget);
    expect(find.text('今日待办'), findsOneWidget);
    expect(find.text('今日没有待办任务'), findsNothing);
  });

  testWidgets('keeps the same card height across states', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 420,
              child: TodayProgressPanel(
                done: 0,
                total: 1,
                progress: 0,
                todayPending: 0,
                sharedPending: 0,
              ),
            ),
          ),
        ),
      ),
    );

    final emptyHeight = tester.getSize(find.byType(AppCard)).height;

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 420,
              child: TodayProgressPanel(
                done: 2,
                total: 3,
                progress: 0.67,
                todayPending: 1,
                sharedPending: 1,
              ),
            ),
          ),
        ),
      ),
    );

    final activeHeight = tester.getSize(find.byType(AppCard)).height;
    expect(activeHeight, emptyHeight);
  });
}
