import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';

void main() {
  testWidgets('slidable circular action size and gap use larger spacing tokens',
      (tester) async {
    expect(AppSlidableTokens.capsuleHeight, AppSpacing.xxl);
    expect(AppSlidableTokens.capsuleGap, AppSpacing.sm2);
    expect(AppSlidableTokens.outerEdgeGap, AppSlidableTokens.capsuleGap);
  });

  testWidgets('slidable action row uses custom circular actions with motor',
      (tester) async {
    var completeTapCount = 0;
    var editTapCount = 0;

    Future<void> pumpRow(String key) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SlidableAutoCloseBehavior(
              child: AppSlidableActionRow(
                key: ValueKey(key),
                groupTag: 'tasks',
                startActions: [
                  AppSlidableAction(
                    icon: AppIcons.check_rounded,
                    label: '完成',
                    backgroundColor: AppColors.success,
                    onPressed: () => completeTapCount += 1,
                  ),
                ],
                endActions: [
                  AppSlidableAction(
                    icon: AppIcons.edit_outlined,
                    label: '编辑',
                    backgroundColor: AppColors.primary,
                    onPressed: () => editTapCount += 1,
                  ),
                ],
                child: const ListTile(title: Text('任务')),
              ),
            ),
          ),
        ),
      );
    }

    await pumpRow('task-row-start');

    expect(find.byType(Slidable), findsOneWidget);
    expect(find.byType(SlidableAction), findsNothing);

    await tester.drag(find.byType(Slidable), const Offset(220, 0));
    await tester.pumpAndSettle();
    expect(find.byType(AppSlideCapsuleAction), findsOneWidget);
    expect(find.byType(SingleMotionBuilder), findsWidgets);
    final completeSize = tester.getSize(find.bySemanticsLabel('完成'));
    expect(completeSize.width, AppSlidableTokens.capsuleHeight);
    expect(completeSize.height, AppSlidableTokens.capsuleHeight);
    await tester.tap(find.bySemanticsLabel('完成'), warnIfMissed: false);
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpRow('task-row-end');

    await tester.drag(find.byType(Slidable), const Offset(-220, 0));
    await tester.pumpAndSettle();
    expect(find.byType(AppSlideCapsuleAction), findsOneWidget);
    final editSize = tester.getSize(find.bySemanticsLabel('编辑'));
    expect(editSize.width, AppSlidableTokens.capsuleHeight);
    expect(editSize.height, AppSlidableTokens.capsuleHeight);
    await tester.tap(find.bySemanticsLabel('编辑'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(completeTapCount, 1);
    expect(editTapCount, 1);
  });

  testWidgets('capsule reveal clamps motor overshoot before opacity',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SlidableAutoCloseBehavior(
            child: AppSlidableActionRow(
              startActions: [
                AppSlidableAction(
                  icon: AppIcons.check_rounded,
                  label: '完成',
                  backgroundColor: AppColors.success,
                  onPressed: () {},
                ),
              ],
              child: const ListTile(title: Text('任务')),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(Slidable), const Offset(220, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    for (final opacity in tester.widgetList<Opacity>(find.byType(Opacity))) {
      expect(opacity.opacity, inInclusiveRange(0, 1));
    }
  });

  testWidgets('task row slides a full moving surface over an action lane',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SlidableAutoCloseBehavior(
            child: AppSlidableTaskRow(
              taskId: 'task-1',
              completed: false,
              onCompleteToggle: () {},
              onEdit: () {},
              onDelete: () {},
              child: const ListTile(title: Text('任务')),
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(AppSlidableTaskRow.surfaceKey), findsOneWidget);

    await tester.drag(find.byType(Slidable), const Offset(220, 0));
    await tester.pumpAndSettle();

    expect(find.byKey(AppSlideCapsuleAction.laneKey), findsOneWidget);
  });

  testWidgets('circular action fits narrow action lane without overflow',
      (tester) async {
    final narrowWidth = AppSlidableTokens.actionPaneWidth(1);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: narrowWidth,
              child: SlidableAutoCloseBehavior(
                child: AppSlidableActionRow(
                  endActions: [
                    AppSlidableAction(
                      icon: AppIcons.edit_outlined,
                      label: '编辑',
                      backgroundColor: AppColors.primary,
                      onPressed: () {},
                    ),
                  ],
                  child: const ListTile(title: Text('任务')),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(Slidable), const Offset(-220, 0));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('double circular actions keep token size on narrow rows',
      (tester) async {
    final narrowWidth = AppSlidableTokens.actionPaneWidth(2);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: narrowWidth,
              child: SlidableAutoCloseBehavior(
                child: AppSlidableActionRow(
                  endActions: [
                    AppSlidableAction(
                      icon: AppIcons.edit_outlined,
                      label: '编辑',
                      backgroundColor: AppColors.primary,
                      onPressed: () {},
                    ),
                    AppSlidableAction(
                      icon: AppIcons.delete_outline,
                      label: '删除',
                      backgroundColor: AppColors.error,
                      onPressed: () {},
                    ),
                  ],
                  child: const ListTile(title: Text('任务')),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(Slidable), Offset(-narrowWidth, 0));
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.bySemanticsLabel('编辑')).width,
      AppSlidableTokens.capsuleHeight,
    );
    expect(
      tester.getSize(find.bySemanticsLabel('删除')).width,
      AppSlidableTokens.capsuleHeight,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('double circular actions use the same compact internal gap',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SlidableAutoCloseBehavior(
            child: AppSlidableActionRow(
              endActions: [
                AppSlidableAction(
                  icon: AppIcons.edit_outlined,
                  label: '编辑',
                  backgroundColor: AppColors.primary,
                  onPressed: () {},
                ),
                AppSlidableAction(
                  icon: AppIcons.delete_outline,
                  label: '删除',
                  backgroundColor: AppColors.error,
                  onPressed: () {},
                ),
              ],
              child: const ListTile(title: Text('任务')),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(Slidable), const Offset(-220, 0));
    await tester.pumpAndSettle();

    final editRect = tester.getRect(find.bySemanticsLabel('编辑'));
    final deleteRect = tester.getRect(find.bySemanticsLabel('删除'));
    expect(
      deleteRect.left - editRect.right,
      AppSlidableTokens.capsuleGap,
    );
  });

  testWidgets('action pane width matches circular action space', (
    tester,
  ) async {
    final expectedPaneWidth = AppSlidableTokens.actionPaneWidth(2);
    final rowWidth = expectedPaneWidth + expectedPaneWidth;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: rowWidth,
            child: SlidableAutoCloseBehavior(
              child: AppSlidableActionRow(
                endActions: [
                  AppSlidableAction(
                    icon: AppIcons.edit_outlined,
                    label: '编辑',
                    backgroundColor: AppColors.primary,
                    onPressed: () {},
                  ),
                  AppSlidableAction(
                    icon: AppIcons.delete_outline,
                    label: '删除',
                    backgroundColor: AppColors.error,
                    onPressed: () {},
                  ),
                ],
                child: const ListTile(title: Text('任务')),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(Slidable), Offset(-expectedPaneWidth, 0));
    await tester.pumpAndSettle();

    final pane = tester.widget<ActionPane>(
      find.byType(ActionPane, skipOffstage: false),
    );
    expect(
      pane.extentRatio,
      expectedPaneWidth / rowWidth,
    );
  });

  testWidgets('end pane keeps outer action away from page edge', (
    tester,
  ) async {
    final expectedPaneWidth = AppSlidableTokens.actionPaneWidth(2);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: expectedPaneWidth,
            child: SlidableAutoCloseBehavior(
              child: AppSlidableActionRow(
                endActions: [
                  AppSlidableAction(
                    icon: AppIcons.edit_outlined,
                    label: '编辑',
                    backgroundColor: AppColors.primary,
                    onPressed: () {},
                  ),
                  AppSlidableAction(
                    icon: AppIcons.delete_outline,
                    label: '删除',
                    backgroundColor: AppColors.error,
                    onPressed: () {},
                  ),
                ],
                child: const ListTile(title: Text('任务')),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(Slidable), Offset(-expectedPaneWidth, 0));
    await tester.pumpAndSettle();

    final rowRect = tester.getRect(find.byType(Slidable));
    final deleteRect = tester.getRect(find.bySemanticsLabel('删除'));
    expect(
      rowRect.right - deleteRect.right,
      closeTo(AppSlidableTokens.outerEdgeGap, 0.1),
    );
  });

  testWidgets('start circular action keeps the same compact card gap',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SlidableAutoCloseBehavior(
            child: AppSlidableActionRow(
              startActions: [
                AppSlidableAction(
                  icon: AppIcons.check_rounded,
                  label: '完成',
                  backgroundColor: AppColors.success,
                  onPressed: () {},
                ),
              ],
              child: const ListTile(title: Text('任务')),
            ),
          ),
        ),
      ),
    );

    await tester.drag(find.byType(Slidable), const Offset(220, 0));
    await tester.pumpAndSettle();

    final actionRect = tester.getRect(find.bySemanticsLabel('完成'));
    final surfaceRect =
        tester.getRect(find.byKey(AppSlidableTaskRow.surfaceKey));
    expect(
      surfaceRect.left - actionRect.right,
      closeTo(AppSlidableTokens.capsuleGap, 0.1),
    );
  });
}
