import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_round_icon_action.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_danger_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_menu_action.dart';
import 'package:allflow/shared/widgets/actions/app_action_row.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_chip.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_segmented_control.dart';
import 'package:allflow/shared/widgets/app_empty_state.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_header_action_slot.dart';
import 'package:allflow/shared/widgets/app_icon_badge.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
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

  testWidgets('AppHeaderRoundIconAction enforces standard header style', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppHeaderRoundIconAction(
            icon: Icons.search,
            tooltip: '搜索',
            onPressed: () {},
          ),
        ),
      ),
    );

    final button = tester.widget<AppIconButton>(find.byType(AppIconButton));
    expect(button.variant, AppActionVariant.secondary);
    expect(button.shape, AppIconButtonShape.circle);
    expect(button.size, AppActionSize.md);
    expect(button.buttonSize, AppActionTokens.iconBtnSizeMd);
    expect(button.iconSize, AppActionTokens.iconBtnIconSizeMd);
  });

  testWidgets('AppDangerRoundIconAction enforces danger style', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppDangerRoundIconAction(
            icon: Icons.logout,
            tooltip: '退出',
            onPressed: () {},
          ),
        ),
      ),
    );

    final button = tester.widget<AppIconButton>(find.byType(AppIconButton));
    expect(button.variant, AppActionVariant.danger);
    expect(button.shape, AppIconButtonShape.circle);
    expect(button.size, AppActionSize.md);
  });

  testWidgets(
      'AppHeaderRoundMenuAction uses standard header trigger and opens menu',
      (tester) async {
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppHeaderRoundMenuAction<String>(
            icon: Icons.add,
            tooltip: '空间操作',
            items: const [
              AppHeaderRoundMenuActionItem(
                value: 'join',
                label: '加入空间',
                icon: Icons.group_outlined,
              ),
              AppHeaderRoundMenuActionItem(
                value: 'create',
                label: '创建空间',
                icon: Icons.add_box_outlined,
              ),
            ],
            onSelected: (value) => selected = value,
          ),
        ),
      ),
    );

    final button = tester.widget<AppIconButton>(find.byType(AppIconButton));
    final menuButton =
        tester.widget<PopupMenuButton<String>>(_popupMenuButtonFinder());
    expect(button.variant, AppActionVariant.secondary);
    expect(button.shape, AppIconButtonShape.circle);
    expect(button.size, AppActionSize.md);
    expect(menuButton.position, PopupMenuPosition.under);
    expect(menuButton.offset, const Offset(0, AppSpacing.sm));

    await tester.tap(_popupMenuButtonFinder());
    await tester.pumpAndSettle();

    expect(find.text('加入空间'), findsOneWidget);
    expect(find.text('创建空间'), findsOneWidget);

    await tester.tap(find.text('加入空间'));
    await tester.pumpAndSettle();

    expect(selected, 'join');
  });

  testWidgets('AppGlassAppBar only renders title chrome', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: const AppGlassAppBar(title: '设置'),
        ),
      ),
    );

    expect(find.text('设置'), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(tester.getSize(find.byType(AppBar)).height, kToolbarHeight);
  });

  testWidgets('AppPageScaffold keeps header actions below the top bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppPageScaffold(
          title: '编辑任务',
          leading: AppHeaderRoundIconAction(
            icon: Icons.arrow_back_ios_new,
            tooltip: '返回',
            onPressed: () {},
          ),
          actions: [
            AppHeaderRoundIconAction(
              icon: Icons.save_outlined,
              tooltip: '保存',
              onPressed: () {},
            ),
          ],
          body: const SizedBox.shrink(),
        ),
      ),
    );

    expect(find.byType(AppGlassAppBar), findsOneWidget);
    expect(find.text('编辑任务'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byTooltip('保存')),
      findsNothing,
    );
    expect(find.byTooltip('返回'), findsOneWidget);
    expect(find.byTooltip('保存'), findsOneWidget);
  });

  testWidgets('AppHeaderActionSlot fixes leading and actions positions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppHeaderActionSlot(
            leading: AppHeaderRoundIconAction(
              icon: Icons.close,
              tooltip: '关闭',
              onPressed: () {},
            ),
            actions: [
              AppHeaderRoundIconAction(
                icon: Icons.delete_outline,
                tooltip: '删除',
                onPressed: () {},
              ),
              AppHeaderRoundIconAction(
                icon: Icons.save_outlined,
                tooltip: '保存',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    final closeRect = tester.getRect(find.byTooltip('关闭'));
    final deleteRect = tester.getRect(find.byTooltip('删除'));
    final saveRect = tester.getRect(find.byTooltip('保存'));

    expect(closeRect.left, 0);
    expect(deleteRect.left, greaterThan(closeRect.right));
    expect(saveRect.left - deleteRect.right, AppSpacing.sm);
  });

  testWidgets('CaptureRoundIconAction only uses token sizes', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              CaptureRoundIconAction(
                key: const Key('capture-round-standard'),
                icon: Icons.mic,
                tooltip: '标准',
                onPressed: () {},
              ),
              CaptureRoundIconAction(
                key: const Key('capture-round-quick'),
                icon: Icons.camera_alt,
                tooltip: '快速',
                size: CaptureRoundIconActionSize.quick,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getSize(find.byKey(const Key('capture-round-standard'))),
      const Size(AppActionTokens.iconBtnSizeMd, AppActionTokens.iconBtnSizeMd),
    );
    expect(
      tester.getSize(find.byKey(const Key('capture-round-quick'))),
      const Size(
        CaptureTokens.quickRoundActionSize,
        CaptureTokens.quickRoundActionSize,
      ),
    );
  });

  testWidgets('AppEmptyState icon uses AppIconBadge token sizes',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppEmptyState(
            icon: Icons.inbox_outlined,
            message: '当前没有任务',
          ),
        ),
      ),
    );

    final badge = tester.widget<AppIconBadge>(find.byType(AppIconBadge));
    expect(badge.shape, AppIconBadgeShape.circle);
    expect(badge.size, AppIconTokens.badgeSizeLg);
    expect(badge.iconSize, AppIconTokens.iconSizeLg);
  });

  testWidgets('AppEmptyState quiet variant uses muted grey icon styling',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppEmptyState(
            icon: Icons.inbox_outlined,
            message: '当前没有任务',
            variant: AppEmptyStateVariant.quiet,
          ),
        ),
      ),
    );

    final badge = tester.widget<AppIconBadge>(find.byType(AppIconBadge));
    expect(badge.backgroundColor, AppColors.surfaceMuted);
    expect(badge.iconColor, AppColors.iconTertiary);
    expect(find.byKey(AppEmptyState.quietShellKey), findsOneWidget);
    expect(find.byKey(AppEmptyState.standardShellKey), findsNothing);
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

Finder _popupMenuButtonFinder() {
  return find.byWidgetPredicate(
    (widget) => widget is PopupMenuButton,
    description: 'PopupMenuButton',
  );
}
