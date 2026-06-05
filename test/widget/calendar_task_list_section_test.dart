import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_task_list_section.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_completed_group.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('renders completed tasks with today completed group style',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 27),
            tasks: [
              Task(
                id: 'done-1',
                userId: 'user-1',
                title: '拉屎',
                courseName: '学习任务',
                dueAt: DateTime(2026, 5, 27, 9),
                isCompleted: true,
              ),
              Task(
                id: 'done-2',
                userId: 'user-1',
                title: '起床',
                courseName: '学习任务',
                dueAt: DateTime(2026, 5, 27, 17),
                isCompleted: true,
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    expect(find.byType(InboxCompletedGroup), findsOneWidget);
    expect(find.byType(InboxCard), findsNothing);
    expect(find.byType(InboxTaskRow), findsNWidgets(2));
  });

  testWidgets('renders pending tasks with inbox task row style',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CalendarTaskListSection(
            now: DateTime(2026, 5, 27),
            tasks: [
              Task(
                id: 'pending-1',
                userId: 'user-1',
                title: '交作业',
                courseName: '学习任务',
                dueAt: DateTime(2026, 5, 27, 9),
              ),
            ],
            onTaskTap: (_) {},
            onTaskCompleteTap: (_, __) {},
          ),
        ),
      ),
    );
    await tester.pump(AppMotion.taskStateFade);

    expect(find.byType(InboxTaskRow), findsOneWidget);
    expect(find.byType(InboxCard), findsNothing);
    expect(find.byType(InboxCompletedGroup), findsNothing);
  });
}
