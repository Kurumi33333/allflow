import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/auth/presentation/pages/register_page.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:allflow/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:allflow/features/auth/presentation/pages/onboarding_page.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/features/home/presentation/pages/today_page.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/l10n/app_localizations.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('zh_CN');
  });

  testWidgets('Onboarding page renders Chinese copy', (tester) async {
    await tester.pumpWidget(_buildTestApp(const OnboardingPage()));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.text('掌控你的校园节奏'), findsOneWidget);
    expect(find.text('开始使用'), findsOneWidget);
  });

  testWidgets('Login page renders Chinese validation messages', (tester) async {
    await tester.pumpWidget(_buildTestApp(const LoginPage()));
    await tester.pumpAndSettle();

    expect(find.text('登录'), findsOneWidget);
    expect(find.text('创建账号'), findsOneWidget);

    await tester.tap(find.text('登录'));
    await tester.pumpAndSettle();

    expect(find.text('请输入邮箱。'), findsOneWidget);
    expect(find.text('请输入密码。'), findsOneWidget);
  });

  testWidgets('Register page renders Chinese form copy', (tester) async {
    await tester.pumpWidget(_buildTestApp(const RegisterPage()));
    await tester.pumpAndSettle();

    expect(find.text('创建账号'), findsNWidgets(2));
    expect(find.text('设置你的 CampusTodo 资料'), findsOneWidget);
    expect(find.text('已有账号？去登录'), findsOneWidget);
  });

  testWidgets('Today page opens calendar and shows Chinese labels',
      (tester) async {
    await tester.pumpWidget(_buildTestApp(const TodayPage()));
    await tester.pumpAndSettle();

    expect(find.text('今天'), findsWidgets);
    expect(find.text('捕获任务'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(CalendarPage), findsOneWidget);
    expect(find.text('月视图'), findsOneWidget);
  });

  testWidgets('Capture page renders Chinese options and snackbar',
      (tester) async {
    await tester.pumpWidget(_buildTestApp(const CapturePage()));
    await tester.pumpAndSettle();

    expect(find.text('粘贴文本'), findsOneWidget);
    expect(find.text('语音输入'), findsOneWidget);
    expect(find.text('手动录入'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_upward));
    await tester.pumpAndSettle();

    expect(find.text('请先输入任务内容。'), findsOneWidget);
  });

  testWidgets('Calendar page renders Chinese empty state and button',
      (tester) async {
    await tester.pumpWidget(_buildTestApp(const CalendarPage()));
    await tester.pumpAndSettle();

    expect(find.text('月视图'), findsOneWidget);
    expect(find.textContaining('项任务'), findsOneWidget);
  });

  testWidgets('Edit task page renders Chinese field labels', (tester) async {
    await tester.pumpWidget(_buildTestApp(const EditTaskPage()));
    await tester.pumpAndSettle();

    expect(find.text('编辑任务'), findsOneWidget);
    expect(find.text('截止时间'), findsOneWidget);
    expect(find.text('提醒'), findsOneWidget);
    expect(find.text('来源上下文'), findsOneWidget);
  });

  testWidgets('Review drafts page renders Chinese actions', (tester) async {
    await tester.pumpWidget(_buildTestApp(const ReviewDraftsPage()));
    await tester.pumpAndSettle();

    expect(find.byType(ReviewDraftsPage), findsOneWidget);
    expect(find.text('确认草稿'), findsOneWidget);
    expect(find.text('加入我的待办'), findsOneWidget);
    expect(find.text('发布到空间'), findsOneWidget);
    expect(find.text('确认并全部保存'), findsOneWidget);
  });
}

Widget _buildTestApp(Widget home) {
  return MaterialApp(
    locale: const Locale('zh', 'CN'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
    builder: (context, child) {
      context.l10n;
      return child!;
    },
  );
}
