import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/shared/widgets/app_bottom_nav.dart';
import 'package:flutter/material.dart';

class MainNavigationShell extends StatelessWidget {
  const MainNavigationShell({
    super.key,
    required this.selectedIndex,
    required this.pages,
    required this.onTabSelected,
    required this.onBackToHome,
  });

  final int selectedIndex;
  final List<Widget> pages;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onBackToHome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && selectedIndex != 0) {
          onBackToHome();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: child,
          ),
          child: KeyedSubtree(
            key: ValueKey<int>(selectedIndex),
            child: pages[selectedIndex],
          ),
        ),
        bottomNavigationBar: AppBottomNav(
          currentIndex: selectedIndex,
          onTap: onTabSelected,
          items: [
            AppBottomNavItem(
              icon: Icons.today_outlined,
              activeIcon: Icons.today,
              label: l10n.navToday,
            ),
            AppBottomNavItem(
              icon: Icons.calendar_month_outlined,
              activeIcon: Icons.calendar_month,
              label: l10n.navCalendar,
            ),
            AppBottomNavItem(
              icon: Icons.add,
              activeIcon: Icons.add,
              label: l10n.navCapture,
              isCapture: true,
            ),
            AppBottomNavItem(
              icon: Icons.groups_outlined,
              activeIcon: Icons.groups,
              label: l10n.navSpaces,
            ),
            AppBottomNavItem(
              icon: Icons.person_outline,
              activeIcon: Icons.person,
              label: l10n.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}
