import 'package:allflow/features/home/presentation/widgets/today_task_card.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('keeps course label visible', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodayTaskCard(
            task: Task(
              id: 'task-1',
              userId: 'user-1',
              title: '完成作业',
              courseName: '高等数学',
              dueAt: DateTime(2026, 5, 26, 18),
            ),
            isOverdue: false,
            onTap: () {},
            onCompleteTap: () {},
            animateEntrance: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('高等数学'), findsOneWidget);
  });

  testWidgets('tapping done button triggers complete callback only', (tester) async {
    var openCount = 0;
    var completeCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodayTaskCard(
            task: Task(
              id: 'task-2',
              userId: 'user-1',
              title: '复习英语',
              courseName: '英语',
              dueAt: DateTime(2026, 5, 26, 20),
            ),
            isOverdue: false,
            onTap: () => openCount += 1,
            onCompleteTap: () => completeCount += 1,
            animateEntrance: false,
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('标记为已完成'));
    await tester.pumpAndSettle();

    expect(completeCount, 1);
    expect(openCount, 0);
  });
}
