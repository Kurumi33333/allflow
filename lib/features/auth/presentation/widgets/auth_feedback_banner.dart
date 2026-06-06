import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';

class AuthFeedbackBanner extends StatelessWidget {
  const AuthFeedbackBanner({
    super.key,
    required this.message,
    this.isSuccess = false,
  });

  final String message;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isSuccess ? theme.colorScheme.primary : AppColors.error;
    final backgroundColor = color.withValues(alpha: 0.08);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md3),
      decoration: ShapeDecoration(
        color: backgroundColor,
        shape: AppShapes.smoothRect(AppRadius.sm),
      ),
      child: Text(
        message,
        style: TextStyle(color: color),
      ),
    );
  }
}
