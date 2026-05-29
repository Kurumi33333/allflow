import 'package:allflow/shared/widgets/task_card.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('does not show task category label', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard.fromTask(
            task: Task(
              id: 'task-1',
              userId: 'user-1',
              title: '完成作业',
              courseName: '任务分类',
              dueAt: DateTime(2026, 5, 26, 18),
            ),
            isOverdue: false,
            onTap: () {},
            onCompleteTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('任务分类'), findsNothing);
  });

  testWidgets('tapping done button triggers complete callback only',
      (tester) async {
    var openCount = 0;
    var completeCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard.fromTask(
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
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('标记为已完成'));
    await tester.pumpAndSettle();

    expect(completeCount, 1);
    expect(openCount, 0);
  });

  testWidgets('overdue task card keeps a neutral surface and red time text',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard.fromTask(
            task: Task(
              id: 'task-3',
              userId: 'user-1',
              title: '补交报告',
              courseName: '历史',
              dueAt: DateTime(2026, 5, 24, 20),
            ),
            isOverdue: true,
            onTap: () {},
            onCompleteTap: () {},
          ),
        ),
      ),
    );

    final container = tester.widget<Container>(find.byType(Container).first);
    final decoration = container.decoration as BoxDecoration;
    expect(
      decoration.color,
      AppColors.surfaceRaised,
    );
    expect(find.textContaining('逾期'), findsOneWidget);
    final overdueText = tester.widget<Text>(find.textContaining('逾期'));
    expect(overdueText.style?.color, AppColors.error);
  });

  testWidgets('completed task title uses completed text token', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TaskCard.fromTask(
            task: Task(
              id: 'task-4',
              userId: 'user-1',
              title: '已完成任务',
              courseName: '生物',
              dueAt: DateTime(2026, 5, 26, 9),
              isCompleted: true,
            ),
            isOverdue: false,
            onTap: () {},
            onCompleteTap: () {},
          ),
        ),
      ),
    );

    final title = tester.widget<Text>(find.text('已完成任务'));
    expect(title.style?.color, AppColors.taskCompletedFg);
    expect(title.style?.decoration, TextDecoration.lineThrough);
  });
}
