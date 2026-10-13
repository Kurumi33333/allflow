import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_bottom_nav_tokens.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_notification_dot.dart';
import 'package:motor/motor.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.hasPendingSharedTasks = false,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool hasPendingSharedTasks;

  static const selectedIndicatorKey =
      Key('app-bottom-nav-selected-indicator-motion');

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colors = AppColors.of(context);
    final l10n = AppLocalizations.of(context);
    final destinations = [
      _NavDestination(
        key: const Key('bottom-tab-today'),
        icon: AppIcons.inbox_outlined,
        label: l10n?.navToday ?? '收集箱',
        showDot: false,
      ),
      _NavDestination(
        key: const Key('bottom-tab-calendar'),
        icon: AppIcons.calendar_month,
        label: l10n?.navCalendar ?? '日历',
        showDot: false,
      ),
      _NavDestination(
        key: const Key('bottom-tab-spaces'),
        icon: AppIcons.groups_outlined,
        label: l10n?.navSpaces ?? '空间',
        showDot: hasPendingSharedTasks,
      ),
      _NavDestination(
        key: const Key('bottom-tab-profile'),
        icon: AppIcons.person_outline,
        label: l10n?.navProfile ?? '我的',
        showDot: false,
      ),
    ];

    return SizedBox(
      height: bottomInset +
          AppBottomNavTokens.barHeight +
          AppBottomNavTokens.barBottomGap,
      child: Padding(
        padding: EdgeInsets.only(
          left: AppBottomNavTokens.barHorizontalMargin,
          right: AppBottomNavTokens.barHorizontalMargin,
          bottom: bottomInset + AppBottomNavTokens.barBottomGap,
        ),
        child: Container(
          key: const Key('bottom-tab-bar'),
          height: AppBottomNavTokens.barHeight,
          padding: const EdgeInsets.all(AppBottomNavTokens.barPadding),
          decoration: ShapeDecoration(
            color: isDark ? AppColors.darkSurfaceRaised : AppColors.card,
            shape: AppShapes.smoothRect(AppBottomNavTokens.surfaceRadius),
            shadows: AppShadows.surfaceCard(isDark),
          ),
          child: Stack(
            children: [
              SingleMotionBuilder(
                key: selectedIndicatorKey,
                motion: AppMotion.bottomNavActiveMotion(context),
                value: currentIndex.toDouble(),
                builder: (context, progress, child) {
                  return FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1 / destinations.length,
                    heightFactor: 1,
                    child: FractionalTranslation(
                      translation: Offset(progress, 0),
                      child: child,
                    ),
                  );
                },
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: isDark
                        ? AppColors.darkPrimaryLight
                        : colors.primaryLight,
                    shape: AppShapes.smoothRect(
                      AppBottomNavTokens.indicatorRadius,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var index = 0; index < destinations.length; index += 1)
                    Expanded(
                      child: _NavButton(
                        key: destinations[index].key,
                        icon: destinations[index].icon,
                        label: destinations[index].label,
                        isActive: currentIndex == index,
                        showDot: destinations[index].showDot,
                        onTap: () => onTap(index),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({
    required this.key,
    required this.icon,
    required this.label,
    required this.showDot,
  });

  final Key key;
  final IconData icon;
  final String label;
  final bool showDot;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.showDot = false,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = colorScheme.primary;
    final inactiveColor = colorScheme.onSurfaceVariant;
    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel: label,
      selected: isActive,
      backgroundColor: Colors.transparent,
      customBorder: AppShapes.smoothRect(AppBottomNavTokens.indicatorRadius),
      constraints: const BoxConstraints(
        minHeight: AppBottomNavTokens.itemMinHeight,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                icon,
                color: isActive ? activeColor : inactiveColor,
                size: AppBottomNavTokens.iconSize,
              ),
              if (showDot)
                const Positioned(
                  top: -AppIconTokens.notificationDotInset,
                  right: -AppIconTokens.notificationDotInset,
                  child: AppNotificationDot(),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.micro),
          Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              color: isActive ? activeColor : inactiveColor,
            ),
          ),
        ],
      ),
    );
  }
}
