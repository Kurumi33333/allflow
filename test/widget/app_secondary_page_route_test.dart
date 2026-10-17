import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                appSecondaryPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('二级页面')),
                ),
              ),
              child: const Text('打开'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开'));
    await tester.pumpAndSettle();
    expect(find.text('二级页面'), findsOneWidget);
  }

  testWidgets('dragging from the left edge pops a secondary page',
      (tester) async {
    await pumpHome(tester);

    await tester.dragFrom(const Offset(2, 300), const Offset(500, 0));
    await tester.pumpAndSettle();

    expect(find.text('二级页面'), findsNothing);
    expect(find.text('打开'), findsOneWidget);
  });

  testWidgets('a short drag from the edge springs back', (tester) async {
    await pumpHome(tester);

    await tester.dragFrom(const Offset(2, 300), const Offset(40, 0));
    await tester.pumpAndSettle();

    expect(find.text('二级页面'), findsOneWidget);
  });

  testWidgets('dragging from the middle of the page does not pop it',
      (tester) async {
    await pumpHome(tester);

    await tester.dragFrom(const Offset(300, 300), const Offset(300, 0));
    await tester.pumpAndSettle();

    expect(find.text('二级页面'), findsOneWidget);
  });
}
