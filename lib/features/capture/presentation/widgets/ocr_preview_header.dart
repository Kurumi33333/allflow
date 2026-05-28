import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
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
        AppIconButton(
          icon: AppIcons.arrow_back_ios_new,
          tooltip: '返回',
          variant: AppActionVariant.tertiary,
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
        AppButton(
          onPressed: onUseText,
          label: '使用文本',
          variant: AppActionVariant.secondary,
          size: AppActionSize.sm,
          expand: false,
        ),
      ],
    );
  }
}
