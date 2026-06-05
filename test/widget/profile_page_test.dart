import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_menu_section.dart';
import 'package:allflow/features/profile/presentation/widgets/profile_user_card.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('profile page cards render without shadows', (tester) async {
    await tester.pumpWidget(
      _buildTestApp(
        Column(
          children: [
            ProfileUserCard(
              displayName: 'Theo',
              email: 'theo@example.com',
              onLogout: () {},
            ),
            ProfileMenuSection(
              title: '其他',
              items: [
                ProfileMenuItemData(
                  AppIcons.help_outline,
                  '帮助',
                  '查看常见问题',
                  ProfileMenuAction.help,
                ),
              ],
              onAction: (_, __) {},
            ),
          ],
        ),
      ),
    );

    final cards = tester.widgetList<AppCard>(find.byType(AppCard)).toList();
    expect(cards, hasLength(2));
    expect(cards.every((card) => !card.showShadow), isTrue);
  });
}

Widget _buildTestApp(Widget child) {
  return MaterialApp(
    locale: const Locale('zh', 'CN'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
    builder: (context, child) {
      context.l10n;
      return child!;
    },
  );
}
