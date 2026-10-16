import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/auth/presentation/pages/product_policy_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('privacy page identifies its draft and data controls',
      (tester) async {
    await tester.pumpWidget(_localizedApp(
      const ProductPolicyPage(kind: ProductPolicyKind.privacy),
    ));

    expect(find.text('隐私与数据说明'), findsOneWidget);
    expect(find.textContaining('产品说明草稿'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('导出与删除'), 240);
    expect(find.text('导出与删除'), findsOneWidget);
  });

  testWidgets('terms page explains AI review and account controls',
      (tester) async {
    await tester.pumpWidget(_localizedApp(
      const ProductPolicyPage(kind: ProductPolicyKind.terms),
    ));

    expect(find.text('服务条款'), findsOneWidget);
    expect(find.text('智能解析'), findsOneWidget);
    expect(find.text('账号管理'), findsOneWidget);
  });
}

Widget _localizedApp(Widget home) {
  return MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('zh', 'CN'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: home,
  );
}
