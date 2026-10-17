import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/onboarding/presentation/widgets/permission_guide_feature_item.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/features/settings/presentation/widgets/settings_icon_badge.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/app_page_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';

class PermissionGuidePage extends StatefulWidget {
  const PermissionGuidePage({super.key});

  @override
  State<PermissionGuidePage> createState() => _PermissionGuidePageState();
}

class _PermissionGuidePageState extends State<PermissionGuidePage> {
  bool _notificationGranted = false;
  bool _requesting = false;

  Future<void> _requestNotificationPermission() async {
    setState(() => _requesting = true);
    try {
      final granted = await NotificationService.instance.requestPermission();
      if (!mounted) return;
      setState(() => _notificationGranted = granted);
      if (granted) {
        Navigator.of(context).maybePop();
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  Widget _divider(AppColorsExtension colors) => Divider(
        height: 1,
        thickness: 0.5,
        indent: AppActionTokens.settingsDividerIndent,
        color: colors.border,
      );

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    return AppPageScaffold(
      safeArea: true,
      body: RepaintBoundary(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: colors.primary,
                    shape: AppShapes.smoothRect(AppRadius.md),
                  ),
                  child: SizedBox(
                    width: AppIconTokens.onboardingHeroBadgeSize,
                    height: AppIconTokens.onboardingHeroBadgeSize,
                    child: Icon(
                      AppIcons.notifications_outlined,
                      size: AppIconTokens.onboardingHeroIconSize,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.permissionGuideTitle,
                textAlign: TextAlign.center,
                style: AppTypography.headlineMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md3),
              Text(
                l10n.permissionGuideDescription,
                textAlign: TextAlign.center,
                style: AppTypography.label.copyWith(
                  color: colors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: colors.surfaceRaised,
                  shape: AppShapes.smoothRect(AppSpacing.lg),
                ),
                child: Column(
                  children: [
                    PermissionGuideFeatureItem(
                      icon: AppIcons.schedule,
                      color: AppColors.primary,
                      text: l10n.permissionGuideFeature1,
                    ),
                    _divider(colors),
                    PermissionGuideFeatureItem(
                      icon: AppIcons.access_alarm,
                      color: SettingsIconBadge.orange,
                      text: l10n.permissionGuideFeature2,
                    ),
                    _divider(colors),
                    PermissionGuideFeatureItem(
                      icon: AppIcons.warning_amber,
                      color: SettingsIconBadge.red,
                      text: l10n.permissionGuideFeature3,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                child: AppButton(
                  onPressed:
                      _requesting ? null : _requestNotificationPermission,
                  label: _notificationGranted
                      ? l10n.permissionGuideButtonDone
                      : l10n.permissionGuideButton,
                  loading: _requesting,
                  size: AppActionSize.lg,
                  radius: AppRadius.authAction,
                ),
              ),
              const SizedBox(height: AppSpacing.md3),
              Center(
                child: AppButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  label: l10n.permissionGuideSkip,
                  variant: AppActionVariant.tertiary,
                  size: AppActionSize.sm,
                  expand: false,
                  backgroundColor: colors.surfaceRaised,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
