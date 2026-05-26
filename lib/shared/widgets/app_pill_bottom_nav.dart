import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';
import 'dart:ui';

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

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
        child: SizedBox(
          height: 106,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned(
                bottom: 6,
                left: 0,
                right: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(38),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      height: 82,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceRaised.withValues(alpha: 0.78)
                            : Colors.white.withValues(alpha: 0.74),
                        borderRadius: BorderRadius.circular(38),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder.withValues(alpha: 0.52)
                              : Colors.white.withValues(alpha: 0.92),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _TabItem(
                              label: '今天',
                              icon: Icons.wb_sunny_outlined,
                              activeIcon: Icons.wb_sunny,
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
                          const SizedBox(width: 84),
                          Expanded(
                            child: _TabItem(
                              label: '空间',
                              icon: Icons.crop_square_rounded,
                              activeIcon: Icons.crop_square,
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
              Positioned(
                top: -2,
                child: AppPressMotion(
                  enabled: true,
                  child: GestureDetector(
                    onTap: onCenterTap,
                    child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? const [Color(0xFF597DFF), Color(0xFF355CFF)]
                              : const [Color(0xFF4F7DFF), Color(0xFF2D63FF)],
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.92),
                          width: 1.6,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: isDark ? 0.26 : 0.20),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 38),
                    ),
                  ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? AppColors.darkInfo : AppColors.primary;
    final inactiveColor =
        isDark ? AppColors.darkTextTertiary : AppColors.textSecondary;
    final color = isActive ? activeColor : inactiveColor;

    return AppPressMotion(
      enabled: true,
      child: InkResponse(
        onTap: onTap,
        radius: 30,
        child: SingleMotionBuilder(
          value: isActive ? 1.0 : 0.0,
          from: isActive ? 0.0 : null,
          motion: const MaterialSpringMotion.standardEffectsDefault(),
          builder: (context, value, child) {
            final bgAlpha = (isDark ? 0.11 : 0.12) * value;
            final topPad = 10 - (1.8 * value);
            return Container(
              margin: EdgeInsets.fromLTRB(4, topPad, 4, 8),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: bgAlpha),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: child,
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(isActive ? activeIcon : icon, size: 23, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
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
