import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/auth/presentation/widgets/onboarding_hero.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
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
        color: AppColors.primary,
        title: l10n.onboardingFeatureCaptureTitle,
        subtitle: l10n.onboardingFeatureCaptureSubtitle,
      ),
      OnboardingFeatureData(
        icon: AppIcons.groups_outlined,
        color: SettingsIconBadge.purple,
        title: l10n.onboardingFeatureSpacesTitle,
        subtitle: l10n.onboardingFeatureSpacesSubtitle,
      ),
      OnboardingFeatureData(
        icon: AppIcons.notifications_active_outlined,
        color: AppColors.success,
        title: l10n.onboardingFeatureReminderTitle,
        subtitle: l10n.onboardingFeatureReminderSubtitle,
      ),
    ];
    return AppPageScaffold(
      body: OnboardingHero(features: features),
    );
  }
}
