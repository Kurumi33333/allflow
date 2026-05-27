import 'package:allflow/features/onboarding/presentation/widgets/permission_guide_feature_item.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/services/notifications/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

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
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Icon(
                AppIcons.notifications_outlined,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                '开启通知提醒',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'CampusTodo 需要通知权限来提醒你即将到来的任务截止日期。开启后，你将收到：',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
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
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _requesting ? null : _requestNotificationPermission,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    elevation: 0,
                  ),
                  child: _requesting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _notificationGranted ? '已开启' : '开启通知权限',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(
                  '稍后再说',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

