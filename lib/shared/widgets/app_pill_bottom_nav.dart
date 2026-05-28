import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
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
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          AppSpacing.none,
          AppSpacing.pageHorizontal,
          AppSpacing.sm,
        ),
        child: SizedBox(
          height: AppSpacing.xxl + AppSpacing.xl + AppSpacing.md3,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned(
                bottom: AppSpacing.sm,
                left: 0,
                right: 0,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.nav),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: AppSpacing.md,
                      sigmaY: AppSpacing.md,
                    ),
                    child: Container(
                      height: AppSpacing.xxl + AppSpacing.lg + AppSpacing.sm,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceRaised
                                .withValues(alpha: 0.68)
                            : AppColors.surfaceOverlay.withValues(alpha: 0.74),
                        borderRadius: BorderRadius.circular(AppRadius.nav),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder.withValues(alpha: 0.36)
                              : AppColors.borderSubtle.withValues(alpha: 0.65),
                        ),
                        boxShadow: AppShadows.cardSoft,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _TabItem(
                              label: '今天',
                              icon: AppIcons.wb_sunny_outlined,
                              activeIcon: AppIcons.wb_sunny,
                              isActive: currentIndex == 0,
                              onTap: () => onChanged(0),
                            ),
                          ),
                          Expanded(
                            child: _TabItem(
                              label: '日历',
                              icon: AppIcons.calendar_month_outlined,
                              activeIcon: AppIcons.calendar_month,
                              isActive: currentIndex == 1,
                              onTap: () => onChanged(1),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xxl + AppSpacing.md),
                          Expanded(
                            child: _TabItem(
                              label: '空间',
                              icon: AppIcons.crop_square_rounded,
                              activeIcon: AppIcons.crop_square,
                              isActive: currentIndex == 2,
                              onTap: () => onChanged(2),
                            ),
                          ),
                          Expanded(
                            child: _TabItem(
                              label: '我的',
                              icon: AppIcons.person_outline,
                              activeIcon: AppIcons.person,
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
                top: -AppSpacing.xs,
                child: AppPressMotion(
                  enabled: true,
                  child: GestureDetector(
                    onTap: onCenterTap,
                    child: Container(
                      width: AppSpacing.xxl + AppSpacing.md,
                      height: AppSpacing.xxl + AppSpacing.md,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? [AppColors.darkPrimary, AppColors.primary]
                              : [
                                  AppColors.primaryHover,
                                  AppColors.primaryStrong
                                ],
                        ),
                        border: Border.all(
                          color:
                              AppColors.surfaceOverlay.withValues(alpha: 0.92),
                        ),
                        boxShadow: AppShadows.pillAction,
                      ),
                      child: Icon(
                        AppIcons.add_rounded,
                        color: Colors.white,
                        size: AppSpacing.xl + AppSpacing.sm,
                      ),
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
        radius: AppSpacing.xl + AppSpacing.sm,
        child: SingleMotionBuilder(
          value: isActive ? 1.0 : 0.0,
          from: isActive ? 0.0 : null,
          motion: const MaterialSpringMotion.standardEffectsDefault(),
          builder: (context, value, child) {
            final bgAlpha = (isDark ? 0.03 : 0.025) * value;
            final topPad = AppSpacing.md3 - (AppSpacing.xs * value);
            return Container(
              margin: EdgeInsets.fromLTRB(
                AppSpacing.xs,
                topPad,
                AppSpacing.xs,
                AppSpacing.sm,
              ),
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
              Icon(
                isActive ? activeIcon : icon,
                size: AppSpacing.lg,
                color: color,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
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
