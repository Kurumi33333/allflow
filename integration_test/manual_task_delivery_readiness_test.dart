import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  late AppDatabase database;
  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('manual task delivery readiness', () {
    testWidgets(
      'manual entry page opens and accepts title input',
      (tester) async {
        await _pumpTestApp(tester, const EditTaskPage(), database, preferences);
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
      'inbox page shows its empty state',
      (tester) async {
        await _pumpTestApp(tester, const InboxPage(), database, preferences);
        await tester.pumpAndSettle();

        expect(find.text('收集箱'), findsOneWidget);
        expect(find.text('暂无待办'), findsOneWidget);
      },
    );

    testWidgets(
      'manual task page exposes reminder controls',
      (tester) async {
        await _pumpTestApp(tester, const EditTaskPage(), database, preferences);
        await tester.pumpAndSettle();

        expect(find.text('提醒'), findsOneWidget);
        expect(find.text('准时'), findsOneWidget);
        await tester.ensureVisible(find.text('提醒'));
        await tester.tap(find.text('提醒'));
        await tester.pumpAndSettle();

        expect(
            find.byKey(const Key('edit-task-reminder-sheet')), findsOneWidget);
        expect(find.text('前5分钟'), findsOneWidget);
      },
    );
  });
}

Future<void> _pumpTestApp(
  WidgetTester tester,
  Widget home,
  AppDatabase database,
  SharedPreferences preferences,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        sharedPreferencesProvider.overrideWithValue(preferences),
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
    ),
  );
}
