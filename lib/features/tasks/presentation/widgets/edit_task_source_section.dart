import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class EditTaskSourceSection extends StatelessWidget {
  const EditTaskSourceSection({
    super.key,
    required this.isDark,
    required this.onShowSourceText,
    required this.onShowAiRawResponse,
  });

  final bool isDark;
  final VoidCallback onShowSourceText;
  final VoidCallback onShowAiRawResponse;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SourceActionButton(
            isDark: isDark,
            icon: AppIcons.description_outlined,
            label: '查看原文',
            onTap: onShowSourceText,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _SourceActionButton(
            isDark: isDark,
            icon: AppIcons.bug_report_outlined,
            label: '查看返回值',
            onTap: onShowAiRawResponse,
          ),
        ),
      ],
    );
  }
}

class _SourceActionButton extends StatelessWidget {
  const _SourceActionButton({
    required this.isDark,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool isDark;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppPressMotion(
      enabled: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isDark ? AppColors.darkPrimary : AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTypography.captionBold.copyWith(
                  color: isDark ? AppColors.darkPrimary : AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

