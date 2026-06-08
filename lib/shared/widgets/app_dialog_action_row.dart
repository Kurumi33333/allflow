import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

class AppDialogActionRow extends StatelessWidget {
  const AppDialogActionRow({
    super.key,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
    this.confirmVariant = AppActionVariant.primary,
  });

  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final AppActionVariant confirmVariant;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            onPressed: onCancel,
            label: cancelLabel,
            variant: AppActionVariant.tertiary,
            size: AppActionSize.sm,
            radius: AppRadius.dialogAction,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppButton(
            onPressed: onConfirm,
            label: confirmLabel,
            variant: confirmVariant,
            size: AppActionSize.sm,
            radius: AppRadius.dialogAction,
          ),
        ),
      ],
    );
  }
}
