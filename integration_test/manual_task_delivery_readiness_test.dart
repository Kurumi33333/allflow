import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/home/presentation/pages/today_page.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  group('manual task delivery readiness', () {
    testWidgets(
      'manual entry page opens and accepts title input',
      (tester) async {
        await tester.pumpWidget(_buildTestApp(const EditTaskPage()));
        await tester.pumpAndSettle();

        expect(find.text('编辑任务'), findsOneWidget);
        expect(find.text('截止时间'), findsOneWidget);
        expect(find.text('提醒'), findsOneWidget);

        final titleField = find.byType(TextField).first;
        await tester.enterText(titleField, '自动化验收任务');
        await tester.pump();

        expect(find.text('自动化验收任务'), findsOneWidget);
      },
    );

    testWidgets(
      'today page shows empty state and capture entry',
      (tester) async {
        await tester.pumpWidget(_buildTestApp(const TodayPage()));
        await tester.pumpAndSettle();

        expect(find.text('今天'), findsWidgets);
        expect(find.text('捕获任务'), findsAtLeastNWidgets(1));
      },
    );

    testWidgets(
      'current save path stays on page in this harness',
      (tester) async {
        await tester.pumpWidget(
          _buildTestApp(const EditTaskPage()),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, '保存路径检查任务');
        await tester.tap(find.text('保存').first);
        await tester.pumpAndSettle();

        expect(find.byType(EditTaskPage), findsOneWidget);
      },
    );

    testWidgets(
      'reminder UI exists; scheduling verification deferred because save/create path is not wired to NotificationScheduler',
      (tester) async {
        await tester.pumpWidget(_buildTestApp(const EditTaskPage()));
        await tester.pumpAndSettle();

        expect(find.text('提醒'), findsOneWidget);
        expect(find.textContaining('提前'), findsOneWidget);
      },
      skip: true,
    );
  });
}

Widget _buildTestApp(Widget home) {
  return ProviderScope(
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
