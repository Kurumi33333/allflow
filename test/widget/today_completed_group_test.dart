import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_page_tokens.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_completed_group.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('tap completed check icon toggles only', (tester) async {
    var openCount = 0;
    var toggleCount = 0;
    final task = Task(
      id: 'done-1',
      userId: 'user-1',
      title: '吃饭',
      courseName: '学习任务',
      dueAt: DateTime(2026, 5, 28, 9),
      isCompleted: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InboxCompletedGroup(
            tasks: [task],
            onTap: (_) => openCount += 1,
            onCompleteTap: (_, __) => toggleCount += 1,
            onDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('标记为已完成'));
    await tester.pumpAndSettle();

    expect(toggleCount, 1);
    expect(openCount, 0);
  });

  testWidgets('completed task title uses muted completed style',
      (tester) async {
    final task = Task(
      id: 'done-2',
      userId: 'user-1',
      title: '吃饭',
      courseName: '任务分类',
      dueAt: DateTime(2026, 5, 28, 9),
      isCompleted: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InboxCompletedGroup(
            tasks: [task],
            onTap: (_) {},
            onCompleteTap: (_, __) {},
            onDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final title = tester.widget<Text>(find.text('吃饭'));
    expect(
      title.style?.color,
      AppColors.completedText
          .withValues(alpha: InboxPageTokens.completedTitleAlpha),
    );
    expect(title.style?.decoration, TextDecoration.none);
    expect(find.text('任务分类'), findsNothing);
  });

  testWidgets('divider mode omits bottom divider on the last completed row',
      (tester) async {
    final firstTask = Task(
      id: 'done-first',
      userId: 'user-1',
      title: '第一条',
      dueAt: DateTime(2026, 5, 28, 9),
      isCompleted: true,
    );
    final lastTask = Task(
      id: 'done-last',
      userId: 'user-1',
      title: '最后一条',
      dueAt: DateTime(2026, 5, 28, 10),
      isCompleted: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: InboxCompletedGroup(
            tasks: [firstTask, lastTask],
            useGroupCard: false,
            onTap: (_) {},
            onCompleteTap: (_, __) {},
            onDelete: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final surfaces = tester
        .widgetList<Container>(find.byKey(AppSlidableTaskRow.surfaceKey))
        .toList();
    expect(surfaces.length, 2);
    final firstDecoration = surfaces.first.decoration! as BoxDecoration;
    final lastDecoration = surfaces.last.decoration! as BoxDecoration;

    expect(firstDecoration.border?.bottom.color, AppColors.divider);
    expect(lastDecoration.border?.bottom, BorderSide.none);
  });
}
