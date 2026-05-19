import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/home/presentation/pages/today_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAppDatabase extends AppDatabase {
  @override
  Future<void> close() async {}
}

void main() {
  group('TodayPage', () {
    testWidgets('renders without crashing', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const TodayPage()),
      );
      await tester.pump();
      expect(find.byType(TodayPage), findsOneWidget);
    });

    testWidgets('shows today section header', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const TodayPage()),
      );
      await tester.pump();
      expect(find.text('今天'), findsWidgets);
    });

    testWidgets('shows floating action button', (tester) async {
      await tester.pumpWidget(
        _buildTestApp(const TodayPage()),
      );
      await tester.pump();
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });
  });
}

Widget _buildTestApp(Widget home) {
  return ProviderScope(
    overrides: [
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
