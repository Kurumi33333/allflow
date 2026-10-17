import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_edge_fade.dart';
import 'package:allflow/shared/widgets/app_soft_edge_blur.dart';
import 'package:allflow/shared/widgets/app_top_fade_mask.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('top fade is a gradient tint over the content', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppTopFadeMask(
            fadeHeight: 80,
            child: ColoredBox(color: Colors.red),
          ),
        ),
      ),
    );

    final blur = tester.widget<AppSoftEdgeBlur>(
      find.descendant(
        of: find.byKey(AppTopFadeMask.contentShaderKey),
        matching: find.byType(AppSoftEdgeBlur),
      ),
    );
    expect(blur.direction, AppEdgeFadeDirection.top);
    expect(blur.edgeExtent, 80);
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(ImageFiltered), findsNothing);
    expect(AppPageLayoutTokens.softEdgeTintAlpha, 0.08);
    expect(AppPageLayoutTokens.softEdgeVisibleStop, 0);
    expect(AppPageLayoutTokens.softEdgeTransparentStop, 1);
    expect(
      AppPageLayoutTokens.edgeFadeCurveStops,
      const [0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1.0],
    );
    expect(AppPageLayoutTokens.edgeFadeCurveOpacities.first, 0);
    expect(AppPageLayoutTokens.edgeFadeCurveOpacities[4], 0.5);
    expect(AppPageLayoutTokens.edgeFadeCurveOpacities.last, 1);
  });

  testWidgets('soft edge paints a tint gradient per edge, solid until the stop',
      (tester) async {
    const tint = Color(0xFF112233);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppSoftEdgeBlur.edges(
            edges: [
              AppSoftEdgeBlurEdge(
                direction: AppEdgeFadeDirection.top,
                edgeExtent: 96,
                tintColor: tint,
                visibleUntil: 0.75,
              ),
              AppSoftEdgeBlurEdge(
                direction: AppEdgeFadeDirection.bottom,
                edgeExtent: 176,
                tintColor: tint,
              ),
              AppSoftEdgeBlurEdge(
                direction: AppEdgeFadeDirection.bottom,
                edgeExtent: 50,
              ),
            ],
            child: ColoredBox(color: Colors.red),
          ),
        ),
      ),
    );

    final gradients = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(AppSoftEdgeBlur),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => (box.decoration as BoxDecoration).gradient!)
        .cast<LinearGradient>()
        .toList();
    // The untinted edge paints nothing.
    expect(gradients, hasLength(2));
    final top = gradients.first;
    expect(top.begin, Alignment.topCenter);
    expect(top.stops, [0, 0.75, AppPageLayoutTokens.softEdgeTransparentStop]);
    expect(top.colors.first, tint);
    expect(top.colors.last.a, 0);
    expect(gradients.last.begin, Alignment.bottomCenter);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  test('large-title bottom edge stays compact and subtle', () {
    expect(AppLargeTitleTokens.bottomEdgeBlurExtent, AppSpacing.lg);
    expect(
      AppLargeTitleTokens.bottomEdgeBlurExtent,
      lessThan(AppLargeTitleTokens.topFadeContentExtent),
    );
  });

  test('large title fade spans the expanded header', () {
    expect(
      AppLargeTitleTokens.topFadeContentExtent,
      AppLargeTitleTokens.expandedHeight + AppSpacing.lg,
    );
    expect(
      AppLargeTitleTokens.topFadeSolidExtent,
      AppLargeTitleTokens.collapsedHeight,
    );
    expect(
      AppLargeTitleTokens.topFadeTailExtent,
      AppLargeTitleTokens.topFadeExpandedTailExtent,
    );
    expect(
      AppLargeTitleTokens.topFadeCollapsedTailExtent,
      AppLargeTitleTokens.collapsedHeight,
    );
    expect(
      AppLargeTitleTokens.topFadeTailExtentFor(0),
      AppLargeTitleTokens.topFadeExpandedTailExtent,
    );
    expect(
      AppLargeTitleTokens.topFadeTailExtentFor(1),
      AppLargeTitleTokens.topFadeCollapsedTailExtent,
    );
    expect(
      AppLargeTitleTokens.topFadeOverlayExtent,
      AppLargeTitleTokens.collapsedHeight + AppSpacing.md4,
    );
  });

  testWidgets('normal top fade ends at header action edge', (tester) async {
    late BuildContext testContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            testContext = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(
      AppPageLayoutTokens.topActionFadeHeight(
        testContext,
        extendBodyBehindAppBar: false,
      ),
      AppPageLayoutTokens.appBarBodyHeaderActionContentInset(
        gap: AppSpacing.none,
      ),
    );
    expect(
      AppPageLayoutTokens.topActionFadeHeight(
        testContext,
        extendBodyBehindAppBar: true,
      ),
      AppPageLayoutTokens.appBarHeaderActionContentInset(
        testContext,
        gap: AppSpacing.none,
      ),
    );
  });

  test('shared top fade is stronger without changing bottom fade', () {
    final top = AppEdgeFadeGradient.vertical(
      direction: AppEdgeFadeDirection.top,
      color: Colors.black,
    );
    final bottom = AppEdgeFadeGradient.vertical(
      direction: AppEdgeFadeDirection.bottom,
      color: Colors.black,
    );

    expect(top.colors.first.a, 1);
    expect(top.colors.last.a, 0);
    expect(bottom.colors.first.a, 0);
    expect(bottom.colors.last.a, 1);
    expect(top.colors[4].a, greaterThan(0.6));
    expect(top.colors[4].a, greaterThan(bottom.colors[4].a));
    expect(top.stops, bottom.stops);
  });
}
