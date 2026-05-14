import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:allflow/main.dart';
import 'package:allflow/features/auth/presentation/pages/onboarding_page.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/features/navigation/presentation/pages/main_navigation_holder.dart';
import 'package:allflow/features/home/presentation/pages/today_page.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/features/spaces/presentation/pages/shared_pool_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';

void main() {
  testWidgets('App starts on onboarding', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text('Master Your Campus Life'), findsOneWidget);
  });

  testWidgets('Login shows main nav', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(MainNavigationHolder), findsOneWidget);
  });

  testWidgets('Today opens calendar', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TodayPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();

    expect(find.textContaining('Tasks'), findsOneWidget);
  });

  testWidgets('Today opens capture', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TodayPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Capture'));
    await tester.pumpAndSettle();

    expect(find.byType(CapturePage), findsOneWidget);
  });

  testWidgets('Today opens spaces', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TodayPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Shared Tasks Pending'));
    await tester.pumpAndSettle();

    expect(find.byType(SpacesPage), findsOneWidget);
  });

  testWidgets('Capture opens review drafts', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CapturePage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Paste Text'));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewDraftsPage), findsOneWidget);
  });

  testWidgets('Spaces view all opens shared pool', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SpacesPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();

    expect(find.byType(SharedPoolPage), findsOneWidget);
  });
}
