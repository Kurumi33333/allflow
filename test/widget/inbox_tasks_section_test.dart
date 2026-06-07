import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('marks pulled shared tasks in inbox task rows', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                now: DateTime(2026, 5, 31),
                pending: [
                  Task(
                    id: 'inbox-shared-task',
                    userId: 'user-1',
                    title: '协同作业',
                    dueAt: DateTime(2026, 5, 31, 16),
                    sharedTaskId: 'shared-task-1',
                    spaceId: 'space-1',
                  ),
                  Task(
                    id: 'inbox-normal-task',
                    userId: 'user-1',
                    title: '个人作业',
                    dueAt: DateTime(2026, 5, 31, 18),
                  ),
                ],
                completed: const [],
                onTaskOpen: (_) {},
                onTaskComplete: (_, __) {},
                onTaskDelete: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('协同任务'), findsOneWidget);
  });
}
