import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_inline_header_search.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motor/motor.dart';

void main() {
  testWidgets('initially shows only the search button', (tester) async {
    await tester.pumpWidget(_buildHost());

    expect(find.byIcon(AppIcons.search_outlined), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(
      tester.getSize(find.byType(AppInlineHeaderSearch)),
      const Size(
        AppActionTokens.inlineSearchCollapsedWidth,
        AppActionTokens.inlineSearchHeight,
      ),
    );
  });

  testWidgets('tap expands input, shifts button left and focuses text field', (
    tester,
  ) async {
    await tester.pumpWidget(_buildHost());

    final searchButton = find.byType(AppIconButton);
    final collapsedButtonLeft = tester.getRect(searchButton).left;
    await tester.tap(find.byTooltip('搜索'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(
      tester.getRect(searchButton).left,
      lessThan(collapsedButtonLeft),
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus,
      isTrue,
    );
    expect(find.byKey(AppInlineHeaderSearch.motionKey), findsOneWidget);
  });

  testWidgets('tap focuses editable field before spring settles', (
    tester,
  ) async {
    await tester.pumpWidget(_buildHost());

    await tester.tap(find.byTooltip('搜索'));
    await tester.pump();

    expect(find.byKey(AppInlineHeaderSearch.fieldShellKey), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus,
      isTrue,
    );
    expect(
      find.descendant(
        of: find.byKey(AppInlineHeaderSearch.fieldShellKey),
        matching: find.byType(Opacity),
      ),
      findsNothing,
    );
  });

  testWidgets('editable keeps fixed constraints while shell animates', (
    tester,
  ) async {
    await tester.pumpWidget(_buildHost());

    await tester.tap(find.byTooltip('搜索'));
    await tester.pump();

    final motion = tester.widget<SingleMotionBuilder>(
      find.byKey(AppInlineHeaderSearch.motionKey),
    );
    final editor = find.byType(TextField);
    final shell = find.byKey(AppInlineHeaderSearch.fieldShellKey);
    final initialEditorWidth = tester.getSize(editor).width;
    final initialShellWidth = tester.getSize(shell).width;
    expect(motion.child, isNotNull);

    await tester.pump(AppMotion.fast);

    expect(tester.getSize(editor).width, initialEditorWidth);
    expect(tester.getSize(shell).width, greaterThan(initialShellWidth));

    await tester.pumpAndSettle();

    expect(tester.getSize(editor).width, initialEditorWidth);
    expect(tester.getSize(shell).width, initialEditorWidth);
  });

  testWidgets('hint stays horizontally fixed while spring settles', (
    tester,
  ) async {
    await tester.pumpWidget(_buildHost());

    await tester.tap(find.byTooltip('搜索'));
    await tester.pump();

    final shell = find.byKey(AppInlineHeaderSearch.fieldShellKey);
    final hint = find.byKey(AppInlineHeaderSearch.hintKey);
    final beforeFocusInset =
        tester.getTopLeft(hint).dx - tester.getTopLeft(shell).dx;

    await tester.pumpAndSettle();

    final afterFocusInset =
        tester.getTopLeft(hint).dx - tester.getTopLeft(shell).dx;
    expect(afterFocusInset, beforeFocusInset);
  });

  testWidgets('button position animates during expand and collapse', (
    tester,
  ) async {
    await tester.pumpWidget(_buildHost());

    final searchButton = find.byType(AppIconButton);
    final collapsedLeft = tester.getRect(searchButton).left;
    await tester.tap(find.byTooltip('搜索'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));

    final expandingLeft = tester.getRect(searchButton).left;
    expect(expandingLeft, lessThan(collapsedLeft));

    await tester.pumpAndSettle();
    final expandedLeft = tester.getRect(searchButton).left;
    // 弹簧回弹：展开过程中会过冲到比落定更靠左，落定后回拉到稳定位。
    // 因此只断言落定位仍明显左于收起位，不再要求单调左移。
    expect(expandedLeft, lessThan(collapsedLeft));

    await tester.tapAt(const Offset(20, 20));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));

    final collapsingLeft = tester.getRect(searchButton).left;
    expect(collapsingLeft, greaterThan(expandedLeft));
  });

  testWidgets('search button uses shared grow press spring', (tester) async {
    await tester.pumpWidget(_buildHost());

    final searchButton = find.byType(AppIconButton);
    final pressMotionFinder = find.descendant(
      of: searchButton,
      matching: find.byType(SingleMotionBuilder),
    );
    final initialBuilder =
        tester.widget<SingleMotionBuilder>(pressMotionFinder);
    expect(initialBuilder.motion, isA<CupertinoMotion>());
    final initialMotion = initialBuilder.motion as CupertinoMotion;
    expect(initialMotion.duration, AppMotion.searchPressSpring);
    expect(initialMotion.bounce, AppMotion.searchPressBounce);

    final gesture = await tester.startGesture(tester.getCenter(searchButton));
    await tester.pump();

    final pressedBuilder =
        tester.widget<SingleMotionBuilder>(pressMotionFinder);
    expect(pressedBuilder.value, AppMotion.searchPressScale);
    expect(pressedBuilder.value, greaterThan(AppMotion.restScale));

    await gesture.up();
  });

  testWidgets('expanded field keeps token gap and smooth rectangle shell', (
    tester,
  ) async {
    await tester.pumpWidget(_buildHost());
    await tester.tap(find.byTooltip('搜索'));
    await tester.pumpAndSettle();

    final buttonRect = tester.getRect(find.byType(AppIconButton));
    final fieldShell = find.byKey(AppInlineHeaderSearch.fieldShellKey);
    final fieldRect = tester.getRect(fieldShell);
    expect(fieldRect.left - buttonRect.right, AppSpacing.sm);

    final shell = tester.widget<Material>(fieldShell);
    expect(shell.shape, isA<SmoothRectangleBorder>());
    expect(shell.clipBehavior, Clip.antiAlias);
  });

  testWidgets('empty query collapses when focus is lost', (tester) async {
    await tester.pumpWidget(_buildHost());
    await tester.tap(find.byTooltip('搜索'));
    await tester.pumpAndSettle();

    tester.widget<TextField>(find.byType(TextField)).focusNode?.unfocus();
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('non-empty query stays expanded when focus is lost', (
    tester,
  ) async {
    await tester.pumpWidget(_buildHost());
    await tester.tap(find.byTooltip('搜索'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '英语');
    await tester.pump();

    expect(find.byKey(AppInlineHeaderSearch.hintKey), findsNothing);

    tester.widget<TextField>(find.byType(TextField)).focusNode?.unfocus();
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('tap outside exits typing state without clearing query', (
    tester,
  ) async {
    await tester.pumpWidget(_buildHost());
    await tester.tap(find.byTooltip('搜索'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '英语');
    await tester.pump();

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode?.hasFocus, isFalse);
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.byTooltip('搜索'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus,
      isTrue,
    );
  });

  testWidgets('search keyboard action exits typing state', (tester) async {
    await tester.pumpWidget(_buildHost());
    await tester.tap(find.byTooltip('搜索'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '英语');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode?.hasFocus, isFalse);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('system disabled animations still allows search input', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildHost(
        mediaQueryData: _hostMediaQueryData.copyWith(disableAnimations: true),
      ),
    );

    await tester.tap(find.byTooltip('搜索'));
    await tester.pump();

    expect(find.byType(TextField), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).focusNode?.hasFocus,
      isTrue,
    );
    expect(
      tester
          .widget<SingleMotionBuilder>(
            find.byKey(AppInlineHeaderSearch.motionKey),
          )
          .motion,
      isA<NoMotion>(),
    );
  });
}

Widget _buildHost({MediaQueryData? mediaQueryData}) {
  var query = '';
  return MaterialApp(
    home: MediaQuery(
      data: mediaQueryData ?? _hostMediaQueryData,
      child: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) {
            return Align(
              alignment: Alignment.topRight,
              child: AppInlineHeaderSearch(
                query: query,
                hintText: '搜索',
                tooltip: '搜索',
                onQueryChanged: (value) => setState(() => query = value),
              ),
            );
          },
        ),
      ),
    ),
  );
}

const _hostMediaQueryData = MediaQueryData(size: Size(800, 600));
