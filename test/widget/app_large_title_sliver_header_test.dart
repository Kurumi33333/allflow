import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/shared/widgets/app_large_title_sliver_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hairline opacity requires overlap and uses late collapse segment', () {
    expect(
      AppLargeTitleSliverHeader.hairlineOpacity(
        progress: 1,
        overlapsContent: false,
      ),
      0,
    );
    expect(
      AppLargeTitleSliverHeader.hairlineOpacity(
        progress: AppLargeTitleTokens.hairlineFadeStart,
        overlapsContent: true,
      ),
      0,
    );
    expect(
      AppLargeTitleSliverHeader.hairlineOpacity(
        progress: 0.89,
        overlapsContent: true,
      ),
      closeTo(0.5, 0.001),
    );
    expect(
      AppLargeTitleSliverHeader.hairlineOpacity(
        progress: 1,
        overlapsContent: true,
      ),
      closeTo(1, 0.001),
    );
  });

  testWidgets('includes safe-area top padding in header extents',
      (tester) async {
    await tester.pumpWidget(
      _buildHarness(
        mediaQuery: const MediaQueryData(
          size: Size(390, 844),
          padding: EdgeInsets.only(top: 24),
        ),
      ),
    );

    final renderSliver = tester.renderObject<RenderSliver>(
      find.byType(SliverPersistentHeader),
    );
    expect(
      renderSliver.geometry!.paintExtent,
      AppLargeTitleTokens.expandedHeight + 24,
    );

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pump();

    expect(
      renderSliver.geometry!.paintExtent,
      AppLargeTitleTokens.collapsedHeight + 24,
    );
  });

  testWidgets('uses segmented title opacity and translated large title', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(_buildHarness(controller: controller));

    expect(_opacity(tester, AppLargeTitleSliverHeader.largeTitleKey), 1);
    expect(_opacity(tester, AppLargeTitleSliverHeader.subtitleKey), 1);
    expect(_opacity(tester, AppLargeTitleSliverHeader.navTitleKey), 0);

    final collapseRange = AppLargeTitleTokens.expandedHeight -
        AppLargeTitleTokens.collapsedHeight;
    controller.jumpTo(collapseRange / 2);
    await tester.pump();

    expect(
      _opacity(tester, AppLargeTitleSliverHeader.largeTitleKey),
      closeTo(0.325, 0.001),
    );
    expect(
      _opacity(tester, AppLargeTitleSliverHeader.navTitleKey),
      closeTo(0.5 / 5.5, 0.001),
    );
    final transform = tester.widget<Transform>(
      find.byKey(AppLargeTitleSliverHeader.largeTitleTransformKey),
    );
    expect(
      transform.transform.getTranslation().y,
      closeTo(-AppLargeTitleTokens.largeTitleTranslation / 2, 0.001),
    );

    controller.jumpTo(collapseRange);
    await tester.pump();

    expect(_opacity(tester, AppLargeTitleSliverHeader.largeTitleKey), 0);
    expect(_opacity(tester, AppLargeTitleSliverHeader.navTitleKey), 1);
  });

  testWidgets('updates title color when theme changes', (tester) async {
    Widget buildApp(ThemeMode themeMode) {
      return MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
        home: const Scaffold(
          body: CustomScrollView(
            slivers: [
              AppLargeTitleSliverHeader(title: '我的'),
              SliverToBoxAdapter(child: SizedBox(height: 1600)),
            ],
          ),
        ),
      );
    }

    await tester.pumpWidget(buildApp(ThemeMode.light));
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(AppLargeTitleSliverHeader.largeTitleKey),
              matching: find.byType(Text),
            ),
          )
          .style
          ?.color,
      AppColors.textPrimary,
    );

    await tester.pumpWidget(buildApp(ThemeMode.dark));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(AppLargeTitleSliverHeader.largeTitleKey),
              matching: find.byType(Text),
            ),
          )
          .style
          ?.color,
      AppColors.darkTextPrimary,
    );
  });

  testWidgets('clamps progress and handles zero collapse range',
      (tester) async {
    final controller = ScrollController(initialScrollOffset: 1000);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _buildHarness(
        controller: controller,
        expandedHeight: AppLargeTitleTokens.collapsedHeight,
      ),
    );

    final largeOpacity =
        _opacity(tester, AppLargeTitleSliverHeader.largeTitleKey);
    final navOpacity = _opacity(tester, AppLargeTitleSliverHeader.navTitleKey);
    expect(largeOpacity, inInclusiveRange(0, 1));
    expect(navOpacity, inInclusiveRange(0, 1));
    expect(largeOpacity.isFinite, isTrue);
    expect(navOpacity.isFinite, isTrue);
  });

  testWidgets('keeps centered title clear of leading and actions', (
    tester,
  ) async {
    final controller = ScrollController(
      initialScrollOffset: AppLargeTitleTokens.expandedHeight -
          AppLargeTitleTokens.collapsedHeight,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _buildHarness(
        controller: controller,
        leading: const SizedBox(width: 48, child: Text('L')),
        actions: const [
          SizedBox(width: 48, child: Text('A')),
          SizedBox(width: 48, child: Text('B')),
        ],
      ),
    );

    final titleRect =
        tester.getRect(find.byKey(AppLargeTitleSliverHeader.navTitleKey));
    final actionsRect =
        tester.getRect(find.byKey(AppLargeTitleSliverHeader.actionsKey));
    final screenCenter = tester.getSize(find.byType(MaterialApp)).width / 2;

    expect(titleRect.center.dx, closeTo(screenCenter, 0.1));
    expect(titleRect.right, lessThanOrEqualTo(actionsRect.left));
  });

  testWidgets('keeps collapsed title visible when actions are wide', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = ScrollController(
      initialScrollOffset: AppLargeTitleTokens.expandedHeight -
          AppLargeTitleTokens.collapsedHeight,
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _buildHarness(
        controller: controller,
        leading: const SizedBox(
          width: AppLargeTitleTokens.actionSize,
          child: Text('L'),
        ),
        actions: const [
          SizedBox(
            width: AppLargeTitleTokens.actionSize * 2,
            child: Text('A'),
          ),
          SizedBox(
            width: AppLargeTitleTokens.actionSize * 2,
            child: Text('B'),
          ),
        ],
      ),
    );

    final titleRect =
        tester.getRect(find.byKey(AppLargeTitleSliverHeader.navTitleKey));
    final leadingRect =
        tester.getRect(find.byKey(AppLargeTitleSliverHeader.leadingKey));
    final actionsRect =
        tester.getRect(find.byKey(AppLargeTitleSliverHeader.actionsKey));
    final screenCenter = tester.getSize(find.byType(MaterialApp)).width / 2;

    expect(titleRect.width, greaterThan(0));
    expect(titleRect.left, greaterThanOrEqualTo(leadingRect.right));
    expect(titleRect.right, lessThanOrEqualTo(actionsRect.left));
    expect(titleRect.center.dx, lessThan(screenCenter));
  });

  testWidgets('shows hairline only when collapsed content overlaps header', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _buildHarness(
        controller: controller,
        mediaQuery: const MediaQueryData(
          size: Size(390, 844),
          devicePixelRatio: 2,
        ),
      ),
    );

    expect(find.byType(BackdropFilter), findsNothing);
    final surface = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byKey(AppLargeTitleSliverHeader.backgroundKey),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(surface.color, AppColors.background);
    final backgroundPositioned = tester.widget<Positioned>(
      find.ancestor(
        of: find.byKey(AppLargeTitleSliverHeader.backgroundKey),
        matching: find.byType(Positioned),
      ),
    );
    expect(
      backgroundPositioned.height,
      AppLargeTitleTokens.collapsedHeight,
    );
    expect(
      _opacity(tester, AppLargeTitleSliverHeader.backgroundKey),
      0,
    );
    expect(
      _opacity(tester, AppLargeTitleSliverHeader.hairlineKey),
      0,
    );

    final collapseRange = AppLargeTitleTokens.expandedHeight -
        AppLargeTitleTokens.collapsedHeight;
    controller.jumpTo(collapseRange * 0.9);
    await tester.pump();

    expect(
      _opacity(tester, AppLargeTitleSliverHeader.backgroundKey),
      greaterThan(0),
    );
    expect(
      _opacity(tester, AppLargeTitleSliverHeader.hairlineKey),
      0,
    );

    controller.jumpTo(collapseRange + 20);
    await tester.pump();

    expect(
      _opacity(tester, AppLargeTitleSliverHeader.hairlineKey),
      0,
    );
    final hairlinePositioned = tester.widget<Positioned>(
      find.ancestor(
        of: find.byKey(AppLargeTitleSliverHeader.hairlineKey),
        matching: find.byType(Positioned),
      ),
    );
    expect(hairlinePositioned.height, 0.5);
    final hairline = tester.widget<ColoredBox>(
      find.descendant(
        of: find.byKey(AppLargeTitleSliverHeader.hairlineKey),
        matching: find.byType(ColoredBox),
      ),
    );
    final expectedColor = Theme.of(
      tester.element(find.byType(AppLargeTitleSliverHeader)),
    ).colorScheme.onSurface.withValues(
          alpha: AppLargeTitleTokens.hairlineColorOpacity,
        );
    expect(hairline.color, expectedColor);
    expect(
      find.byKey(AppLargeTitleSliverHeader.actionsKey),
      findsOneWidget,
    );
  });
}

double _opacity(WidgetTester tester, Key key) {
  return tester.widget<Opacity>(find.byKey(key)).opacity;
}

Widget _buildHarness({
  ScrollController? controller,
  MediaQueryData mediaQuery = const MediaQueryData(size: Size(390, 844)),
  double expandedHeight = AppLargeTitleTokens.expandedHeight,
  Widget? leading,
  List<Widget> actions = const [
    SizedBox(width: 48, child: Text('A')),
  ],
}) {
  return MaterialApp(
    home: MediaQuery(
      data: mediaQuery,
      child: Scaffold(
        body: CustomScrollView(
          controller: controller,
          slivers: [
            AppLargeTitleSliverHeader(
              title: '收集箱',
              subtitle: '1 逾期 · 1 今天 · 3 待完成',
              leading: leading,
              actions: actions,
              expandedHeight: expandedHeight,
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 1600)),
          ],
        ),
      ),
    ),
  );
}
