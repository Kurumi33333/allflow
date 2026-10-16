import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:go_router/go_router.dart';

class OnboardingFeatureData {
  const OnboardingFeatureData({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final String title;
  final String subtitle;
}

class OnboardingHero extends StatelessWidget {
  const OnboardingHero({super.key, required this.features});

  final List<OnboardingFeatureData> features;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl, 0, AppSpacing.xl, AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: AppIconTokens.onboardingHeroBadgeSize,
            height: AppIconTokens.onboardingHeroBadgeSize,
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.primary.withValues(alpha: 0.72),
                ],
              ),
              shape: AppShapes.smoothRect(AppRadius.sm),
              shadows: AppMotion.reduceExpensiveEffects(context)
                  ? null
                  : AppShadows.tinted(
                      theme.colorScheme.primary,
                      blur: 20,
                      y: 10,
                      alpha: 0.18,
                    ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  AppIcons.fact_check_rounded,
                  color: Colors.white,
                  size: AppIconTokens.onboardingHeroIconSize,
                ),
                Positioned(
                  top: AppIconTokens.onboardingHeroStatusDotInset,
                  right: AppIconTokens.onboardingHeroStatusDotInset,
                  child: Container(
                    width: AppIconTokens.onboardingHeroStatusDotSize,
                    height: AppIconTokens.onboardingHeroStatusDotSize,
                    decoration: ShapeDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: AppShapes.circle(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.pageHorizontal),
          Text(
            l10n.onboardingTitle,
            textAlign: TextAlign.center,
            style: AppTypography.displayLarge.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.md3),
          Text(
            l10n.onboardingSubtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodyLarge.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ...features.map(
            (f) => _FeatureItem(
              icon: f.icon,
              bgColor: f.bgColor,
              iconColor: f.iconColor,
              title: f.title,
              subtitle: f.subtitle,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            onPressed: () => context.go(AppRoutes.register),
            label: l10n.onboardingGetStarted,
            size: AppActionSize.lg,
            radius: AppRadius.authAction,
          ),
          const SizedBox(height: AppSpacing.md3),
          AppButton(
            onPressed: () => context.go(AppRoutes.login),
            label: l10n.onboardingSignIn,
            variant: AppActionVariant.tertiary,
            size: AppActionSize.lg,
            radius: AppRadius.authAction,
          ),
          const SizedBox(height: AppSpacing.md3),
          InkWell(
            onTap: () => context.push(AppRoutes.terms),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Text(
              l10n.onboardingTermsNotice,
              style: AppTypography.micro.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.icon,
    required this.bgColor,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color bgColor;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.pageHorizontal),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md3),
            decoration: ShapeDecoration(
              color: bgColor,
              shape: AppShapes.smoothRect(AppRadius.sm),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleMedium.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
