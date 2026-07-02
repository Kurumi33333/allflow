import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:intl/intl.dart';

class CalendarMonthHeader extends StatelessWidget {
  const CalendarMonthHeader({
    super.key,
    required this.visibleMonth,
    required this.localeTag,
    required this.isExpanded,
    required this.isDark,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onToggleExpanded,
  });

  final DateTime visibleMonth;
  final String localeTag;
  final bool isExpanded;
  final bool isDark;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CalendarMonthSwitcher(
            visibleMonth: visibleMonth,
            localeTag: localeTag,
            isDark: isDark,
            onPreviousMonth: onPreviousMonth,
            onNextMonth: onNextMonth,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        _CalendarViewToggleButton(
          isDark: isDark,
          isExpanded: isExpanded,
          onTap: onToggleExpanded,
        ),
      ],
    );
  }
}

class _CalendarMonthSwitcher extends StatelessWidget {
  const _CalendarMonthSwitcher({
    required this.visibleMonth,
    required this.localeTag,
    required this.isDark,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  final DateTime visibleMonth;
  final String localeTag;
  final bool isDark;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppIconButton(
          icon: AppIcons.chevron_left_rounded,
          tooltip: context.l10n.calendarSwitchMonth,
          variant: AppActionVariant.tertiary,
          shadowEnabled: false,
          onPressed: onPreviousMonth,
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          fit: FlexFit.loose,
          child: Text(
            DateFormat.yMMMM(localeTag).format(visibleMonth),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.navTitle.copyWith(
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        AppIconButton(
          icon: AppIcons.chevron_right_rounded,
          tooltip: context.l10n.calendarSwitchMonth,
          variant: AppActionVariant.tertiary,
          shadowEnabled: false,
          onPressed: onNextMonth,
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
    return AppIconButton(
      icon: isExpanded
          ? AppIcons.keyboard_arrow_up
          : AppIcons.keyboard_arrow_down,
      tooltip: isExpanded ? l10n.commonHide : l10n.commonShow,
      variant: AppActionVariant.tertiary,
      shadowEnabled: false,
      onPressed: onTap,
    );
  }
}
