import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/auth/presentation/widgets/auth_field_group.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class OnboardingFeatureData {
  const OnboardingFeatureData({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
}

class OnboardingHero extends StatelessWidget {
  const OnboardingHero({super.key, required this.features});

  final List<OnboardingFeatureData> features;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          0,
          AppSpacing.pageHorizontal,
          AppSpacing.lg,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight - AppSpacing.lg,
          ),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xl),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: AppIconTokens.onboardingHeroBadgeSize,
                          height: AppIconTokens.onboardingHeroBadgeSize,
                          decoration: ShapeDecoration(
                            color: colors.primary,
                            shape: AppShapes.smoothRect(AppRadius.md),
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
                                right:
                                    AppIconTokens.onboardingHeroStatusDotInset,
                                child: Container(
                                  width:
                                      AppIconTokens.onboardingHeroStatusDotSize,
                                  height:
                                      AppIconTokens.onboardingHeroStatusDotSize,
                                  decoration: ShapeDecoration(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    shape: AppShapes.circle(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        l10n.onboardingTitle,
                        textAlign: TextAlign.center,
                        style: AppTypography.displayLarge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md3),
                      Text(
                        l10n.onboardingSubtitle,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyLarge.copyWith(
                          color: colors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AuthFieldGroup(
                        children: [
                          for (final f in features) _FeatureItem(data: f),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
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
                  backgroundColor: colors.surfaceRaised,
                  radius: AppRadius.authAction,
                ),
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: AppPressableSurface(
                    onPressed: () => context.push(AppRoutes.terms),
                    semanticLabel: l10n.onboardingTermsNotice,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      l10n.onboardingTermsNotice,
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({required this.data});

  static const double _badgeSize = 44;
  static const double _badgeRadius = 11;

  final OnboardingFeatureData data;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          DecoratedBox(
            decoration: ShapeDecoration(
              color: data.color,
              shape: AppShapes.smoothRect(_badgeRadius),
            ),
            child: SizedBox(
              width: _badgeSize,
              height: _badgeSize,
              child: Icon(
                data.icon,
                color: Colors.white,
                size: AppIconTokens.iconSizeSm + 4,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: AppTypography.titleMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.micro),
                Text(
                  data.subtitle,
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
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
