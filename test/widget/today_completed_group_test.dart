import 'package:allflow/features/home/presentation/widgets/inbox_completed_group.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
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
            now: DateTime(2026, 5, 28),
            onTap: (_) => openCount += 1,
            onCompleteTap: (_) => toggleCount += 1,
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(AppIcons.check_rounded));
    await tester.pumpAndSettle();

    expect(toggleCount, 1);
    expect(openCount, 0);
  });

  testWidgets('completed task title uses completed text token', (tester) async {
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
            now: DateTime(2026, 5, 28),
            onTap: (_) {},
            onCompleteTap: (_) {},
          ),
        ),
      ),
    );

    final title = tester.widget<Text>(find.text('吃饭'));
    expect(title.style?.color, AppColors.taskCompletedFg);
    expect(title.style?.decoration, TextDecoration.lineThrough);
    expect(find.text('任务分类'), findsNothing);
  });
}
