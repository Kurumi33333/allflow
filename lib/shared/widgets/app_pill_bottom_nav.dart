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
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
        child: Container(
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.navBg,
            borderRadius: BorderRadius.circular(AppRadius.nav),
            boxShadow: AppShadows.nav,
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
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.tinted(AppColors.primary, blur: 18, y: 6, alpha: 0.32),
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 28),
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
    final color = isActive ? AppColors.navIconActive : AppColors.navIcon;
    return AppPressMotion(
      enabled: true,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isActive ? activeIcon : icon, size: 24, color: color),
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
    );
  }
}
