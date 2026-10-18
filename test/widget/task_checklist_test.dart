import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row.dart';
import 'package:allflow/features/tasks/presentation/widgets/task_checklist_section.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:allflow/shared/widgets/app_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('adds, completes, and removes task steps', (tester) async {
    await tester.pumpWidget(_buildApp(const _ChecklistHarness()));

    await tester.enterText(find.byType(TextField), '整理材料');
    await tester.pump();
    await tester.tap(find.byTooltip('添加一个步骤'));
    await tester.pumpAndSettle();

    expect(find.text('整理材料'), findsOneWidget);
    expect(find.text('已完成 0/1 项'), findsOneWidget);

    await tester.tap(find.byType(InboxTaskCheckbox).first);
    await tester.pumpAndSettle();
    expect(find.text('已完成 1/1 项'), findsOneWidget);

    await tester.tap(find.byTooltip('移除步骤'));
    await tester.pumpAndSettle();
    expect(find.text('整理材料'), findsNothing);
    expect(find.byType(InboxTaskCheckbox), findsNothing);
  });

  testWidgets('shows task list progress only when steps exist', (tester) async {
    await tester.pumpWidget(
      _buildApp(
        const InboxTaskRow(
          title: '准备演示',
          timeLabel: '明天',
          onTap: _noop,
          onCheckboxTap: _ignoreOffset,
          checkbox: SizedBox(width: 20, height: 20),
          checklistCompletedCount: 1,
          checklistTotalCount: 2,
        ),
      ),
    );

    expect(find.text('已完成 1/2 项'), findsOneWidget);
    expect(find.byType(AppProgressBar), findsOneWidget);

    await tester.pumpWidget(
      _buildApp(
        const InboxTaskRow(
          title: '普通任务',
          timeLabel: '明天',
          onTap: _noop,
          onCheckboxTap: _ignoreOffset,
          checkbox: SizedBox(width: 20, height: 20),
        ),
      ),
    );

    expect(find.byType(AppProgressBar), findsNothing);
  });

  testWidgets('expands steps and checks them off directly from the task row',
      (tester) async {
    final harnessKey = GlobalKey<_InlineChecklistHarnessState>();
    await tester
        .pumpWidget(_buildApp(_InlineChecklistHarness(key: harnessKey)));

    await tester.tap(find.text('已完成 0/2 项'));
    await tester.pumpAndSettle();
    expect(find.text('写出提纲'), findsOneWidget);
    expect(find.text('检查资料'), findsOneWidget);

    await tester.tap(find.text('写出提纲'));
    await tester.pumpAndSettle();

    expect(find.text('已完成 1/2 项'), findsOneWidget);
    expect(harnessKey.currentState!.openedTaskCount, 0);
    expect(harnessKey.currentState!.items.first.isCompleted, isTrue);
    expect(tester.takeException(), isNull);
  });
}

Widget _buildApp(Widget child) {
  return MaterialApp(
    locale: const Locale('zh', 'CN'),
    theme: AppTheme.light,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void _noop() {}

void _ignoreOffset(Offset _) {}

class _ChecklistHarness extends StatefulWidget {
  const _ChecklistHarness();

  @override
  State<_ChecklistHarness> createState() => _ChecklistHarnessState();
}

class _ChecklistHarnessState extends State<_ChecklistHarness> {
  List<TaskChecklistItem> _items = const [];

  @override
  Widget build(BuildContext context) {
    return TaskChecklistSection(
      items: _items,
      onChanged: (items) => setState(() => _items = items),
    );
  }
}

class _InlineChecklistHarness extends StatefulWidget {
  const _InlineChecklistHarness({super.key});

  @override
  State<_InlineChecklistHarness> createState() =>
      _InlineChecklistHarnessState();
}

class _InlineChecklistHarnessState extends State<_InlineChecklistHarness> {
  var openedTaskCount = 0;
  List<TaskChecklistItem> items = const [
    TaskChecklistItem(id: 'outline', title: '写出提纲'),
    TaskChecklistItem(id: 'review', title: '检查资料'),
  ];

  @override
  Widget build(BuildContext context) {
    return InboxTaskRow(
      title: '准备报告',
      timeLabel: '明天',
      onTap: () => openedTaskCount++,
      onCheckboxTap: _ignoreOffset,
      checkbox: const SizedBox(width: 20, height: 20),
      checklistCompletedCount: items.where((item) => item.isCompleted).length,
      checklistTotalCount: items.length,
      checklistItems: items,
      onChecklistItemToggle: (itemId) async {
        setState(() {
          items = [
            for (final item in items)
              if (item.id == itemId)
                item.copyWith(isCompleted: !item.isCompleted)
              else
                item,
          ];
        });
      },
    );
  }
}
