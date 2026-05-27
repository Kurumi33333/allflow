import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/home/presentation/pages/today_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAppDatabase extends AppDatabase {
  @override
  Future<void> close() async {}
}

late SharedPreferences _prefs;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  group('TodayPage', () {
    testWidgets('renders today header', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const TodayPage()),
      );
      await tester.pump();
      expect(find.textContaining('Hi,'), findsOneWidget);
      expect(find.text('今日任务'), findsWidgets);
      expect(find.text('共享任务'), findsWidgets);
    });

    testWidgets('does not show removed tasks header and ai capture entry', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const TodayPage()),
      );
      await tester.pump();
      expect(find.text('任务列表'), findsNothing);
      expect(find.text('AI 捕获'), findsNothing);
    });

    testWidgets('shows progress and sections', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const TodayPage()),
      );
      await tester.pump();
      expect(find.text('今日进度'), findsOneWidget);
      expect(find.text('已完成'), findsOneWidget);
      expect(find.text('暂无逾期和即将到来的任务'), findsNothing);
    });

    testWidgets('uses one controlled top inset below the glass app bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        _buildTestApp(const TodayPage()),
      );
      await tester.pump();

      final contentPadding = tester.widget<SliverPadding>(
        find.byWidgetPredicate(
          (widget) =>
              widget is SliverPadding &&
              widget.padding ==
                  const EdgeInsets.fromLTRB(
                    AppSpacing.pageHorizontal,
                    kToolbarHeight - AppSpacing.todayTopContentOverlap,
                    AppSpacing.pageHorizontal,
                    AppSpacing.todayCaptureScrollBottom,
                  ),
        ),
      );

      expect(contentPadding.padding, isA<EdgeInsets>());
    });

    testWidgets('removes automatic scroll view top padding', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          MediaQuery(
            data: const MediaQueryData(
              padding: EdgeInsets.only(top: 24),
            ),
            child: const TodayPage(),
          ),
        ),
      );
      await tester.pump();

      final scrollContext = tester.element(find.byType(CustomScrollView));
      expect(MediaQuery.paddingOf(scrollContext).top, 0);

      final contentPadding = tester.widget<SliverPadding>(
        find.byWidgetPredicate(
          (widget) =>
              widget is SliverPadding &&
              widget.padding ==
                  const EdgeInsets.fromLTRB(
                    AppSpacing.pageHorizontal,
                    24 + kToolbarHeight - AppSpacing.todayTopContentOverlap,
                    AppSpacing.pageHorizontal,
                    AppSpacing.todayCaptureScrollBottom,
                  ),
        ),
      );
      expect(contentPadding.padding, isA<EdgeInsets>());
    });
  });
}

Widget _buildTestApp(Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
      appDatabaseProvider.overrideWithValue(_FakeAppDatabase()),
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
      builder: (context, child) {
        context.l10n;
        return child!;
      },
    ),
  );
}
