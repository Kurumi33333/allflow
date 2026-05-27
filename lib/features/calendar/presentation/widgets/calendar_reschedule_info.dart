import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class CalendarRescheduleInfo extends StatelessWidget {
  const CalendarRescheduleInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.l10n;
    return AppCard(
      backgroundColor:
          isDark ? AppColors.darkSurfaceSecondary : AppColors.surfaceSecondary,
      showShadow: false,
      child: Row(
        children: [
          Icon(
            AppIcons.drag_indicator_outlined,
            color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              l10n.calendarRescheduleHint,
              style: AppTypography.meta.copyWith(
                color: isDark ? AppColors.darkTextTertiary : AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

