import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class OcrPreviewHeader extends StatelessWidget {
  const OcrPreviewHeader({
    super.key,
    required this.isDark,
    required this.title,
    required this.onBack,
    required this.onUseText,
  });

  final bool isDark;
  final String title;
  final VoidCallback onBack;
  final VoidCallback onUseText;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: Icon(
            AppIcons.arrow_back_ios_new,
            size: 20,
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
          onPressed: onBack,
        ),
        const Spacer(),
        Text(
          title,
          style: AppTypography.navTitle.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onUseText,
          child: Text(
            '使用文本',
            style: TextStyle(
              color: isDark ? AppColors.darkPrimary : AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

