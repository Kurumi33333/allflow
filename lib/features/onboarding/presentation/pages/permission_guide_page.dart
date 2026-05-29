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
      setState(() => _notificationGranted = granted);
    } finally {
      setState(() => _requesting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPageScaffold(
      safeArea: true,
      body: Padding(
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
                '开启通知提醒',
                style: AppTypography.headlineMedium.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.md3),
              Text(
                'CampusTodo 需要通知权限来提醒你即将到来的任务截止日期。开启后，你将收到：',
                textAlign: TextAlign.center,
                style: AppTypography.label.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PermissionGuideFeatureItem(
                icon: AppIcons.schedule,
                text: '截止前 1 天提醒',
              ),
              PermissionGuideFeatureItem(
                icon: AppIcons.access_alarm,
                text: '截止前 2 小时提醒',
              ),
              PermissionGuideFeatureItem(
                icon: AppIcons.warning_amber,
                text: '逾期后每日提醒',
              ),
              const Spacer(),
              SizedBox(
                child: AppButton(
                  onPressed:
                      _requesting ? null : _requestNotificationPermission,
                  label: _notificationGranted ? '已开启' : '开启通知权限',
                  loading: _requesting,
                  size: AppActionSize.lg,
                ),
              ),
              const SizedBox(height: AppSpacing.md3),
              AppButton(
                onPressed: () => Navigator.of(context).maybePop(),
                label: '稍后再说',
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
                expand: false,
              ),
              const SizedBox(height: AppSpacing.md),
            ],
        ),
      ),
    );
  }
}
