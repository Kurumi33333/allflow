import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_context_menu.dart';
import 'package:allflow/shared/widgets/actions/app_slidable_action_row.dart';
import 'package:figma_squircle/figma_squircle.dart';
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
    expect(AppSlidableTokens.actionShadowOutset, AppSpacing.xs);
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
    expect(find.byType(AppContextMenuRegion<void>), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppContextMenuRegion<void>),
        matching: find.byKey(AppSlidableTaskRow.surfaceKey),
      ),
      findsOneWidget,
    );

    await tester.drag(find.byType(Slidable), const Offset(-220, 0));
    await tester.pumpAndSettle();

    expect(find.byKey(AppSlideCapsuleAction.laneKey), findsOneWidget);
  });

  testWidgets('task context menu uses smooth mobile menu containers',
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

    await tester.longPress(find.text('任务'));
    await tester.pump();

    expect(
      find.byKey(AppContextMenuRegion.mobilePreviewKey),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(AppContextMenuRegion.mobileMenuKey),
        matching: find.byType(ClipSmoothRect),
      ),
      findsOneWidget,
    );
  });

  testWidgets('task context menu hides the source row while menu is visible',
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

    Offstage sourceVisibility() => tester.widget<Offstage>(
          find.byKey(AppContextMenuRegion.sourceVisibilityKey),
        );

    expect(sourceVisibility().offstage, isFalse);

    await tester.longPress(find.text('任务'));
    await tester.pump();

    expect(sourceVisibility().offstage, isTrue);

    await tester.tapAt(const Offset(AppSpacing.sm, AppSpacing.sm));
    await tester.pump(AppMotion.fast);
    await tester.pump();

    expect(sourceVisibility().offstage, isFalse);
  });

  testWidgets('mobile task context preview is inset from screen edges',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.lg),
            child: SlidableAutoCloseBehavior(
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
      ),
    );

    final sourceRect = tester.getRect(find.byKey(
      AppSlidableTaskRow.surfaceKey,
    ));

    await tester.longPress(find.text('任务'));
    await tester.pump();

    expect(find.byKey(AppContextMenuRegion.mobileOverlayKey), findsOneWidget);
    final previewRect = tester.getRect(
      find.byKey(AppContextMenuRegion.mobilePreviewKey),
    );
    expect(previewRect.left, sourceRect.left + AppSpacing.sm);
    expect(previewRect.right, sourceRect.right - AppSpacing.sm);
    expect(previewRect.top, sourceRect.top);
    expect(previewRect.bottom, sourceRect.bottom);

    await tester.pump(AppMotion.fast);
    await tester.pump(AppMotion.fast);

    final settledMenu = tester.widget<Transform>(
      find.byKey(AppContextMenuRegion.mobileMenuScaleKey),
    );
    expect(
      settledMenu.transform.getMaxScaleOnAxis(),
      moreOrLessEquals(AppMotion.restScale),
    );
  });

  testWidgets('mobile task context dismiss does not scale preview back up',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.lg),
            child: SlidableAutoCloseBehavior(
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
      ),
    );

    await tester.longPress(find.text('任务'));
    await tester.pump();
    await tester.pump(AppMotion.fast);
    await tester.pump(AppMotion.fast);

    await tester.tapAt(const Offset(AppSpacing.sm, AppSpacing.sm));
    await tester.pump();

    expect(find.byKey(AppContextMenuRegion.mobileOverlayKey), findsNothing);
    final sourceVisibility = tester.widget<Offstage>(
      find.byKey(AppContextMenuRegion.sourceVisibilityKey),
    );
    expect(sourceVisibility.offstage, isFalse);
  });

  testWidgets('dark task row surface matches sampled Reminders card grey',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          body: SlidableAutoCloseBehavior(
            child: AppSlidableTaskRow(
              taskId: 'dark-task',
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

    final surface = tester.widget<Container>(
      find.byKey(AppSlidableTaskRow.surfaceKey),
    );
    final decoration = surface.decoration;
    expect(decoration, isA<ShapeDecoration>());
    expect(
      (decoration! as ShapeDecoration).color,
      AppColors.darkTaskCardSurface,
    );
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
      closeTo(AppSlidableTokens.capsuleGap, 0.1),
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
      closeTo(
        AppSlidableTokens.outerEdgeGap + AppSlidableTokens.actionShadowOutset,
        0.1,
      ),
    );
  });

  testWidgets('end actions stay fixed and reveal outer delete before edit', (
    tester,
  ) async {
    final expectedPaneWidth = AppSlidableTokens.actionPaneWidth(2);
    final editAction = find.byWidgetPredicate(
      (widget) =>
          widget is AppSlideCapsuleAction && widget.action.label == '编辑',
    );
    final deleteAction = find.byWidgetPredicate(
      (widget) =>
          widget is AppSlideCapsuleAction && widget.action.label == '删除',
    );
    Finder actionOpacity(Finder action) {
      return find.descendant(of: action, matching: find.byType(Opacity));
    }

    Future<void> pumpRow(String key) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: expectedPaneWidth * 2,
              child: SlidableAutoCloseBehavior(
                child: AppSlidableActionRow(
                  key: ValueKey(key),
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
    }

    await pumpRow('partial-open');

    await tester.drag(find.byType(Slidable), const Offset(-40, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    final rowRect = tester.getRect(find.byType(Slidable));
    final editRect = tester.getRect(editAction);
    final deleteRect = tester.getRect(deleteAction);
    final firstSurfaceRect = tester.getRect(
      find.byKey(AppSlidableTaskRow.surfaceKey, skipOffstage: false),
    );
    final editOpacity =
        tester.widget<Opacity>(actionOpacity(editAction).first).opacity;
    final deleteOpacity =
        tester.widget<Opacity>(actionOpacity(deleteAction).first).opacity;

    expect(
      rowRect.right - deleteRect.right,
      closeTo(
        AppSlidableTokens.outerEdgeGap + AppSlidableTokens.actionShadowOutset,
        0.1,
      ),
    );
    expect(editRect.right, lessThan(firstSurfaceRect.right));
    expect(deleteRect.left, lessThan(firstSurfaceRect.right));
    expect(deleteOpacity, AppMotion.hiddenProgress);
    expect(editOpacity, AppMotion.hiddenProgress);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpRow('delete-visible');

    await tester.drag(find.byType(Slidable), const Offset(-80, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    final revealedDeleteOpacity =
        tester.widget<Opacity>(actionOpacity(deleteAction).first).opacity;
    final revealedEditOpacity =
        tester.widget<Opacity>(actionOpacity(editAction).first).opacity;
    expect(revealedDeleteOpacity, greaterThan(0));
    expect(revealedEditOpacity, AppMotion.hiddenProgress);

    await tester.pumpWidget(const SizedBox.shrink());
    await pumpRow('full-open');

    await tester.drag(find.byType(Slidable), Offset(-expectedPaneWidth, 0));
    await tester.pumpAndSettle();

    final secondSurfaceRect = tester.getRect(
      find.byKey(AppSlidableTaskRow.surfaceKey, skipOffstage: false),
    );
    final secondEditRect = tester.getRect(editAction);
    final secondEditOpacity =
        tester.widget<Opacity>(actionOpacity(editAction).first).opacity;
    expect(secondEditRect.right, greaterThan(secondSurfaceRect.right));
    expect(secondEditOpacity, greaterThan(0));
  });

  testWidgets('capsule reveal scales from center anchor', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SlidableAutoCloseBehavior(
            child: AppSlidableActionRow(
              endActions: [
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

    await tester.drag(find.byType(Slidable), const Offset(-80, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    final motionBuilder = tester
        .widgetList<SingleMotionBuilder>(
          find.descendant(
            of: find.byType(AppSlideCapsuleAction),
            matching: find.byType(SingleMotionBuilder),
          ),
        )
        .firstWhere(
          (builder) =>
              builder.motion is CupertinoMotion &&
              (builder.motion as CupertinoMotion).duration ==
                  AppMotion.slidableActionReveal,
        );
    expect(motionBuilder.motion, isA<CupertinoMotion>());
    final revealSpring = motionBuilder.motion as CupertinoMotion;
    expect(revealSpring.duration, AppMotion.slidableActionReveal);
    expect(revealSpring.bounce, greaterThan(0));

    final scale = tester.widget<Transform>(
      find.byKey(
        AppSlideCapsuleAction.revealScaleKey,
      ),
    );
    expect(scale.alignment, Alignment.center);
  });

  testWidgets('capsule reveal keeps motor overshoot for scale', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SlidableAutoCloseBehavior(
            child: AppSlidableActionRow(
              endActions: [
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

    await tester.drag(find.byType(Slidable), const Offset(-120, 0));
    await tester.pump();

    var maxScale = 0.0;
    for (var frame = 0; frame < 12; frame += 1) {
      await tester.pump(const Duration(milliseconds: 16));
      final scale = tester.widget<Transform>(
        find.byKey(
          AppSlideCapsuleAction.revealScaleKey,
        ),
      );
      maxScale = maxScale < scale.transform.getMaxScaleOnAxis()
          ? scale.transform.getMaxScaleOnAxis()
          : maxScale;
    }

    expect(maxScale, greaterThan(1));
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
      closeTo(
        AppSlidableTokens.capsuleGap + AppSlidableTokens.actionShadowOutset,
        0.1,
      ),
    );
  });
}
