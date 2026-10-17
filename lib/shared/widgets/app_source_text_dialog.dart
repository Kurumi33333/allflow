import 'package:allflow/shared/widgets/app_dialog.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_dialog_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

/// 通用文本展示对话框:标题 + 可滚动可选中的正文 + 关闭按钮。
///
/// 统一「原文 / 识别结果」等只读长文本的弹窗样式,替代各页重复实现。
/// [textStyle] 可覆盖正文样式(如等宽字体),默认 bodyMedium 主文本色。
Future<void> showAppSourceTextDialog(
  BuildContext context, {
  required String title,
  required String text,
  TextStyle? textStyle,
}) {
  return showAppDialog<void>(
    context: context,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      return AlertDialog(
        backgroundColor:
            isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
        title: Text(title),
        content: SizedBox(
          width: AppDialogTokens.contentWidth,
          child: SingleChildScrollView(
            child: SelectableText(
              text,
              style: textStyle ??
                  AppTypography.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
            ),
          ),
        ),
        actions: [
          AppButton(
            onPressed: () => Navigator.of(ctx).pop(),
            label: '关闭',
            variant: AppActionVariant.tertiary,
            size: AppActionSize.sm,
            expand: false,
          ),
        ],
      );
    },
  );
}
