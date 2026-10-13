import 'dart:async';

import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/notifications/data/reminder_repository.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/domain/task_recurrence_rule.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_reminder_picker.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_recurrence_picker.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_schedule_section.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/models/reminder.dart';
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
  testWidgets('unchanged task editor closes without an unsaved prompt',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        db,
        _taskEditorLauncher(_task('task-clean-close')),
      ),
    );
    await tester.tap(find.byKey(const Key('open-task-editor')));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();

    expect(find.byType(EditTaskPage), findsNothing);
    expect(find.text('打开编辑器'), findsOneWidget);
    expect(find.text('放弃未保存的更改？'), findsNothing);
  });

  testWidgets('toolbar and system back guard unsaved title edits',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        db,
        _taskEditorLauncher(_task('task-unsaved-title')),
      ),
    );
    await tester.tap(find.byKey(const Key('open-task-editor')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '修改后的标题');
    await tester.pump();

    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.text('放弃未保存的更改？'), findsOneWidget);
    expect(find.text('继续编辑'), findsOneWidget);
    expect(find.text('放弃更改'), findsOneWidget);

    await tester.tap(find.text('继续编辑'));
    await tester.pumpAndSettle();
    expect(find.byType(EditTaskPage), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('放弃未保存的更改？'), findsOneWidget);

    await tester.tap(find.text('放弃更改'));
    await tester.pumpAndSettle();
    expect(find.byType(EditTaskPage), findsNothing);
    expect(find.text('打开编辑器'), findsOneWidget);
  });

  testWidgets('reverting a task property clears the unsaved warning',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        db,
        _taskEditorLauncher(_task('task-revert-change')),
      ),
    );
    await tester.tap(find.byKey(const Key('open-task-editor')));
    await tester.pumpAndSettle();

    final important = find.text('重要');
    await tester.ensureVisible(important);
    await tester.tap(important);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();
    expect(find.text('放弃未保存的更改？'), findsOneWidget);

    await tester.tap(find.text('继续编辑'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(important);
    await tester.tap(important);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();

    expect(find.byType(EditTaskPage), findsNothing);
    expect(find.text('放弃未保存的更改？'), findsNothing);
  });

  testWidgets('saving edited task still closes without discard prompt',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final savedReminderLeadMinutes = Completer<List<int>?>();
    final taskActions = _RecordingTaskActionsNotifier(
      savedReminderLeadMinutes,
    );

    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        db,
        _taskEditorLauncher(_task('task-save-after-edit')),
        overrides: [taskActionsProvider.overrideWith(() => taskActions)],
      ),
    );
    await tester.tap(find.byKey(const Key('open-task-editor')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '已保存的新标题');
    await tester.pump();

    await tester.tap(find.byTooltip('保存'));
    await tester.pumpAndSettle();

    expect(savedReminderLeadMinutes.isCompleted, isTrue);
    expect(find.byType(EditTaskPage), findsNothing);
    expect(find.text('放弃未保存的更改？'), findsNothing);
  });

  testWidgets('saving waits for existing reminders to load before replacing',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final task = _task(
      'task-reminder-load-race',
      dueAt: DateTime.now().add(const Duration(days: 5)),
    );
    final loadGate = Completer<void>();
    final savedReminderLeadMinutes = Completer<List<int>?>();
    final reminderRepository = _DelayedReminderRepository(
      db,
      loadGate.future,
      [
        for (final leadMinutes in const [0, 30, 1440])
          Reminder(
            id: 'reminder-$leadMinutes',
            taskId: task.id,
            userId: task.userId,
            remindAt: task.dueAt.subtract(Duration(minutes: leadMinutes)),
            reminderType: ReminderType.custom,
            notificationId: leadMinutes,
          ),
      ],
    );
    final taskActions = _RecordingTaskActionsNotifier(
      savedReminderLeadMinutes,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          sharedPreferencesProvider.overrideWithValue(prefs),
          reminderRepositoryProvider.overrideWithValue(reminderRepository),
          taskActionsProvider.overrideWith(() => taskActions),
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
          home: EditTaskPage(task: task),
        ),
      ),
    );

    await tester.tap(find.byTooltip('保存'));
    await tester.pump();
    expect(find.byType(EditTaskPage), findsOneWidget);

    loadGate.complete();
    await tester.pumpAndSettle();
    expect(await savedReminderLeadMinutes.future, [0, 30, 1440]);
  });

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

  testWidgets('quick deadline action updates the task date and preserves time',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime.now();
    final originalDueAt = DateTime(now.year, now.month, now.day + 3, 15, 45);
    final expectedDueAt = DateTime(now.year, now.month, now.day + 1, 15, 45);
    await tester.pumpWidget(
      _buildTestApp(
        prefs,
        db,
        EditTaskPage(
          task: _task('task-quick-date', dueAt: originalDueAt),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final quickTomorrow =
        find.byKey(const Key('edit-task-quick-date-tomorrow'));
    await tester.ensureVisible(quickTomorrow);
    await tester.tap(quickTomorrow);
    await tester.pumpAndSettle();

    expect(
      find.text(formatTaskSubtitle(expectedDueAt, now: now)),
      findsOneWidget,
    );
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

    await _tapReminder(tester);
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

    await _tapReminder(tester);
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

    await _tapReminder(tester);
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

    await _tapReminder(tester);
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

    await _tapReminder(tester);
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

    await _tapReminder(tester);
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

  testWidgets('edit task reminder explains when a past deadline blocks alerts',
      (tester) async {
    await tester.pumpWidget(
      _buildBareTestApp(
        Builder(
          builder: (context) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(
                  label: '打开过期提醒',
                  onPressed: () => showEditTaskReminderPicker(
                    context: context,
                    dueAt: DateTime.now().subtract(const Duration(minutes: 1)),
                    initialLeadMinutes: const [],
                  ),
                ),
                AppButton(
                  label: '打开正常提醒',
                  onPressed: () => showEditTaskReminderPicker(
                    context: context,
                    dueAt: DateTime.now().add(const Duration(days: 2)),
                    initialLeadMinutes: const [],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('打开过期提醒'));
    await tester.pumpAndSettle();
    final pastDueSheetHeight = tester
        .getSize(find.byKey(const Key('edit-task-reminder-sheet')))
        .height;

    expect(
      find.text('截止时间已过，无法设置提前提醒。调整截止时间后即可添加。'),
      findsOneWidget,
    );
    expect(find.byType(CupertinoPicker), findsNothing);
    expect(find.widgetWithText(AppButton, '添加'), findsNothing);
    expect(find.widgetWithText(AppButton, '完成'), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, '完成'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('打开正常提醒'));
    await tester.pumpAndSettle();

    final futureSheetHeight = tester
        .getSize(find.byKey(const Key('edit-task-reminder-sheet')))
        .height;
    expect(futureSheetHeight, greaterThan(pastDueSheetHeight));
    expect(find.byType(CupertinoPicker), findsOneWidget);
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

    await _tapReminder(tester);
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

    await _tapReminder(tester);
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

    await _tapReminder(tester);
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
          onSetDeadlineDay: (_) {},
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

class _DelayedReminderRepository extends ReminderRepository {
  _DelayedReminderRepository(
    super._db,
    this._loadGate,
    this._reminders,
  );

  final Future<void> _loadGate;
  final List<Reminder> _reminders;

  @override
  Future<List<Reminder>> getByTaskId(String taskId) async {
    await _loadGate;
    return _reminders;
  }
}

class _RecordingTaskActionsNotifier extends TaskActionsNotifier {
  _RecordingTaskActionsNotifier(this._savedReminderLeadMinutes);

  final Completer<List<int>?> _savedReminderLeadMinutes;

  @override
  void build() {}

  @override
  Future<void> updateTask(
    Task task, {
    Iterable<int>? reminderLeadMinutes,
    void Function()? onReminderSchedulingFailed,
  }) async {
    _savedReminderLeadMinutes.complete(reminderLeadMinutes?.toList());
  }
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

Widget _buildTestApp(
  SharedPreferences prefs,
  AppDatabase db,
  Widget home, {
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appDatabaseProvider.overrideWithValue(db),
      ...overrides,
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

Widget _taskEditorLauncher(Task task) {
  return Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          key: const Key('open-task-editor'),
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => EditTaskPage(task: task),
            ),
          ),
          child: const Text('打开编辑器'),
        ),
      ),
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

Future<void> _tapReminder(WidgetTester tester) async {
  final reminder = find.text('提醒');
  await tester.ensureVisible(reminder);
  await tester.pumpAndSettle();
  await tester.tap(reminder);
}
