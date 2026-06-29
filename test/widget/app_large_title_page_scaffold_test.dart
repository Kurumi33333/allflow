import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:allflow/shared/widgets/app_large_title_sliver_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ignores nested horizontal scroll notifications', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppLargeTitlePageScaffold(
          title: '收集箱',
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: AppLargeTitleTokens.collapsedHeight,
                child: SingleChildScrollView(
                  key: const ValueKey('horizontal-filter-scroll'),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var index = 0; index < 12; index++)
                        SizedBox(
                          width: 96,
                          child: Text('分类$index'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 1200)),
          ],
        ),
      ),
    );

    expect(_opacity(tester, AppLargeTitleSliverHeader.navTitleKey), 0);

    await tester.drag(
      find.byKey(const ValueKey('horizontal-filter-scroll')),
      const Offset(-240, 0),
    );
    await tester.pump();

    expect(_opacity(tester, AppLargeTitleSliverHeader.navTitleKey), 0);
  });
}

double _opacity(WidgetTester tester, Key key) {
  final text = find.descendant(
    of: find.byKey(key),
    matching: find.byType(Text),
  );
  if (text.evaluate().isEmpty) return 0;
  return tester.widget<Text>(text).style?.color?.a ?? 1;
}
