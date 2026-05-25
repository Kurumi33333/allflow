import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_month_grid.dart';
import 'package:allflow/features/capture/presentation/pages/ocr_preview_page.dart';
import 'package:allflow/features/home/presentation/widgets/today_dashboard_card.dart';
import 'package:allflow/features/home/presentation/widgets/today_pending_banner.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_draft_card.dart';
import 'package:allflow/features/tasks/presentation/widgets/review_drafts_source_summary.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('approved AppCard-backed non-task surfaces use AppRadius.sm', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestApp(
        ListView(
          children: [
            CalendarMonthGrid(
              visibleMonth: DateTime(2026, 5),
              selectedDate: DateTime(2026, 5, 20),
              today: DateTime(2026, 5, 22),
              localeTag: 'zh-CN',
              taskCounts: const {},
              isExpanded: false,
              onSelectDate: (_) {},
              onMonthChanged: (_) {},
              onToggleExpanded: () {},
            ),
            const TodayDashboardCard(
              displayName: '小明',
              todayPendingCount: 3,
              sharedCount: 1,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<AppCard>(
        find.descendant(
          of: find.byType(CalendarMonthGrid),
          matching: find.byType(AppCard),
        ),
      ).borderRadius,
      AppRadius.sm,
    );
    expect(
      tester.widget<AppCard>(
        find.descendant(
          of: find.byType(TodayDashboardCard),
          matching: find.byType(AppCard),
        ),
      ).borderRadius,
      AppRadius.sm,
    );
  });

  testWidgets('approved standalone non-task card surfaces still track Task 2', (
    tester,
  ) async {
    final task = Task(
      id: 'task-1',
      userId: 'user-1',
      title: '准备课程汇报',
      courseName: '软件工程',
      dueAt: DateTime(2026, 5, 23, 10, 30),
    );

    await tester.pumpWidget(
      _buildTestApp(
        ListView(
          children: [
            const AppEmptyState(
              icon: Icons.inbox_outlined,
              message: '暂无任务',
            ),
            const EditTaskSectionCard(
              isDark: false,
              child: SizedBox(height: 24),
            ),
            ReviewDraftCard(
              task: task,
              isDark: false,
              confidence: '高置信度',
              confidenceColor: Colors.blue,
              onDelete: () {},
              onToggleImportant: (_) {},
              onOpen: () {},
              onPickDate: () {},
              onPickTime: () {},
            ),
            const ReviewDraftsSourceSummary(
              isDark: false,
              title: '原文',
              sourceText: '请明天下午三点前提交作业',
            ),
            TodayPendingBanner(
              count: 2,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      _firstBorderedDecoration(tester, find.byType(AppEmptyState)).borderRadius,
      BorderRadius.circular(AppRadius.sm),
    );
    expect(
      _firstBorderedDecoration(tester, find.byType(EditTaskSectionCard))
          .borderRadius,
      BorderRadius.circular(AppRadius.sm),
    );
    expect(
      _firstBorderedDecoration(tester, find.byType(ReviewDraftCard)).borderRadius,
      BorderRadius.circular(AppRadius.sm),
    );
    expect(
      _firstDecoration(tester, find.byType(ReviewDraftsSourceSummary))
          .borderRadius,
      BorderRadius.circular(AppRadius.sm),
    );
    expect(
      _firstBorderedDecoration(tester, find.byType(TodayPendingBanner))
          .borderRadius,
      BorderRadius.circular(AppRadius.sm),
    );
  });

  testWidgets('ocr preview card surfaces still track Task 2', (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        const OcrPreviewPage(
          imagePath: 'missing-image.png',
          ocrText: '识别出的文本',
        ),
      ),
    );
    await tester.pumpAndSettle();

    final clip = tester.widget<ClipRRect>(find.byType(ClipRRect).first);
    expect(clip.borderRadius, BorderRadius.circular(AppRadius.sm));

    final borderedPanels = _decorationsIn(tester, find.byType(OcrPreviewPage))
        .where((decoration) => decoration.border != null)
        .toList();
    expect(borderedPanels, isNotEmpty);
    expect(
      borderedPanels.first.borderRadius,
      BorderRadius.circular(AppRadius.sm),
    );
  });
}

Widget _buildTestApp(Widget child) {
  return MaterialApp(
    locale: const Locale('zh', 'CN'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );
}

List<BoxDecoration> _decorationsIn(WidgetTester tester, Finder scope) {
  return tester
      .widgetList<Container>(
        find.descendant(of: scope, matching: find.byType(Container)),
      )
      .map((container) => container.decoration)
      .whereType<BoxDecoration>()
      .toList();
}

BoxDecoration _firstDecoration(WidgetTester tester, Finder scope) {
  return _decorationsIn(tester, scope).first;
}

BoxDecoration _firstBorderedDecoration(WidgetTester tester, Finder scope) {
  return _decorationsIn(tester, scope)
      .firstWhere((decoration) => decoration.border != null);
}
