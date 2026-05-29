import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_progress_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows active state even with zero progress', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: InboxProgressPanel(
            done: 0,
            total: 1,
            progress: 0,
          ),
        ),
      ),
    );

    expect(find.text('今日进度'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.byType(AppCard), findsOneWidget);
  });

  testWidgets('shows progress state when tasks exist', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: InboxProgressPanel(
            done: 1,
            total: 3,
            progress: 0.33,
          ),
        ),
      ),
    );

    expect(find.text('今日进度'), findsOneWidget);
    expect(find.text('已完成'), findsOneWidget);
    expect(find.text('待完成'), findsOneWidget);
    expect(find.byType(AppCard), findsOneWidget);
  });

  testWidgets('uses a tighter active summary without the old subtitle',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 420,
              child: InboxProgressPanel(
                done: 2,
                total: 4,
                progress: 0.5,
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.byType(AppCard), findsOneWidget);
    expect(find.text('继续加油，保持专注'), findsNothing);
  });
}
