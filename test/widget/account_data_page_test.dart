import 'package:allflow/features/settings/presentation/pages/account_data_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('account data page exposes export and account deletion actions',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const AccountDataPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('账号数据'), findsOneWidget);
    expect(find.text('导出 JSON'), findsOneWidget);
    expect(find.text('删除账号'), findsNWidgets(2));
  });
}
