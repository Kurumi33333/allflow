import 'package:allflow/shared/widgets/app_diff_task_list_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('removed row collapses in place instead of jumping below',
      (tester) async {
    Widget build(List<String> items) => MaterialApp(
          home: Scaffold(
            body: AppDiffTaskListMotion<String>(
              items: items,
              itemKey: (item) => item,
              builder: (context, item) => SizedBox(
                height: 48,
                child: Text(item),
              ),
            ),
          ),
        );

    await tester.pumpWidget(build(['a', 'b', 'c', 'd']));
    await tester.pumpWidget(build(['a', 'b', 'd']));
    await tester.pump();

    final outgoingTop = tester.getTopLeft(find.text('c')).dy;
    final nextTop = tester.getTopLeft(find.text('d')).dy;
    expect(outgoingTop, lessThan(nextTop));

    await tester.pumpAndSettle();
    expect(find.text('c'), findsNothing);
  });
}
