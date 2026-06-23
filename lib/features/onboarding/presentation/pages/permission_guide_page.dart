import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/features/onboarding/presentation/widgets/permission_guide_feature_item.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return AppPageScaffold(
      safeArea: true,
      body: RepaintBoundary(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const Spacer(),
              Icon(
                AppIcons.notifications_outlined,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.permissionGuideTitle,
                style: AppTypography.headlineMedium.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.md3),
              Text(
                l10n.permissionGuideDescription,
                textAlign: TextAlign.center,
                style: AppTypography.label.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PermissionGuideFeatureItem(
                icon: AppIcons.schedule,
                text: l10n.permissionGuideFeature1,
              ),
              PermissionGuideFeatureItem(
                icon: AppIcons.access_alarm,
                text: l10n.permissionGuideFeature2,
              ),
              PermissionGuideFeatureItem(
                icon: AppIcons.warning_amber,
                text: l10n.permissionGuideFeature3,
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
                ),
              ),
              const SizedBox(height: AppSpacing.md3),
              AppButton(
                onPressed: () => Navigator.of(context).maybePop(),
                label: l10n.permissionGuideSkip,
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
                expand: false,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
