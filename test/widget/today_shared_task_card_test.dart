import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/home/presentation/widgets/today_shared_task_card.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('uses shared card and spacing tokens', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodaySharedTaskCard(
            task: SharedTask(
              id: 'shared-1',
              title: '小组作业',
              spaceId: 'space-1',
              spaceName: '课程群',
              dueAt: DateTime(2026, 5, 26, 18),
              createdBy: 'user-1',
            ),
            onAdd: () {},
            onIgnore: () {},
          ),
        ),
      ),
    );

    final appCard = tester.widget<AppCard>(find.byType(AppCard));

    expect(
      appCard.margin,
      const EdgeInsets.only(bottom: AppSpacing.md3),
    );
    expect(
      appCard.padding,
      const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md3,
      ),
    );
  });
}
