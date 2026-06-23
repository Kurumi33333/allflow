import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_notification_dot.dart';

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

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      key: const Key('bottom-tab-bar'),
      color: isDark ? AppColors.darkSurface : AppColors.background,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: 72,
        child: Row(
          children: [
            Expanded(
              child: _NavButton(
                key: const Key('bottom-tab-today'),
                icon: AppIcons.inbox_outlined,
                label: '收集箱',
                isActive: currentIndex == 0,
                onTap: () => onTap(0),
              ),
            ),
            Expanded(
              child: _NavButton(
                key: const Key('bottom-tab-calendar'),
                icon: AppIcons.calendar_month,
                label: '日历',
                isActive: currentIndex == 1,
                onTap: () => onTap(1),
              ),
            ),
            Expanded(
              child: _NavButton(
                key: const Key('bottom-tab-spaces'),
                icon: AppIcons.groups_outlined,
                label: '空间',
                isActive: currentIndex == 2,
                showDot: hasPendingSharedTasks,
                onTap: () => onTap(2),
              ),
            ),
            Expanded(
              child: _NavButton(
                key: const Key('bottom-tab-profile'),
                icon: AppIcons.person_outline,
                label: '我的',
                isActive: currentIndex == 3,
                onTap: () => onTap(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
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
      overlayColor: Colors.transparent,
      constraints: const BoxConstraints(minHeight: 72),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            icon,
            color: isActive ? activeColor : inactiveColor,
            size: 22,
          ),
          if (showDot)
            const Positioned(
              top: -AppIconTokens.notificationDotInset,
              right: -AppIconTokens.notificationDotInset,
              child: AppNotificationDot(),
            ),
        ],
      ),
    );
  }
}
