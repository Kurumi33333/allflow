import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_week_overview.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows seven day workload and opens the selected date', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 29, 12);
    final tasks = [
      Task(
        id: 'today',
        userId: 'user-1',
        title: '今天的任务',
        dueAt: DateTime(2026, 12, 29, 16),
      ),
      Task(
        id: 'tomorrow',
        userId: 'user-1',
        title: '明天的任务',
        dueAt: DateTime(2027, 1, 1, 16),
      ),
      Task(
        id: 'completed-tomorrow',
        userId: 'user-1',
        title: '已完成任务',
        dueAt: DateTime(2027, 1, 1, 17),
        isCompleted: true,
      ),
    ];
    DateTime? openedDate;
    var weeklyReviewOpened = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: InboxWeekOverview(
              tasks: tasks,
              now: now,
              onDateTap: (date) => openedDate = date,
              onWeeklyReview: () => weeklyReviewOpened = true,
            ),
          ),
        ),
      ),
    );

    expect(find.text('接下来 7 天'), findsOneWidget);
    // The window starts tomorrow: today's task and completed tasks are excluded.
    expect(find.text('1 项任务'), findsOneWidget);
    final targetDayKey = const ValueKey('inbox-week-day-2027-1-1');
    expect(find.byKey(targetDayKey), findsNothing);
    expect(
        find.byKey(const ValueKey('inbox-week-review-action')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('inbox-week-overview-toggle')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('inbox-week-count-2027-1-1')),
        findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('inbox-week-count-2027-1-1')),
          )
          .data,
      '1',
    );

    await tester.tap(find.byKey(targetDayKey));

    expect(openedDate, DateTime(2027, 1, 1));

    await tester.tap(find.byKey(const ValueKey('inbox-week-review-action')));
    expect(weeklyReviewOpened, isTrue);
  });
}
