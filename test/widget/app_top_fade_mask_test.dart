import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_edge_fade.dart';
import 'package:allflow/shared/widgets/app_top_fade_mask.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uses only ShaderMask for top fade', (tester) async {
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

    final mask = tester.widget<ShaderMask>(
      find.byKey(AppTopFadeMask.contentShaderKey),
    );
    expect(mask.blendMode, BlendMode.dstIn);
    expect(find.byType(BackdropFilter), findsNothing);
    expect(
      AppPageLayoutTokens.edgeFadeCurveStops,
      const [0.0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875, 1.0],
    );
    expect(AppPageLayoutTokens.edgeFadeCurveOpacities.first, 0);
    expect(AppPageLayoutTokens.edgeFadeCurveOpacities[4], 0.5);
    expect(AppPageLayoutTokens.edgeFadeCurveOpacities.last, 1);
  });

  test('large title fade spans the expanded header', () {
    expect(
      AppLargeTitleTokens.topFadeContentExtent,
      AppLargeTitleTokens.expandedHeight + AppSpacing.lg,
    );
  });

  test('shared edge fade reverses endpoints', () {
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
    expect(top.stops, bottom.stops);
  });
}
