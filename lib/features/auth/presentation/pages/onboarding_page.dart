import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/auth/presentation/widgets/onboarding_hero.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final features = [
      OnboardingFeatureData(
        icon: AppIcons.auto_awesome_outlined,
        bgColor: const Color(0xFFE8F2FF),
        iconColor: const Color(0xFF007AFF),
        title: l10n.onboardingFeatureCaptureTitle,
        subtitle: l10n.onboardingFeatureCaptureSubtitle,
      ),
      OnboardingFeatureData(
        icon: AppIcons.groups_outlined,
        bgColor: const Color(0xFFFFE8E8),
        iconColor: const Color(0xFFFF5D5D),
        title: l10n.onboardingFeatureSpacesTitle,
        subtitle: l10n.onboardingFeatureSpacesSubtitle,
      ),
      OnboardingFeatureData(
        icon: AppIcons.notifications_active_outlined,
        bgColor: const Color(0xFFE8F9F1),
        iconColor: const Color(0xFF4CAF50),
        title: l10n.onboardingFeatureReminderTitle,
        subtitle: l10n.onboardingFeatureReminderSubtitle,
      ),
    ];
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: OnboardingHero(features: features),
      ),
    );
  }
}

