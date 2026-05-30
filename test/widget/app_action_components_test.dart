import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AppButton renders loading and leading content correctly', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppButton(
                label: '保存',
                leading: Icon(Icons.save_outlined),
                onPressed: null,
              ),
              AppButton(
                label: '提交',
                loading: true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('保存'), findsOneWidget);
    expect(find.byIcon(Icons.save_outlined), findsOneWidget);
    expect(find.text('提交'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('AppIconButton keeps tooltip, semantics and minimum tap target', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppIconButton(
            icon: Icons.search,
            tooltip: '搜索',
            semanticLabel: '搜索按钮',
            onPressed: () {},
          ),
        ),
      ),
    );

    expect(find.byTooltip('搜索'), findsOneWidget);
    expect(find.bySemanticsLabel('搜索按钮'), findsOneWidget);
    expect(
      tester.getSize(find.byType(AppIconButton)),
      const Size(48, 48),
    );
  });

  testWidgets('AppIconButton can render a custom icon widget', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppIconButton(
            icon: Icons.add,
            iconWidget: const Text('+', textAlign: TextAlign.center),
            tooltip: '新增',
            semanticLabel: '新增按钮',
            onPressed: () {},
          ),
        ),
      ),
    );

    expect(find.text('+'), findsOneWidget);
    expect(find.byTooltip('新增'), findsOneWidget);
    expect(find.bySemanticsLabel('新增按钮'), findsOneWidget);
  });

  testWidgets('AppActionRow uses whole row tap target', (tester) async {
    var tapCount = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppActionRow(
            leading: const Icon(Icons.settings_outlined),
            title: '提醒设置',
            subtitle: '管理每日提醒',
            trailing: const Icon(Icons.chevron_right),
            onTap: () => tapCount += 1,
          ),
        ),
      ),
    );

    final rect = tester.getRect(find.byType(AppActionRow));
    await tester.tapAt(Offset(rect.left + 8, rect.center.dy));
    await tester.pump();
    await tester.tapAt(Offset(rect.right - 8, rect.center.dy));
    await tester.pump();

    expect(tapCount, 2);
  });

  testWidgets('AppChip reflects selected state and handles taps',
      (tester) async {
    var selected = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return AppChip(
                label: '课程',
                selected: selected,
                onTap: () => setState(() => selected = !selected),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('课程'), findsOneWidget);
    await tester.tap(find.byType(AppChip));
    await tester.pump();
    expect(selected, isTrue);
  });

  testWidgets('AppSegmentedControl switches selection without animation', (
    tester,
  ) async {
    var selected = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return AppSegmentedControl<int>(
                items: const [
                  AppSegmentedControlItem(value: 0, label: '待办任务'),
                  AppSegmentedControlItem(value: 1, label: '共享任务'),
                ],
                value: selected,
                onChanged: (value) => setState(() => selected = value),
              );
            },
          ),
        ),
      ),
    );

    expect(find.text('待办任务'), findsOneWidget);
    expect(find.text('共享任务'), findsOneWidget);

    await tester.tap(find.text('共享任务'));
    await tester.pump();

    expect(selected, 1);
  });
}
