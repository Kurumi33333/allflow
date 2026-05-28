import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glassColor = isDark
        ? Colors.black.withValues(alpha: 0.28)
        : AppColors.background.withValues(alpha: 0.30);
    return SafeArea(
      top: false,
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            key: const Key('bottom-tab-bar'),
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            color: glassColor,
            child: Row(
              children: [
                Expanded(
                  child: _NavButton(
                    key: const Key('bottom-tab-today'),
                    icon: AppIcons.wb_sunny_outlined,
                    activeIcon: AppIcons.wb_sunny,
                    label: '收集箱',
                    isActive: currentIndex == 0,
                    onTap: () => onTap(0),
                  ),
                ),
                Expanded(
                  child: _NavButton(
                    key: const Key('bottom-tab-calendar'),
                    icon: AppIcons.calendar_month_outlined,
                    activeIcon: AppIcons.calendar_month,
                    label: '日历',
                    isActive: currentIndex == 1,
                    onTap: () => onTap(1),
                  ),
                ),
                Expanded(
                  child: _NavButton(
                    key: const Key('bottom-tab-spaces'),
                    icon: AppIcons.crop_square_rounded,
                    activeIcon: AppIcons.crop_square,
                    label: '空间',
                    isActive: currentIndex == 2,
                    onTap: () => onTap(2),
                  ),
                ),
                Expanded(
                  child: _NavButton(
                    key: const Key('bottom-tab-profile'),
                    icon: AppIcons.person_outline,
                    activeIcon: AppIcons.person,
                    label: '我的',
                    isActive: currentIndex == 3,
                    onTap: () => onTap(3),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    super.key,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = colorScheme.primary;
    final inactiveColor = colorScheme.onSurfaceVariant;
    return AppPressMotion(
      enabled: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive ? activeColor : inactiveColor,
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

