import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/home/presentation/widgets/today_dashboard_card.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders greeting counts and avatar initial', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TodayDashboardCard(
            displayName: '小明',
            todayPendingCount: 3,
            sharedCount: 2,
          ),
        ),
      ),
    );

    expect(find.text('Hi, 小明'), findsOneWidget);
    expect(find.text('你今日有 3 项任务待完成'), findsOneWidget);
    expect(find.text('今日任务'), findsOneWidget);
    expect(find.text('共享任务'), findsOneWidget);
    expect(find.text('3'), findsWidgets);
    expect(find.text('2'), findsWidgets);
    expect(find.text('小'), findsOneWidget);
  });

  testWidgets('falls back to user when display name empty', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TodayDashboardCard(
            displayName: '',
            todayPendingCount: 0,
            sharedCount: 0,
          ),
        ),
      ),
    );

    expect(find.text('Hi, 用户'), findsOneWidget);
  });

  testWidgets('uses app card surface token', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TodayDashboardCard(
            displayName: '小明',
            todayPendingCount: 1,
            sharedCount: 1,
          ),
        ),
      ),
    );

    final appCard = tester.widget<AppCard>(find.byType(AppCard));
    expect(appCard.backgroundColor, AppColors.surfaceRaised);
    final material = tester.widget<Material>(
      find.descendant(
          of: find.byType(AppCard), matching: find.byType(Material)),
    );
    expect(material.color, AppColors.surfaceRaised);
  });

  testWidgets('supports large text scale without overflow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
          child: const Scaffold(
            body: Center(
              child: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TodayDashboardCard(
                      displayName: '非常非常长的用户名测试',
                      todayPendingCount: 12,
                      sharedCount: 3,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
