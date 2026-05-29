import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:intl/intl.dart';

class CalendarMonthHeader extends StatelessWidget {
  const CalendarMonthHeader({
    super.key,
    required this.visibleMonth,
    required this.selectedDate,
    required this.localeTag,
    required this.monthTaskCount,
    required this.isExpanded,
    required this.isDark,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onToggleExpanded,
  });

  final DateTime visibleMonth;
  final DateTime selectedDate;
  final String localeTag;
  final int monthTaskCount;
  final bool isExpanded;
  final bool isDark;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _MonthNavButton(
          icon: AppIcons.chevron_left_rounded,
          isDark: isDark,
          onTap: onPreviousMonth,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat.yMMMM(localeTag).format(visibleMonth),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.headlineMedium.copyWith(
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                isExpanded
                    ? context.l10n.calendarTaskCount(monthTaskCount)
                    : DateFormat.MMMMd(localeTag).format(selectedDate),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: isDark
                      ? AppColors.darkTextTertiary
                      : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        _CalendarViewToggleButton(
          isDark: isDark,
          isExpanded: isExpanded,
          onTap: onToggleExpanded,
        ),
        const SizedBox(width: AppSpacing.sm),
        _MonthNavButton(
          icon: AppIcons.chevron_right_rounded,
          isDark: isDark,
          onTap: onNextMonth,
        ),
      ],
    );
  }
}

class _CalendarViewToggleButton extends StatelessWidget {
  const _CalendarViewToggleButton({
    required this.isDark,
    required this.isExpanded,
    required this.onTap,
  });

  final bool isDark;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppButton(
      label: isExpanded ? l10n.commonHide : l10n.commonShow,
      leading: Icon(
        isExpanded
            ? AppIcons.unfold_less_rounded
            : AppIcons.unfold_more_rounded,
        size: AppIconTokens.smPlus,
      ),
      onPressed: onTap,
      variant: AppActionVariant.tertiary,
      size: AppActionSize.md,
      expand: false,
      backgroundColor: AppColors.surface,
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  const _MonthNavButton({
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppIconButton(
      icon: icon,
      tooltip: l10n.calendarSwitchMonth,
      onPressed: onTap,
      variant: AppActionVariant.tertiary,
      shape: AppIconButtonShape.roundedRect,
      size: AppActionSize.md,
      backgroundColor: AppColors.surface,
    );
  }
}
