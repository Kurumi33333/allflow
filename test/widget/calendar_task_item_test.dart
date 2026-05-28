import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_task_item.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('keeps course label and time visible', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskItem(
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
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('完成作业'), findsOneWidget);
    expect(find.text('高等数学'), findsOneWidget);
    expect(find.textContaining('18:00'), findsOneWidget);
  });

  testWidgets('tapping done button triggers complete callback only',
      (tester) async {
    var openCount = 0;
    var completeCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskItem(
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

  testWidgets('overdue task card uses red tinted background', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskItem(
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
      AppColors.errorSoft.withValues(alpha: 0.6),
    );
  });
}
