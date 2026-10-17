import 'package:allflow/shared/widgets/app_dialog.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

/// 通用确认弹窗：title + message + [取消, 确认]。确认按钮可选 danger 变体。
/// 返回 true 表示用户点了确认；其它情况返回 false。
Future<bool> showAppConfirmDialog({
  required BuildContext context,
  required String title,
  String? message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final l10n = context.l10n;
  final result = await showAppDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                label: cancelLabel ?? l10n.commonCancel,
                variant: AppActionVariant.tertiary,
                size: AppActionSize.sm,
                radius: AppRadius.dialogAction,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: AppButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                label: confirmLabel ?? l10n.commonDelete,
                variant: destructive
                    ? AppActionVariant.danger
                    : AppActionVariant.primary,
                size: AppActionSize.sm,
                radius: AppRadius.dialogAction,
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return result == true;
}
