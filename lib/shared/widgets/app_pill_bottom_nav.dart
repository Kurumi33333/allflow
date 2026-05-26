import 'dart:ui';

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';

class AppPillBottomNav extends StatelessWidget {
  const AppPillBottomNav({
    super.key,
    required this.currentIndex,
    required this.onChanged,
    required this.onCenterTap,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;
  final VoidCallback onCenterTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dockColor = isDark
        ? AppColors.darkSurfaceRaised.withValues(alpha: 0.72)
        : Colors.white.withValues(alpha: 0.72);
    final dockBorderColor = isDark
        ? AppColors.darkBorder.withValues(alpha: 0.52)
        : Colors.white.withValues(alpha: 0.86);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.nav),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                color: dockColor,
                borderRadius: BorderRadius.circular(AppRadius.nav),
                border: Border.all(color: dockBorderColor),
                boxShadow: isDark
                    ? null
                    : AppShadows.tinted(
                        AppColors.primary,
                        blur: 32,
                        y: 12,
                        alpha: 0.10,
                      ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _TabItem(
                      label: '今日',
                      icon: Icons.today_outlined,
                      activeIcon: Icons.today,
                      isActive: currentIndex == 0,
                      onTap: () => onChanged(0),
                    ),
                  ),
                  Expanded(
                    child: _TabItem(
                      label: '日历',
                      icon: Icons.calendar_month_outlined,
                      activeIcon: Icons.calendar_month,
                      isActive: currentIndex == 1,
                      onTap: () => onChanged(1),
                    ),
                  ),
                  AppPressMotion(
                    enabled: true,
                    child: GestureDetector(
                      onTap: onCenterTap,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkInfoSoft.withValues(alpha: 0.92)
                              : Colors.white.withValues(alpha: 0.82),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkInfo.withValues(alpha: 0.28)
                                : Colors.white.withValues(alpha: 0.96),
                          ),
                          boxShadow: AppShadows.tinted(
                            AppColors.primary,
                            blur: 22,
                            y: 8,
                            alpha: isDark ? 0.20 : 0.18,
                          ),
                        ),
                        child: Icon(
                          Icons.add,
                          color: isDark ? AppColors.darkInfo : AppColors.primary,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _TabItem(
                      label: '空间',
                      icon: Icons.groups_outlined,
                      activeIcon: Icons.groups,
                      isActive: currentIndex == 2,
                      onTap: () => onChanged(2),
                    ),
                  ),
                  Expanded(
                    child: _TabItem(
                      label: '我的',
                      icon: Icons.person_outline,
                      activeIcon: Icons.person,
                      isActive: currentIndex == 3,
                      onTap: () => onChanged(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? AppColors.darkInfo : AppColors.primary;
    final inactiveColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textSecondary;
    final color = isActive ? activeColor : inactiveColor;

    return AppPressMotion(
      enabled: true,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: isActive
                ? activeColor.withValues(alpha: isDark ? 0.14 : 0.10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(isActive ? activeIcon : icon, size: 23, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.2,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
