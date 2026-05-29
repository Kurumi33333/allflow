import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_buckets.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('load more uses shared button and expands completed tasks',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final completedTasks = List.generate(
      6,
      (index) => Task(
        id: 'completed-$index',
        userId: 'user-1',
        title: '已完成任务$index',
        dueAt: now.subtract(Duration(days: index)),
        isCompleted: true,
        status: TaskStatus.completed,
        completedAt: now.subtract(Duration(hours: index)),
        updatedAt: now.subtract(Duration(hours: index)),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                pending: const [],
                completed: completedTasks,
                pendingGroups: const <PendingTimeGroup>[],
                now: now,
                onTaskOpen: (_) {},
                onTaskComplete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppButton), findsOneWidget);
    expect(find.text('查看更多'), findsOneWidget);
    expect(find.text('已完成任务5'), findsNothing);

    await tester.tap(find.text('查看更多'));
    await tester.pumpAndSettle();

    expect(find.text('已完成任务5'), findsOneWidget);
  });
}
