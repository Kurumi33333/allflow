import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_edge_fade.dart';
import 'package:allflow/shared/widgets/app_soft_edge_blur.dart';
import 'package:allflow/shared/widgets/app_top_fade_mask.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soft_edge_blur/soft_edge_blur.dart';

void main() {
  testWidgets('uses soft edge blur for top fade', (tester) async {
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
    expect(find.byType(SoftEdgeBlur), findsOneWidget);
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(AppPageLayoutTokens.softEdgeBlurSigma, 18);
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

  testWidgets('soft edge blur forwards top and bottom edges to package', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AppSoftEdgeBlur.edges(
            edges: [
              AppSoftEdgeBlurEdge(
                direction: AppEdgeFadeDirection.top,
                edgeExtent: 96,
                visibleUntil: 0.75,
              ),
              AppSoftEdgeBlurEdge(
                direction: AppEdgeFadeDirection.bottom,
                edgeExtent: 176,
                blurSigma: AppLargeTitleTokens.bottomEdgeBlurSigma,
              ),
            ],
            child: ColoredBox(color: Colors.red),
          ),
        ),
      ),
    );

    final softEdgeBlur = tester.widget<SoftEdgeBlur>(
      find.byType(SoftEdgeBlur),
    );
    final topEdge = softEdgeBlur.edges.firstWhere(
      (edge) => edge.type == EdgeType.topEdge,
    );
    final bottomEdge = softEdgeBlur.edges.firstWhere(
      (edge) => edge.type == EdgeType.bottomEdge,
    );

    expect(topEdge.size, 96);
    expect(topEdge.sigma, AppPageLayoutTokens.softEdgeBlurSigma);
    expect(topEdge.controlPoints.length, 3);
    expect(topEdge.controlPoints[1].position, 0.75);
    expect(bottomEdge.size, 176);
    expect(bottomEdge.sigma, AppLargeTitleTokens.bottomEdgeBlurSigma);
    expect(bottomEdge.controlPoints.length, 2);
  });

  test('large-title bottom edge stays compact and subtle', () {
    expect(AppLargeTitleTokens.bottomEdgeBlurExtent, AppSpacing.lg);
    expect(AppLargeTitleTokens.bottomEdgeBlurSigma, AppSpacing.xs);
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
