import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/shared/widgets/app_pill_bottom_nav.dart';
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
    return PopScope(
      canPop: selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && selectedIndex != 0) {
          onBackToHome();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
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
        bottomNavigationBar: AppPillBottomNav(
          currentIndex: _navIndexFromPage(selectedIndex),
          onChanged: (index) {
            if (index == 2) return;
            onTabSelected(_pageIndexFromNav(index));
          },
          onCenterTap: () => onTabSelected(2),
        ),
      ),
    );
  }

  int _navIndexFromPage(int pageIndex) {
    return switch (pageIndex) {
      0 => 0,
      1 => 1,
      3 => 2,
      4 => 3,
      _ => 0,
    };
  }

  int _pageIndexFromNav(int navIndex) {
    return switch (navIndex) {
      0 => 0,
      1 => 1,
      2 => 3,
      3 => 4,
      _ => 0,
    };
  }
}
