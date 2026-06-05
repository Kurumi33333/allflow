import 'package:allflow/core/providers/shared_preferences_provider.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/features/settings/presentation/pages/settings_page.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_edit_profile_section.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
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
          theme: ThemeData(platform: TargetPlatform.iOS),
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
    expect(find.byType(BackdropFilter), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Container && widget.color == AppColors.background,
      ),
      findsOneWidget,
    );
    expect(tester.getSize(find.byType(AppBar)).height, kToolbarHeight);
    expect(
      padding.top,
      AppPageLayoutTokens.appBarHeaderActionContentInset(pageContext),
    );
  });

  testWidgets('settings expandable sections use shared reveal motion',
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

    expect(find.byType(AppMotionReveal), findsNWidgets(2));

    await tester.scrollUntilVisible(
      find.byType(SettingsEditProfileSection),
      300,
    );
    await tester.pump();

    expect(find.byType(AppMotionReveal), findsNWidgets(3));
  });

  testWidgets('settings edit profile expands through shared reveal motion',
      (tester) async {
    var expanded = false;
    final formKey = GlobalKey<FormState>();
    final displayNameController = TextEditingController(text: 'Theo');
    final emailController = TextEditingController(text: 'theo@example.com');
    addTearDown(displayNameController.dispose);
    addTearDown(emailController.dispose);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('zh', 'CN'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return SettingsEditProfileSection(
                isDark: false,
                l10n: AppLocalizations.of(context)!,
                isSaving: false,
                profileExpanded: expanded,
                displayName: 'Theo',
                profileFormKey: formKey,
                displayNameController: displayNameController,
                emailController: emailController,
                onToggleProfile: () => setState(() => expanded = !expanded),
                onResetProfile: () async {},
                onSaveProfile: () async {},
              );
            },
          ),
        ),
      ),
    );

    expect(find.byType(AppMotionReveal), findsOneWidget);
    expect(find.text('账号资料'), findsNothing);

    await tester.tap(find.text('编辑资料'));
    await tester.pump();
    await tester.pump(AppMotion.fast);

    expect(find.text('账号资料'), findsOneWidget);
    expect(find.byType(AppMotionReveal), findsOneWidget);
  });
}
