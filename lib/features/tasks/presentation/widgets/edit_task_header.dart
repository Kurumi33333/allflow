import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskHeader extends StatelessWidget {
  const EditTaskHeader({
    super.key,
    required this.isDark,
    required this.title,
    required this.onSave,
    this.onDelete,
  });

  final bool isDark;
  final String title;
  final VoidCallback onSave;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
      child: Row(
        children: [
          AppIconButton(
            icon: AppIcons.arrow_back_ios_new,
            tooltip: '返回',
            variant: AppActionVariant.tertiary,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              title,
              style: AppTypography.navTitle.copyWith(
                color:
                    isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
              ),
            ),
          ),
          if (onDelete != null)
            AppIconButton(
              icon: AppIcons.delete_outline,
              tooltip: context.l10n.commonDelete,
              variant: AppActionVariant.tertiary,
              onPressed: onDelete,
            ),
          AppButton(
            onPressed: onSave,
            label: context.l10n.commonSave,
            variant: AppActionVariant.secondary,
            size: AppActionSize.sm,
            expand: false,
          ),
        ],
      ),
    );
  }
}
