import 'package:allflow/features/home/presentation/widgets/inbox_page_sections.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
import 'package:allflow/shared/widgets/app_task_list_motion_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:motor/motor.dart';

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

    expect(find.byType(AppMotionReveal), findsWidgets);
    expect(find.byType(AppTaskListMotionItem), findsWidgets);
    expect(find.text('查看更多'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
    expect(find.text('查看更多'), findsOneWidget);
    expect(find.text('已完成任务5'), findsNothing);
    expect(find.text('更早'), findsNothing);
    expect(find.byType(DecoratedSliver), findsOneWidget);

    await tester.tap(find.text('查看更多'));
    await tester.pumpAndSettle();

    expect(find.text('已完成任务5'), findsOneWidget);
  });

  testWidgets('pending tasks render as one flat list without bucket headings',
      (tester) async {
    final now = DateTime(2026, 5, 29, 12);
    final pendingTasks = <Task>[
      Task(
        id: 'later',
        userId: 'user-1',
        title: '之后任务',
        dueAt: DateTime(2026, 5, 31, 10),
      ),
      Task(
        id: 'today',
        userId: 'user-1',
        title: '今天任务',
        dueAt: DateTime(2026, 5, 29, 9),
      ),
      Task(
        id: 'overdue',
        userId: 'user-1',
        title: '逾期任务',
        dueAt: DateTime(2026, 5, 28, 11),
      ),
    ]..sort((a, b) => a.dueAt.compareTo(b.dueAt));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              InboxTasksSection(
                pending: pendingTasks,
                completed: const [],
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

    expect(find.text('逾期'), findsNothing);
    expect(find.text('今天'), findsNothing);
    expect(find.text('明天'), findsNothing);
    expect(find.text('之后'), findsNothing);

    final titles = tester.widgetList<Text>(
      find.descendant(
        of: find.byType(InboxTasksSection),
        matching: find.byType(Text),
      ),
    );
    final textValues =
        titles.map((item) => item.data).whereType<String>().toList();
    final overdueIndex = textValues.indexOf('逾期任务');
    final todayIndex = textValues.indexOf('今天任务');
    final laterIndex = textValues.indexOf('之后任务');
    expect(overdueIndex, greaterThanOrEqualTo(0));
    expect(todayIndex, greaterThan(overdueIndex));
    expect(laterIndex, greaterThan(todayIndex));
    expect(find.byType(AppTaskListMotionItem), findsNWidgets(3));
  });

  testWidgets('checkbox checkmark animates through motor progress',
      (tester) async {
    var checked = false;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return TextButton(
              onPressed: () => setState(() => checked = !checked),
              child: InboxTaskCheckbox(checked: checked),
            );
          },
        ),
      ),
    );

    await tester.tap(find.byType(TextButton));
    await tester.pump();

    expect(find.byType(InboxTaskCheckbox), findsOneWidget);
    expect(find.byType(SingleMotionBuilder), findsOneWidget);
  });
}
