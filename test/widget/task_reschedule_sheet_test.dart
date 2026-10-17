import 'package:flutter/cupertino.dart' show CupertinoDatePicker;
import 'package:allflow/features/tasks/presentation/widgets/task_reschedule_sheet.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 10, 11, 9);
  final dueAt = DateTime(2026, 10, 13, 15, 45, 32, 123, 456);

  testWidgets('today and tomorrow keep the task time', (tester) async {
    DateTime? selectedDate;

    await tester.pumpWidget(
      _buildApp(
        onOpen: (context) async {
          selectedDate = await showTaskRescheduleDatePicker(
            context: context,
            taskTitle: '示例任务',
            dueAt: dueAt,
            now: now,
          );
        },
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('task-reschedule-date-2026-10-11')),
    );
    await tester.pumpAndSettle();

    expect(selectedDate, DateTime(2026, 10, 11, 15, 45, 32, 123, 456));

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('task-reschedule-date-2026-10-12')),
    );
    await tester.pumpAndSettle();

    expect(selectedDate, DateTime(2026, 10, 12, 15, 45, 32, 123, 456));
  });

  testWidgets('choosing a day in the next week keeps the task time', (
    tester,
  ) async {
    DateTime? selectedDate;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _buildApp(
        onOpen: (context) async {
          selectedDate = await showTaskRescheduleDatePicker(
            context: context,
            taskTitle: '示例任务',
            dueAt: dueAt,
            now: now,
          );
        },
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('task-reschedule-date-2026-10-14')),
    );
    await tester.pumpAndSettle();

    expect(selectedDate, DateTime(2026, 10, 14, 15, 45, 32, 123, 456));
    expect(tester.takeException(), isNull);
  });

  testWidgets('custom date keeps the task time', (tester) async {
    DateTime? selectedDate;

    await tester.pumpWidget(
      _buildApp(
        onOpen: (context) async {
          selectedDate = await showTaskRescheduleDatePicker(
            context: context,
            taskTitle: '示例任务',
            dueAt: dueAt,
            now: now,
          );
        },
      ),
    );

    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('选择日期').first);
    await tester.pumpAndSettle();
    tester
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(DateTime(2026, 10, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('app-date-time-picker-done')));
    await tester.pumpAndSettle();

    expect(selectedDate, DateTime(2026, 10, 20, 15, 45, 32, 123, 456));
  });
}

Widget _buildApp({required void Function(BuildContext context) onOpen}) {
  return MaterialApp(
    locale: const Locale('zh'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () => onOpen(context),
          child: const Text('打开'),
        ),
      ),
    ),
  );
}
