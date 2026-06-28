import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_title_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_category_picker_sheet.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const compactViewportSize = Size(390, 844);
  const categoryLayoutEpsilon = 0.1;

  testWidgets('edit task category row appears below completed switch',
      (tester) async {
    await tester.pumpWidget(
      _buildHarness(
        Material(
          child: EditTaskPropertiesSection(
            isDark: false,
            task: Task(
              id: 'category-order-task',
              userId: 'user-1',
              title: '分类顺序',
              dueAt: DateTime(2026, 6, 29),
              courseName: '学习',
            ),
            onToggleImportant: () {},
            onToggleCompleted: () {},
            onPickCategory: (_) {},
          ),
        ),
      ),
    );

    final importantTop = tester.getTopLeft(find.text('重要')).dy;
    final completedTop = tester.getTopLeft(find.text('已完成')).dy;
    final categoryTop = tester.getTopLeft(find.text('任务分类')).dy;

    expect(importantTop, lessThan(completedTop));
    expect(completedTop, lessThan(categoryTop));
  });

  testWidgets('category picker uses semantic circle icon options',
      (tester) async {
    await tester.binding.setSurfaceSize(compactViewportSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    TaskCategory? picked;
    await tester.pumpWidget(
      _buildHarness(
        Builder(
          builder: (context) => AppButton(
            label: '打开分类',
            expand: false,
            onPressed: () async {
              picked = await showTaskCategoryPickerSheet(
                context: context,
                selected: TaskCategoryPresets.byKey('study')!,
              );
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开分类'));
    await tester.pumpAndSettle();

    expect(find.byType(AppChip), findsNothing);
    expect(find.text('学习'), findsOneWidget);
    expect(
      tester.getSize(find.byType(BottomSheet)).width,
      moreOrLessEquals(
        tester.getSize(find.byType(Scaffold)).width,
        epsilon: precisionErrorTolerance,
      ),
    );

    final studyIconContainer = tester.widget<Container>(
      find
          .ancestor(
            of: find.byIcon(AppTaskCategoryTokens.icon('study')).first,
            matching: find.byType(Container),
          )
          .first,
    );
    final decoration = studyIconContainer.decoration as ShapeDecoration;
    expect(decoration.shape, isA<CircleBorder>());
    expect(decoration.color, isNot(AppColors.primaryLight));

    final sheetRect = tester.getRect(find.byType(BottomSheet));
    final studyIconRect = tester.getRect(_categoryIconContainer('study'));
    final workIconRect = tester.getRect(_categoryIconContainer('work'));
    final lifeIconRect = tester.getRect(_categoryIconContainer('life'));
    final healthIconRect = tester.getRect(_categoryIconContainer('health'));
    final shoppingIconRect = tester.getRect(_categoryIconContainer('shopping'));
    final travelIconRect = tester.getRect(_categoryIconContainer('travel'));
    final financeIconRect = tester.getRect(_categoryIconContainer('finance'));
    final otherIconRect = tester.getRect(_categoryIconContainer('other'));

    expect(
      studyIconRect.left - sheetRect.left,
      moreOrLessEquals(
        sheetRect.right - healthIconRect.right,
        epsilon: categoryLayoutEpsilon,
      ),
    );
    expect(
      shoppingIconRect.left,
      moreOrLessEquals(studyIconRect.left, epsilon: categoryLayoutEpsilon),
    );
    expect(
      travelIconRect.left,
      moreOrLessEquals(workIconRect.left, epsilon: categoryLayoutEpsilon),
    );
    expect(
      financeIconRect.left,
      moreOrLessEquals(lifeIconRect.left, epsilon: categoryLayoutEpsilon),
    );
    expect(
      otherIconRect.left,
      moreOrLessEquals(healthIconRect.left, epsilon: categoryLayoutEpsilon),
    );

    await tester.tap(find.text('工作'));
    await tester.pumpAndSettle();

    expect(picked?.key, 'work');
  });
}

Widget _buildHarness(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('zh', 'CN'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: Center(child: child)),
  );
}

Finder _categoryIconContainer(String categoryKey) {
  return find
      .ancestor(
        of: find.byIcon(AppTaskCategoryTokens.icon(categoryKey)).first,
        matching: find.byType(Container),
      )
      .first;
}
