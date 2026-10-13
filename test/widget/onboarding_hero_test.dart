import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_theme.dart';
import 'package:allflow/features/auth/presentation/pages/onboarding_page.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('onboarding hero uses a single-layer white brand icon',
      (tester) async {
    await tester.pumpWidget(const _OnboardingTestApp());
    await tester.pumpAndSettle();

    final heroIcon = tester.widget<Icon>(
      find.byIcon(AppIcons.fact_check_rounded).first,
    );

    expect(heroIcon.color, Colors.white);
    expect(find.byIcon(AppIcons.check_rounded), findsNothing);
  });

  testWidgets('onboarding hero keeps generous top spacing', (tester) async {
    await tester.pumpWidget(const _OnboardingTestApp());
    await tester.pumpAndSettle();

    final scrollableTop = tester.getTopLeft(find.byType(SingleChildScrollView));
    final heroTop = tester.getTopLeft(find.byIcon(AppIcons.fact_check_rounded));

    expect(heroTop.dy - scrollableTop.dy, greaterThanOrEqualTo(AppSpacing.xl));
  });

  testWidgets('feature subtitles use dark theme secondary text color',
      (tester) async {
    await tester.pumpWidget(_OnboardingTestApp(theme: AppTheme.dark));

    final l10n = AppLocalizations.of(
      tester.element(find.byType(OnboardingPage)),
    )!;
    final subtitles = [
      l10n.onboardingFeatureCaptureSubtitle,
      l10n.onboardingFeatureSpacesSubtitle,
      l10n.onboardingFeatureReminderSubtitle,
    ];

    for (final subtitle in subtitles) {
      final text = tester.widget<Text>(find.text(subtitle));
      expect(text.style?.color, AppTheme.dark.colorScheme.onSurfaceVariant);
    }
  });

  testWidgets('onboarding actions are vertical smooth buttons', (tester) async {
    await tester.pumpWidget(const _OnboardingTestApp());
    await tester.pumpAndSettle();

    final startedRect = tester.getRect(find.text('开始使用'));
    final signInRect = tester.getRect(find.text('登录'));
    expect((startedRect.center.dx - signInRect.center.dx).abs(), lessThan(1));
    expect(startedRect.bottom, lessThan(signInRect.top));

    final buttons = tester.widgetList<AppButton>(find.byType(AppButton));
    expect(
      buttons.every((button) => button.radius == AppRadius.authAction),
      isTrue,
    );

    final buttonMaterials = tester.widgetList<Material>(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(Material),
      ),
    );
    expect(
      buttonMaterials
          .every((material) => material.shape is SmoothRectangleBorder),
      isTrue,
    );
    expect(
      buttonMaterials
          .every((material) => material.clipBehavior == Clip.antiAlias),
      isTrue,
    );

    final buttonInks = tester.widgetList<Ink>(
      find.descendant(
        of: find.byType(AppButton),
        matching: find.byType(Ink),
      ),
    );
    expect(
      buttonInks.every((ink) {
        final decoration = ink.decoration;
        return decoration is ShapeDecoration &&
            decoration.shape == AppShapes.smoothRect(AppRadius.authAction);
      }),
      isTrue,
    );

    final firstShape = buttonMaterials.first.shape! as SmoothRectangleBorder;
    expect(firstShape.borderRadius.topLeft.x, AppRadius.authAction);
    expect(
      firstShape.borderRadius.topLeft.cornerSmoothing,
      AppShapeTokens.cornerSmoothing,
    );
  });
}

class _OnboardingTestApp extends StatelessWidget {
  const _OnboardingTestApp({this.theme});

  final ThemeData? theme;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: theme ?? AppTheme.light,
      locale: const Locale('zh', 'CN'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const OnboardingPage(),
      builder: (context, child) {
        context.l10n;
        return child!;
      },
    );
  }
}
