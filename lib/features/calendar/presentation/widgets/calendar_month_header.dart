import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/calendar/presentation/widgets/calendar_date_math.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:intl/intl.dart';

class CalendarMonthHeader extends StatelessWidget {
  const CalendarMonthHeader({
    super.key,
    required this.visibleMonth,
    required this.selectedDate,
    required this.today,
    required this.localeTag,
    required this.isExpanded,
    required this.isDark,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectToday,
    required this.onToggleExpanded,
  });

  final DateTime visibleMonth;
  final DateTime selectedDate;
  final DateTime today;
  final String localeTag;
  final bool isExpanded;
  final bool isDark;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onSelectToday;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    final isTodaySelected = isSameDay(selectedDate, today);
    return Row(
      children: [
        Expanded(
          child: _CalendarMonthTitle(
            visibleMonth: visibleMonth,
            localeTag: localeTag,
            isDark: isDark,
          ),
        ),
        _CalendarMonthSwitcher(
          onPreviousMonth: onPreviousMonth,
          onNextMonth: onNextMonth,
        ),
        const SizedBox(width: AppSpacing.xs),
        _CalendarTodayButton(
          isDark: isDark,
          enabled: !isTodaySelected,
          onTap: onSelectToday,
        ),
        const SizedBox(width: AppSpacing.xs),
        _CalendarViewToggleButton(
          isDark: isDark,
          isExpanded: isExpanded,
          onTap: onToggleExpanded,
        ),
      ],
    );
  }
}

class _CalendarMonthTitle extends StatelessWidget {
  const _CalendarMonthTitle({
    required this.visibleMonth,
    required this.localeTag,
    required this.isDark,
  });

  final DateTime visibleMonth;
  final String localeTag;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        DateFormat.yMMMM(localeTag).format(visibleMonth),
        maxLines: 1,
        style: AppTypography.titleMedium.copyWith(
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _CalendarMonthSwitcher extends StatelessWidget {
  const _CalendarMonthSwitcher({
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIconButton(
          icon: AppIcons.chevron_left_rounded,
          tooltip: context.l10n.calendarSwitchMonth,
          variant: AppActionVariant.tertiary,
          size: AppActionSize.sm,
          shadowEnabled: false,
          onPressed: onPreviousMonth,
        ),
        AppIconButton(
          icon: AppIcons.chevron_right_rounded,
          tooltip: context.l10n.calendarSwitchMonth,
          variant: AppActionVariant.tertiary,
          size: AppActionSize.sm,
          shadowEnabled: false,
          onPressed: onNextMonth,
        ),
      ],
    );
  }
}

class _CalendarTodayButton extends StatelessWidget {
  const _CalendarTodayButton({
    required this.isDark,
    required this.enabled,
    required this.onTap,
  });

  final bool isDark;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final foregroundColor = enabled ? colors.primary : AppColors.disabledText;
    final backgroundColor = enabled
        ? colors.primaryLight
        : isDark
            ? AppColors.darkSurfaceMuted
            : AppColors.surfaceMuted;

    return AppPressableSurface(
      tooltip: '回到今日',
      semanticLabel: '回到今日',
      selected: !enabled,
      onPressed: enabled ? onTap : null,
      backgroundColor: backgroundColor,
      customBorder: AppShapes.smoothRect(AppRadius.pill),
      constraints: const BoxConstraints.tightFor(
        width: AppActionTokens.iconBtnSizeSm,
        height: AppActionTokens.iconBtnSizeSm,
      ),
      child: Text(
        '今',
        style: AppTypography.captionBold.copyWith(color: foregroundColor),
      ),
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
      size: AppActionSize.sm,
      shadowEnabled: false,
      onPressed: onTap,
    );
  }
}
