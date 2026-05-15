import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/home/presentation/pages/today_page.dart';

void main() {
  group('TodayPage', () {
    testWidgets('renders without crashing', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: TodayPage()),
        ),
      );
      await tester.pump();
      expect(find.byType(TodayPage), findsOneWidget);
    });

    testWidgets('shows today section header', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: TodayPage()),
        ),
      );
      await tester.pump();
      // Should find the "Today" text somewhere
      expect(find.text('今天'), findsWidgets);
    });

    testWidgets('shows floating action button', (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(home: TodayPage()),
        ),
      );
      await tester.pump();
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });
  });
}
