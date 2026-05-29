import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows empty pending state when no pending tasks',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: InboxProgressPanel(
            done: 0,
            total: 1,
            progress: 0,
            todayPending: 0,
            sharedPending: 0,
          ),
        ),
      ),
    );

    expect(find.text('今日没有待办任务'), findsOneWidget);
    expect(find.text('可以休息一下，稍后再回来看看。'), findsOneWidget);
    expect(find.text('添加任务'), findsNothing);
    expect(find.byType(AppCard), findsNothing);
  });

  testWidgets('renders empty state as a lightweight hint instead of a card',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: InboxProgressPanel(
            done: 0,
            total: 1,
            progress: 0,
            todayPending: 0,
            sharedPending: 0,
          ),
        ),
      ),
    );

    final decoratedContainer = tester.widget<Container>(
      find
          .byWidgetPredicate(
            (widget) =>
                widget is Container && widget.decoration is BoxDecoration,
          )
          .first,
    );
    final decoration = decoratedContainer.decoration as BoxDecoration;
    expect(decoration.boxShadow, isNull);
  });

  testWidgets('shows progress state when pending tasks exist', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: InboxProgressPanel(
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
    expect(find.byType(AppCard), findsOneWidget);
  });

  testWidgets('uses a tighter active summary without the old subtitle',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 420,
              child: InboxProgressPanel(
                done: 2,
                total: 4,
                progress: 0.5,
                todayPending: 1,
                sharedPending: 1,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(AppCard), findsOneWidget);
    expect(find.text('继续加油，保持专注'), findsNothing);
  });
}
