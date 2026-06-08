import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:flutter/material.dart';

class AppNotificationDot extends StatelessWidget {
  const AppNotificationDot({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: AppIconTokens.notificationDotSize,
      height: AppIconTokens.notificationDotSize,
      decoration: BoxDecoration(
        color: AppColors.danger,
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark ? AppColors.darkSurface : AppColors.background,
          width: AppIconTokens.notificationDotBorderWidth,
        ),
      ),
    );
  }
}
