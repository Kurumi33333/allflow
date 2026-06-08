import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

late SharedPreferences _prefs;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = await SharedPreferences.getInstance();
  });

  testWidgets('join class dialog uses horizontal primary save action',
      (tester) async {
    await tester.pumpWidget(_buildTestApp(const LoginPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('加入空间'));
    await tester.pumpAndSettle();

    final cancelRect = tester.getRect(find.text('取消'));
    final saveRect = tester.getRect(find.text('保存'));
    expect((cancelRect.center.dy - saveRect.center.dy).abs(), lessThan(1));
    expect(cancelRect.right, lessThan(saveRect.left));

    final buttons = tester.widgetList<AppButton>(find.byType(AppButton));
    final cancelButton = buttons.singleWhere((button) => button.label == '取消');
    final saveButton = buttons.singleWhere((button) => button.label == '保存');

    expect(cancelButton.variant, AppActionVariant.tertiary);
    expect(saveButton.variant, AppActionVariant.primary);
    expect(cancelButton.radius, AppRadius.dialogAction);
    expect(saveButton.radius, AppRadius.dialogAction);
  });
}

Widget _buildTestApp(Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(_prefs),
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
      home: home,
      builder: (context, child) {
        context.l10n;
        return child!;
      },
    ),
  );
}
