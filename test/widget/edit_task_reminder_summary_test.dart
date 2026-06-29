import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_reminder_picker.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_schedule_section.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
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
}

Task _task(String id, {DateTime? dueAt}) {
  return Task(
    id: id,
    userId: 'user-1',
    title: '提醒任务',
    dueAt: dueAt ?? DateTime.now().add(const Duration(days: 2)),
  );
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
