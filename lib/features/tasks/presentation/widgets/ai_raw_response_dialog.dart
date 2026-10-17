import 'package:allflow/shared/widgets/app_dialog.dart';
import 'dart:convert';

import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:flutter/material.dart';

const _monospaceStyle = TextStyle(
  fontFamily: 'monospace',
  fontSize: 12,
  height: 1.4,
);

String formatAiRawResponse(String? rawResponse) {
  if (rawResponse == null || rawResponse.trim().isEmpty) {
    return '暂无 AI 原始返回。';
  }
  try {
    final decoded = jsonDecode(rawResponse);
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(decoded);
  } catch (_) {
    return rawResponse;
  }
}

Future<void> showAiRawResponseDialog(
  BuildContext context,
  String? rawResponse,
) async {
  final display = formatAiRawResponse(rawResponse);
  await showAppDialog<void>(
    context: context,
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      return AlertDialog(
        backgroundColor:
            isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised,
        title: const Text('AI 原始返回'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: SelectableText(display, style: _monospaceStyle),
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
