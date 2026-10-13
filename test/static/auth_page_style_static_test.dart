import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  Iterable<File> authDartFiles() {
    return Directory('lib/features/auth/presentation')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
  }

  test('auth pages use smooth app shapes instead of hard material radii', () {
    for (final file in authDartFiles()) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('BorderRadius.')), reason: file.path);
      expect(source, isNot(contains('RoundedRectangleBorder')),
          reason: file.path);
      expect(source, isNot(contains('OutlineInputBorder')), reason: file.path);
    }

    final textField =
        File('lib/features/auth/presentation/widgets/auth_text_field.dart')
            .readAsStringSync();
    final feedback =
        File('lib/features/auth/presentation/widgets/auth_feedback_banner.dart')
            .readAsStringSync();

    expect(textField, contains('AppShapes.smoothInputBorder'));
    expect(feedback, contains('AppShapes.smoothRect'));
  });

  test('auth route changes stay on the shared app transition path', () {
    for (final file in authDartFiles()) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('MaterialPageRoute')), reason: file.path);
      expect(source, isNot(contains('Navigator.of(context).push')),
          reason: file.path);
      expect(source, isNot(contains('Navigator.push')), reason: file.path);
      expect(source, isNot(contains('NoTransitionPage')), reason: file.path);
    }

    final router = File('lib/core/router/app_router.dart').readAsStringSync();
    expect(router, contains('CustomTransitionPage<void>'));
    expect(router, contains('_buildAuthPage(state, const OnboardingPage())'));
    expect(router, contains('_buildAuthPage(state, const LoginPage())'));
    expect(router, contains('_buildAuthPage(state, const RegisterPage())'));
    expect(router, contains('appRouteTransition('));
    expect(router, isNot(contains('appSecondaryPageRouteTransition(')));
    expect(router, isNot(contains('appPageRouteTransition(')));
    expect(router, isNot(contains('NoTransitionPage')));

    final appTheme = File('lib/core/theme/app_theme.dart').readAsStringSync();
    expect(appTheme, contains('AppPageTransitionsBuilder()'));
  });

  test('auth page visual dimensions are tokenized', () {
    final shell =
        File('lib/features/auth/presentation/widgets/auth_page_shell.dart')
            .readAsStringSync();
    final hero =
        File('lib/features/auth/presentation/widgets/onboarding_hero.dart')
            .readAsStringSync();
    final loginForm =
        File('lib/features/auth/presentation/widgets/login_form.dart')
            .readAsStringSync();
    final registerForm =
        File('lib/features/auth/presentation/widgets/register_form.dart')
            .readAsStringSync();

    expect(shell, contains('this.horizontalPadding = AppSpacing.xl'));
    expect(shell, contains('this.bottomPadding = AppSpacing.pageBottom'));

    expect(hero, isNot(contains('width: 88')));
    expect(hero, isNot(contains('height: 88')));
    expect(hero, isNot(contains('top: 14')));
    expect(hero, isNot(contains('right: 14')));
    expect(hero, isNot(contains('width: 10')));
    expect(hero, isNot(contains('height: 10')));
    expect(hero, contains('AppIconTokens.onboardingHeroBadgeSize'));
    expect(hero, contains('AppIconTokens.onboardingHeroStatusDotSize'));
    expect(hero, contains('AppIconTokens.onboardingHeroStatusDotInset'));

    expect(loginForm, isNot(contains('size: 14')));
    expect(loginForm, contains('AppIconTokens.xs'));
    expect(loginForm, contains('radius: AppRadius.authAction'));
    expect(registerForm, contains('radius: AppRadius.authAction'));
  });
}
