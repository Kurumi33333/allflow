import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/tasks/domain/task_category.dart';
import 'package:allflow/features/tasks/domain/task_category_presets.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_content.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_schedule_section.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_category_picker_sheet.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const compactViewportSize = Size(390, 844);
  const categoryLayoutEpsilon = 0.1;

  testWidgets('deadline is the primary row above secondary schedule settings',
      (tester) async {
    TaskCategory? picked;
    await tester.pumpWidget(
      _buildHarness(
        Material(
          child: EditTaskScheduleSection(
            isDark: false,
            dueAt: DateTime(2026, 6, 29, 8),
            reminderLeadMinutes: const [0],
            recurrenceRule: null,
            onSetDeadlineDay: (_) {},
            category: TaskCategoryPresets.byKey('health')!,
            onPickCategory: (category) => picked = category,
            onPickDeadline: () {},
            onPickReminders: () {},
            onPickRecurrence: () {},
          ),
        ),
      ),
    );

    final categoryTop = tester.getTopLeft(find.text('任务分类')).dy;
    final deadlineTop = tester.getTopLeft(find.text('截止时间')).dy;
    final categoryIconLeft =
        tester.getTopLeft(find.byIcon(AppTaskCategoryTokens.icon('health'))).dx;
    final deadlineIconLeft = tester
        .getTopLeft(find.byIcon(AppIcons.calendar_today_outlined).first)
        .dx;

    expect(deadlineTop, lessThan(categoryTop));
    expect(
      categoryIconLeft,
      moreOrLessEquals(deadlineIconLeft, epsilon: categoryLayoutEpsilon),
    );

    await tester.tap(find.text('任务分类'));
    await tester.pump();

    expect(picked?.key, 'health');
  });

  testWidgets('quick deadline actions pass local today and tomorrow dates',
      (tester) async {
    await tester.binding.setSurfaceSize(compactViewportSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    DateTime? pickedDay;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);

    await tester.pumpWidget(
      _buildHarness(
        Material(
          child: EditTaskScheduleSection(
            isDark: false,
            dueAt: DateTime(now.year, now.month, now.day + 3, 15, 45),
            reminderLeadMinutes: const [0],
            recurrenceRule: null,
            onSetDeadlineDay: (day) => pickedDay = day,
            onPickDeadline: () {},
            onPickReminders: () {},
            onPickRecurrence: () {},
          ),
        ),
      ),
    );

    final todayButton =
        tester.getRect(find.byKey(const Key('edit-task-quick-date-today')));
    final tomorrowButton =
        tester.getRect(find.byKey(const Key('edit-task-quick-date-tomorrow')));
    expect(todayButton.top, moreOrLessEquals(tomorrowButton.top));
    expect(todayButton.width, lessThan(160));
    expect(tomorrowButton.width, lessThan(160));

    await tester.tap(find.byKey(const Key('edit-task-quick-date-today')));
    expect(pickedDay, today);
    await tester.tap(find.byKey(const Key('edit-task-quick-date-tomorrow')));
    expect(pickedDay, tomorrow);
  });

  testWidgets('deadline marks only incomplete overdue tasks', (tester) async {
    await tester.binding.setSurfaceSize(compactViewportSize);
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final overdueDeadline = DateTime.now().subtract(const Duration(minutes: 1));

    Widget buildSchedule({required bool isCompleted, required DateTime dueAt}) {
      return _buildHarness(
        Material(
          child: EditTaskScheduleSection(
            isDark: false,
            dueAt: dueAt,
            isCompleted: isCompleted,
            reminderLeadMinutes: const [],
            recurrenceRule: null,
            onSetDeadlineDay: (_) {},
            onPickDeadline: () {},
            onPickReminders: () {},
            onPickRecurrence: () {},
          ),
        ),
      );
    }

    await tester.pumpWidget(
      buildSchedule(isCompleted: false, dueAt: overdueDeadline),
    );
    expect(find.byType(AppMetaBadge), findsOneWidget);
    expect(find.text('已逾期'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(AppPressableSurface).first).label,
      contains('已逾期'),
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      buildSchedule(isCompleted: true, dueAt: overdueDeadline),
    );
    expect(find.byType(AppMetaBadge), findsNothing);
    expect(
      tester.getSemantics(find.byType(AppPressableSurface).first).label,
      isNot(contains('已逾期')),
    );

    await tester.pumpWidget(
      buildSchedule(
        isCompleted: false,
        dueAt: DateTime.now().add(const Duration(days: 1)),
      ),
    );
    expect(find.byType(AppMetaBadge), findsNothing);
    expect(tester.takeException(), isNull);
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
      tester.getSize(find.byType(AppBottomSheetScaffold)).width,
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

    final sheetRect = tester.getRect(find.byType(AppBottomSheetScaffold));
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

  testWidgets('task details use one grouped surface and unboxed notes',
      (tester) async {
    final titleController = TextEditingController(text: '检查报告');
    addTearDown(titleController.dispose);

    await tester.pumpWidget(
      _buildHarness(
        SingleChildScrollView(
          child: EditTaskContent(
            task: Task(
              id: 'task-1',
              userId: 'user-1',
              title: '检查报告',
              dueAt: DateTime(2026, 10, 12, 9),
              note: '带上实验数据',
            ),
            isDark: false,
            titleController: titleController,
            dueAt: DateTime(2026, 10, 12, 9),
            reminderLeadMinutes: const [],
            recurrenceRule: null,
            onSetDeadlineDay: (_) {},
            onSave: () {},
            onToggleImportant: () {},
            onToggleCompleted: () {},
            onPickCategory: (_) {},
            onPickDeadline: () {},
            onPickReminders: () {},
            onPickRecurrence: () {},
            onShowSourceText: () {},
            onShowAiRawResponse: () {},
            hasSourceText: false,
            hasAiRawResponse: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EditTaskSectionCard), findsOneWidget);
    expect(find.text('安排'), findsOneWidget);
    expect(find.text('备注'), findsOneWidget);
    expect(find.text('带上实验数据'), findsOneWidget);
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
