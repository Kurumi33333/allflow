import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_reminder_picker.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_recurrence_picker.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_schedule_section.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('edit task reminder shows required on-time reminder by default',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'settings.reminder_lead_minutes': <String>['120', '1440'],
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        db,
        EditTaskPage(task: _task('task-no-reminder')),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('准时'), findsOneWidget);
    expect(find.text('提前 2 小时'), findsNothing);
  });

  testWidgets('edit task reminder supports preset selection', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(prefs, db, EditTaskPage(task: _task('task-preset'))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('提醒'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(CupertinoPicker).first,
      const Offset(0, -88),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.textContaining('提前 30 分钟'), findsOneWidget);
  });

  testWidgets('edit task reminder saves default wheel candidate',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(prefs, db, EditTaskPage(task: _task('task-wheel-default'))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('提醒'));
    await tester.pumpAndSettle();

    expect(find.text('准时'), findsWidgets);

    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.text('准时'), findsOneWidget);
  });

  testWidgets('edit task reminder supports on-time preset', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(prefs, db, EditTaskPage(task: _task('task-on-time'))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('提醒'));
    await tester.pumpAndSettle();

    expect(find.text('准时'), findsWidgets);

    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.text('准时'), findsOneWidget);
  });

  testWidgets('edit task reminder updates default chip with wheel position',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(prefs, db, EditTaskPage(task: _task('task-wheel-chip'))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('提醒'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(CupertinoPicker).first,
      const Offset(0, -88),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('提前 30 分钟'), findsOneWidget);
  });

  testWidgets('edit task reminder supports custom time', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(prefs, db, EditTaskPage(task: _task('task-custom'))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('提醒'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('自定义...'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(CupertinoPicker).first,
      const Offset(0, -44 * 44),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.textContaining('提前 45 分钟'), findsOneWidget);
  });

  testWidgets('edit task reminder shows preset wheel before custom action',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(prefs, db, EditTaskPage(task: _task('task-custom-entry'))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('提醒'));
    await tester.pumpAndSettle();

    expect(find.byType(AppSegmentedControl), findsNothing);
    expect(find.text('前5分钟'), findsOneWidget);
    expect(find.text('自定义...'), findsOneWidget);
    expect(find.text('分钟'), findsNothing);
  });

  testWidgets('edit task reminder sheet dismisses on outside tap',
      (tester) async {
    await tester.pumpWidget(
      _buildBareTestApp(
        Builder(
          builder: (context) {
            return AppButton(
              label: '打开提醒',
              onPressed: () => showEditTaskReminderPicker(
                context: context,
                dueAt: DateTime.now().add(const Duration(days: 2)),
                initialLeadMinutes: const [],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('打开提醒'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit-task-reminder-sheet')), findsOneWidget);

    final sheetTop =
        tester.getTopLeft(find.byKey(const Key('edit-task-reminder-sheet'))).dy;
    final pageWidth = tester.getSize(find.byType(Scaffold)).width;

    expect(sheetTop, greaterThan(0));

    await tester.tapAt(Offset(pageWidth / 2, sheetTop / 2));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit-task-reminder-sheet')), findsNothing);
  });

  testWidgets(
      'edit task reminder custom mode keeps sheet height and can return',
      (tester) async {
    await tester.pumpWidget(
      _buildBareTestApp(
        Builder(
          builder: (context) {
            return AppButton(
              label: '打开提醒',
              onPressed: () => showEditTaskReminderPicker(
                context: context,
                dueAt: DateTime.now().add(const Duration(days: 2)),
                initialLeadMinutes: const [],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('打开提醒'));
    await tester.pumpAndSettle();

    final presetHeight = tester
        .getSize(find.byKey(const Key('edit-task-reminder-sheet')))
        .height;
    final presetDoneTop =
        tester.getTopLeft(find.widgetWithText(AppButton, '完成')).dy;

    await tester.tap(find.text('自定义...'));
    await tester.pumpAndSettle();

    expect(find.text('返回预设'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('edit-task-reminder-sheet'))).height,
      presetHeight,
    );
    expect(
      tester.getTopLeft(find.widgetWithText(AppButton, '完成')).dy,
      presetDoneTop,
    );

    await tester.tap(find.text('返回预设'));
    await tester.pumpAndSettle();

    expect(find.text('自定义...'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('edit-task-reminder-sheet'))).height,
      presetHeight,
    );
    expect(
      tester.getTopLeft(find.widgetWithText(AppButton, '完成')).dy,
      presetDoneTop,
    );
  });

  testWidgets('edit task reminder custom mode fits compact height',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 1.2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      _buildBareTestApp(
        Builder(
          builder: (context) {
            return AppButton(
              label: '打开提醒',
              onPressed: () => showEditTaskReminderPicker(
                context: context,
                dueAt: DateTime.now().add(const Duration(days: 2)),
                initialLeadMinutes: const [],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('打开提醒'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('自定义...'));
    await tester.pumpAndSettle();

    final sheetBottom = tester
        .getBottomLeft(find.byKey(const Key('edit-task-reminder-sheet')))
        .dy;
    final doneBottom =
        tester.getBottomLeft(find.widgetWithText(AppButton, '完成')).dy;

    expect(doneBottom, lessThanOrEqualTo(sheetBottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('edit task reminder empty preset opens custom mode directly',
      (tester) async {
    await tester.pumpWidget(
      _buildBareTestApp(
        Builder(
          builder: (context) {
            return AppButton(
              label: '打开过期提醒',
              onPressed: () => showEditTaskReminderPicker(
                context: context,
                dueAt: DateTime.now().subtract(const Duration(minutes: 1)),
                initialLeadMinutes: const [],
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('打开过期提醒'));
    await tester.pumpAndSettle();

    expect(find.text('没有可添加的预设'), findsNothing);
    expect(find.text('分钟'), findsOneWidget);
    expect(find.text('返回预设'), findsNothing);
    final presetHeight = tester
        .getSize(find.byKey(const Key('edit-task-reminder-sheet')))
        .height;

    expect(
      tester.getSize(find.byKey(const Key('edit-task-reminder-sheet'))).height,
      presetHeight,
    );
  });

  testWidgets('edit task reminder disables presets outside task span',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        db,
        EditTaskPage(
          task: _task(
            'task-too-soon',
            dueAt: DateTime.now().add(const Duration(minutes: 20)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('提醒'));
    await tester.pumpAndSettle();

    expect(find.text('前5分钟'), findsOneWidget);
    expect(find.text('前十分钟'), findsOneWidget);
    expect(find.text('前半小时'), findsNothing);
    expect(find.text('截止时间太近'), findsNothing);
  });

  testWidgets('edit task reminder supports multiple selected reminders',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(prefs, db, EditTaskPage(task: _task('task-multiple'))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('提醒'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.text('准时、提前 5 分钟、提前 10 分钟'), findsOneWidget);
  });

  testWidgets('edit task reminder keeps required on-time reminder',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(prefs, db, EditTaskPage(task: _task('task-remove'))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('提醒'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('添加'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('删除准时'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(find.textContaining('准时'), findsOneWidget);
  });

  testWidgets('edit task schedule section shows recurrence summary',
      (tester) async {
    await tester.pumpWidget(
      _buildBareTestApp(
        EditTaskScheduleSection(
          isDark: false,
          dueAt: DateTime(2026, 6, 29, 8),
          reminderLeadMinutes: const [0],
          recurrenceRule: TaskRecurrenceRule.weekly(),
          onPickDeadline: () {},
          onPickReminders: () {},
          onPickRecurrence: () {},
        ),
      ),
    );

    expect(find.text('重复'), findsOneWidget);
    expect(find.text('每周'), findsOneWidget);
  });

  testWidgets('edit task recurrence picker uses segmented choices',
      (tester) async {
    final selected = await _pickRecurrence(
      tester,
      initialRule: TaskRecurrenceRule.weekly(),
    );

    expect(find.byType(AppChip), findsNothing);
    expect(selected?.rule?.type, TaskRecurrenceType.weekly);
  });

  testWidgets('edit task recurrence picker supports preset choices',
      (tester) async {
    final cases = <({String label, TaskRecurrenceRule? expected})>[
      (label: '每天', expected: TaskRecurrenceRule.daily()),
      (label: '每周', expected: TaskRecurrenceRule.weekly()),
      (label: '每月', expected: TaskRecurrenceRule.monthly()),
      (label: '不重复', expected: null),
    ];

    for (final item in cases) {
      final selected = await _pickRecurrence(
        tester,
        initialRule: TaskRecurrenceRule.daily(),
        tapLabel: item.label,
      );

      expect(selected?.rule?.type, item.expected?.type);
      expect(selected?.rule?.interval, item.expected?.interval);
      expect(selected?.rule?.unit, item.expected?.unit);
    }
  });

  testWidgets('edit task recurrence picker reveals custom controls',
      (tester) async {
    TaskRecurrenceSelection? selected;
    await tester.pumpWidget(
      _buildBareTestApp(
        Builder(
          builder: (context) {
            return AppButton(
              label: '打开重复',
              onPressed: () async {
                selected = await showEditTaskRecurrencePicker(
                  context: context,
                  initialRule: null,
                );
              },
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('打开重复'));
    await tester.pumpAndSettle();

    expect(find.byType(AppChip), findsNothing);
    expect(
      find.byKey(const Key('edit-task-recurrence-custom-wheel-row')),
      findsNothing,
    );

    await tester.tap(find.text('自定义'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('edit-task-recurrence-custom-wheel-row')),
      findsOneWidget,
    );
    expect(find.byType(CupertinoPicker), findsNWidgets(2));
    expect(_segmentedControls(), findsOneWidget);

    await tester.drag(find.byType(CupertinoPicker).first, const Offset(0, -44));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CupertinoPicker).last, const Offset(0, -44));
    await tester.pumpAndSettle();
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();

    expect(selected?.rule?.type, TaskRecurrenceType.custom);
    expect(selected?.rule?.interval, 3);
    expect(selected?.rule?.unit, TaskRecurrenceUnit.week);
  });

  testWidgets('edit task recurrence picker lifts sheet for custom mode',
      (tester) async {
    await tester.pumpWidget(
      _buildBareTestApp(
        Builder(
          builder: (context) {
            return AppButton(
              label: '打开重复',
              onPressed: () => showEditTaskRecurrencePicker(
                context: context,
                initialRule: null,
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('打开重复'));
    await tester.pumpAndSettle();

    final compactHeight = tester
        .getSize(find.byKey(const Key('edit-task-recurrence-sheet')))
        .height;

    await tester.tap(find.text('自定义'));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byKey(AppBottomSheetScaffold.heightMotionKey), findsOneWidget);
    expect(
      find.byKey(const Key('edit-task-recurrence-custom-panel-motion')),
      findsOneWidget,
    );

    await tester.pumpAndSettle();

    final customHeight = tester
        .getSize(find.byKey(const Key('edit-task-recurrence-sheet')))
        .height;
    expect(customHeight, greaterThan(compactHeight));

    await tester.tap(find.text('每天'));
    await tester.pumpAndSettle();

    final presetHeight = tester
        .getSize(find.byKey(const Key('edit-task-recurrence-sheet')))
        .height;
    expect(presetHeight, lessThan(customHeight));
    expect(
      find.byKey(const Key('edit-task-recurrence-custom-wheel-row')),
      findsNothing,
    );
  });
}

Task _task(String id, {DateTime? dueAt}) {
  return Task(
    id: id,
    userId: 'user-1',
    title: '提醒任务',
    dueAt: dueAt ?? DateTime.now().add(const Duration(days: 2)),
  );
}

Future<TaskRecurrenceSelection?> _pickRecurrence(
  WidgetTester tester, {
  required TaskRecurrenceRule? initialRule,
  String? tapLabel,
}) async {
  TaskRecurrenceSelection? selected;
  await tester.pumpWidget(
    _buildBareTestApp(
      Builder(
        builder: (context) {
          return AppButton(
            label: '打开重复',
            onPressed: () async {
              selected = await showEditTaskRecurrencePicker(
                context: context,
                initialRule: initialRule,
              );
            },
          );
        },
      ),
    ),
  );

  await tester.tap(find.text('打开重复'));
  await tester.pumpAndSettle();

  expect(find.byKey(const Key('edit-task-recurrence-sheet')), findsOneWidget);
  expect(find.byType(AppChip), findsNothing);

  if (tapLabel != null) {
    await tester.tap(find.text(tapLabel));
    await tester.pumpAndSettle();
  }

  await tester.tap(find.text('完成'));
  await tester.pumpAndSettle();

  return selected;
}

Finder _segmentedControls() {
  return find.byWidgetPredicate((widget) => widget is AppSegmentedControl);
}

Widget _buildTestApp(SharedPreferences prefs, AppDatabase db, Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
    ],
    child: MaterialApp(
      locale: const Locale('zh', 'CN'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    ),
  );
}

Widget _buildBareTestApp(Widget home) {
  return MaterialApp(
    locale: const Locale('zh', 'CN'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: home),
  );
}
