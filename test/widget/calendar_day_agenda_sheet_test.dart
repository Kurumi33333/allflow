import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_day_agenda_sheet.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows only selected-day tasks and returns task selection',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final selectedDate = DateTime(2026, 10, 11);
    final tasks = [
      Task(
        id: 'selected-day-task',
        userId: 'user-1',
        title: '准备演示',
        dueAt: DateTime(2026, 10, 11, 9, 30),
      ),
      Task(
        id: 'other-day-task',
        userId: 'user-1',
        title: '其他日期任务',
        dueAt: DateTime(2026, 10, 12, 9),
      ),
    ];
    CalendarDayAgendaResult? result;

    await tester.pumpWidget(
      _buildApp(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                showAppBottomSheet<CalendarDayAgendaResult>(
                  context: context,
                  builder: (_) => CalendarDayAgendaSheet(
                    date: selectedDate,
                    now: DateTime(2026, 10, 11, 8),
                    tasks: tasks,
                    canCreateTask: true,
                  ),
                ).then((value) => result = value);
              },
              child: const Text('Open agenda'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open agenda'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.text('准备演示'), findsOneWidget);
    expect(find.text('其他日期任务'), findsNothing);
    await tester.tap(find.byKey(
      CalendarDayAgendaSheet.taskKey('selected-day-task'),
    ));
    await tester.pumpAndSettle();

    expect(result?.task?.id, 'selected-day-task');
    expect(tester.takeException(), isNull);
  });

  testWidgets('returns the tapped hour when creating from an open slot',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final selectedDate = DateTime(2026, 10, 11);
    CalendarDayAgendaResult? result;

    await tester.pumpWidget(
      _buildApp(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                showAppBottomSheet<CalendarDayAgendaResult>(
                  context: context,
                  builder: (_) => CalendarDayAgendaSheet(
                    date: selectedDate,
                    now: DateTime(2026, 10, 10),
                    tasks: const [],
                    canCreateTask: true,
                  ),
                ).then((value) => result = value);
              },
              child: const Text('Open agenda'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open agenda'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(
      find.byKey(CalendarDayAgendaSheet.addTaskKey(15)),
    );
    await tester.tap(find.byKey(CalendarDayAgendaSheet.addTaskKey(15)));
    await tester.pumpAndSettle();

    expect(result?.createAt, DateTime(2026, 10, 11, 15));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shared agenda task returns its shared task identity', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final selectedDate = DateTime(2026, 10, 11);
    final sharedTask = SharedTask(
      id: 'shared-agenda-task',
      title: '准备协作汇报',
      spaceId: 'space-1',
      spaceName: '项目组',
      dueAt: DateTime(2026, 10, 11, 9, 30),
      createdBy: 'owner-id',
      assigneeId: 'current-user',
    );
    CalendarDayAgendaResult? result;

    await tester.pumpWidget(
      _buildApp(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                showAppBottomSheet<CalendarDayAgendaResult>(
                  context: context,
                  builder: (_) => CalendarDayAgendaSheet(
                    date: selectedDate,
                    now: DateTime(2026, 10, 10),
                    tasks: const [],
                    sharedTasks: [sharedTask],
                    canCreateTask: false,
                  ),
                ).then((value) => result = value);
              },
              child: const Text('Open shared agenda'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open shared agenda'));
    await tester.pumpAndSettle();

    expect(find.text('准备协作汇报'), findsOneWidget);
    expect(find.text('项目组'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(CalendarDayAgendaSheet.taskKey(sharedTask.id)),
    );
    await tester.tap(
      find.byKey(CalendarDayAgendaSheet.taskKey(sharedTask.id)),
    );
    await tester.pumpAndSettle();

    expect(result?.sharedTask?.id, sharedTask.id);
    expect(result?.task, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders agenda tasks in the dark theme', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildApp(
        CalendarDayAgendaSheet(
          date: DateTime(2026, 10, 11),
          now: DateTime(2026, 10, 10),
          tasks: [
            Task(
              id: 'dark-agenda-task',
              userId: 'user-1',
              title: '查看演示文稿',
              dueAt: DateTime(2026, 10, 11, 9, 30),
            ),
          ],
          canCreateTask: true,
        ),
        theme: AppTheme.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('查看演示文稿'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _buildApp(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    locale: const Locale('zh', 'CN'),
    theme: theme ?? AppTheme.light,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
}
