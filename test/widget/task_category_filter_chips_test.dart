import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_category_filter_chips.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('category filter uses app chips and emits selected category',
      (tester) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: TaskCategoryFilterChips(
            selectedKey: TaskCategoryPresets.allKey,
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );

    expect(find.byType(AppChip), findsNWidgets(9));
    expect(find.text('全部'), findsOneWidget);
    expect(find.text('学习'), findsOneWidget);

    await tester.tap(find.text('工作'));
    await tester.pump();

    expect(selected, 'work');
  });
}
