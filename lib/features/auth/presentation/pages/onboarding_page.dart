import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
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
        bgColor: AppColors.aiBg,
        iconColor: AppColors.aiFg,
        title: l10n.onboardingFeatureCaptureTitle,
        subtitle: l10n.onboardingFeatureCaptureSubtitle,
      ),
      OnboardingFeatureData(
        icon: AppIcons.groups_outlined,
        bgColor: AppColors.sharedBg,
        iconColor: AppColors.sharedFg,
        title: l10n.onboardingFeatureSpacesTitle,
        subtitle: l10n.onboardingFeatureSpacesSubtitle,
      ),
      OnboardingFeatureData(
        icon: AppIcons.notifications_active_outlined,
        bgColor: AppColors.successSoft,
        iconColor: AppColors.success,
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

