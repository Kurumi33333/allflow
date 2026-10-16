import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/profile/data/support_feedback_repository.dart';
import 'package:allflow/features/profile/presentation/pages/help_feedback_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('help page submits feedback through its repository',
      (tester) async {
    final repository = _FeedbackRepositoryFake();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supportFeedbackRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const HelpFeedbackPage(),
          builder: (context, child) {
            context.l10n;
            return child!;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(TextFormField));
    await tester.enterText(find.byType(TextFormField), '提醒没有按设定时间触发');
    await tester.tap(find.text('提交反馈'));
    await tester.pumpAndSettle();

    expect(repository.category, 'bug');
    expect(repository.message, '提醒没有按设定时间触发');
    expect(find.text('反馈已提交，谢谢。'), findsOneWidget);
  });
}

class _FeedbackRepositoryFake implements SupportFeedbackRepository {
  String? category;
  String? message;

  @override
  Future<void> submit({
    required String category,
    required String message,
    String? appVersion,
    String? platform,
  }) async {
    this.category = category;
    this.message = message;
  }
}
