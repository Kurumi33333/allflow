import 'package:allflow/core/providers/database_provider.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/data/local/app_database.dart';
import 'package:allflow/features/tasks/data/personal_category_rule_store.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/features/tasks/presentation/providers/task_actions_provider.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoopTaskActions extends TaskActionsNotifier {
  @override
  void build() {}

  @override
  Future<void> updateTask(
    Task task, {
    Iterable<int>? reminderLeadMinutes,
    void Function()? onReminderSchedulingFailed,
  }) async {}
}

void main() {
  Future<SharedPreferences> pumpEditor(
    WidgetTester tester,
    Task task,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          appDatabaseProvider.overrideWithValue(db),
          taskActionsProvider.overrideWith(_NoopTaskActions.new),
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
    await tester.pumpAndSettle();
    return prefs;
  }

  Task task() => Task(
        id: 'task-1',
        userId: 'user-1',
        title: '整理房间',
        courseName: '生活',
        dueAt: DateTime.now().add(const Duration(days: 2)),
      );

  testWidgets('manually changing the category records a personal rule',
      (tester) async {
    final prefs = await pumpEditor(tester, task());

    await tester.tap(find.text('任务分类'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('工作'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('保存'));
    await tester.pumpAndSettle();

    expect(PersonalCategoryRuleStore(prefs).match('整理房间'), 'work');
  });

  testWidgets('saving without changing the category records nothing',
      (tester) async {
    final prefs = await pumpEditor(tester, task());

    await tester.tap(find.byTooltip('保存'));
    await tester.pumpAndSettle();

    expect(prefs.getString(PersonalCategoryRuleStore.storageKey), isNull);
  });
}
