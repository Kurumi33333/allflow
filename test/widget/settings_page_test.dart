import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('settings profile and groups use lighter hierarchy radii',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final appCards = tester.widgetList<AppCard>(find.byType(AppCard)).toList();

    expect(appCards, isNotEmpty);
    expect(appCards.first.borderRadius ?? AppRadius.card, AppRadius.sm);
    expect(appCards.skip(1).first.borderRadius ?? AppRadius.card, AppRadius.sm);
  });

  testWidgets('settings page uses top bar and unified top gap', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listView = tester.widget<ListView>(find.byType(ListView));
    final padding = listView.padding! as EdgeInsets;
    final pageContext = tester.element(find.byType(SettingsPage));

    expect(find.byType(AppGlassAppBar), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(AppHeaderRoundIconAction), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(tester.getSize(find.byType(AppBar)).height, kToolbarHeight);
    expect(
      padding.top,
      AppPageLayoutTokens.appBarHeaderActionContentInset(pageContext),
    );
  });
}
