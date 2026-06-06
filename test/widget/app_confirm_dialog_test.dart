import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/app_confirm_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('confirm dialog arranges cancel and confirm actions horizontally',
      (tester) async {
    var confirmed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: TextButton(
                onPressed: () async {
                  confirmed = await showAppConfirmDialog(
                    context: context,
                    title: '删除任务',
                    message: '确定要删除这个任务吗？',
                    destructive: true,
                  );
                },
                child: const Text('open'),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final cancelRect = tester.getRect(find.text('取消'));
    final deleteRect = tester.getRect(find.text('删除'));

    expect((cancelRect.center.dy - deleteRect.center.dy).abs(), lessThan(1));
    expect(cancelRect.right, lessThan(deleteRect.left));

    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();

    expect(confirmed, isTrue);
  });
}
