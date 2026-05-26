import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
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
    testWidgets('renders dashboard card', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const TodayPage()),
      );
      await tester.pump();
      expect(find.textContaining('Hi,'), findsOneWidget);
      expect(find.text('今日任务'), findsWidgets);
      expect(find.text('共享任务'), findsWidgets);
      expect(find.byType(AnimatedContainer), findsWidgets);
    });

    testWidgets('shows capture pill button', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const TodayPage()),
      );
      await tester.pump();
      expect(find.text('AI 捕获'), findsOneWidget);
    });

    testWidgets('shows progress and sections', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const TodayPage()),
      );
      await tester.pump();
      expect(find.text('今日进度'), findsOneWidget);
      expect(find.text('即将到来'), findsOneWidget);
      expect(find.text('已完成'), findsOneWidget);
      expect(find.text('已逾期'), findsOneWidget);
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
