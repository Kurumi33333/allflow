import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('personal task editor applies a built-in template',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(_buildApp(prefs));
    await tester.pumpAndSettle();

    await _openTemplatePicker(tester);
    expect(find.text('快速开始'), findsOneWidget);
    await tester.tap(find.byType(AppActionRow).first);
    await tester.pumpAndSettle();

    expect(_titleField(tester).controller?.text, '课程作业');
    expect(find.textContaining('完成要求：'), findsOneWidget);
  });

  testWidgets('personal templates can be saved, reused, and removed',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _buildApp(
        prefs,
        initialDraft: Task(
          id: 'draft-1',
          userId: 'user-1',
          title: '准备周会',
          dueAt: DateTime.now().add(const Duration(days: 3)),
          note: '整理本周进度',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('任务模板'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存为个人模板'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存').last);
    await tester.pumpAndSettle();

    expect(find.text('已保存个人模板'), findsOneWidget);
    expect(prefs.getString('spaces.task_templates.v1'), contains('准备周会'));

    await tester.enterText(find.byType(TextField).first, '临时改动');
    await _openTemplatePicker(tester);
    expect(find.text('我的模板'), findsOneWidget);
    await tester.tap(find.byType(AppActionRow).first);
    await tester.pumpAndSettle();
    expect(_titleField(tester).controller?.text, '准备周会');

    await _openTemplatePicker(tester);
    await tester.tap(find.byTooltip('删除模板').first);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppActionRow, '准备周会'), findsNothing);
    expect(
        prefs.getString('spaces.task_templates.v1'), isNot(contains('准备周会')));
  });
}

Future<void> _openTemplatePicker(WidgetTester tester) async {
  await tester.tap(find.byTooltip('任务模板'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('从模板套用'));
  await tester.pumpAndSettle();
}

TextField _titleField(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField).first);

Widget _buildApp(
  SharedPreferences prefs, {
  Task? initialDraft,
}) {
  return ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    child: MaterialApp(
      locale: const Locale('zh', 'CN'),
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: EditTaskPage(initialDraft: initialDraft),
    ),
  );
}
