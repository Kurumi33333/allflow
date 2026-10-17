import 'package:allflow/shared/widgets/app_large_title_page_scaffold.dart';
import 'package:flutter/cupertino.dart' show CupertinoSliverRefreshControl;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpScaffold(
    WidgetTester tester, {
    Future<void> Function()? onRefresh,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: AppLargeTitlePageScaffold(
          title: '收集箱',
          onRefresh: onRefresh,
          slivers: [
            SliverList.builder(
              itemCount: 30,
              itemBuilder: (_, i) => SizedBox(height: 56, child: Text('行$i')),
            ),
          ],
        ),
      ),
    );
  }

  testWidgets('pulling down past the threshold refreshes once', (tester) async {
    var refreshes = 0;
    await pumpScaffold(
      tester,
      onRefresh: () async {
        refreshes += 1;
      },
    );

    await tester.drag(find.text('行0'), const Offset(0, 300));
    await tester.pumpAndSettle();

    expect(refreshes, 1);
  });

  testWidgets('no refresh control without an onRefresh callback',
      (tester) async {
    await pumpScaffold(tester);

    expect(find.byType(CupertinoSliverRefreshControl), findsNothing);
  });
}
