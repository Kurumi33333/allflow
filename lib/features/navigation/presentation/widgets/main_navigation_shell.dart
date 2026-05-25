import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/shared/widgets/app_pill_bottom_nav.dart';
import 'package:flutter/material.dart';

class MainNavigationShell extends StatefulWidget {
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
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.selectedIndex != 0) {
          widget.onBackToHome();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        extendBody: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            IndexedStack(
              index: widget.selectedIndex,
              children: widget.pages,
            ),
            IgnorePointer(
              child: const SizedBox.shrink(),
            ),
          ],
        ),
        bottomNavigationBar: AppPillBottomNav(
          currentIndex: _navIndexFromPage(widget.selectedIndex),
          onChanged: (index) {
            widget.onTabSelected(_pageIndexFromNav(index));
          },
          onCenterTap: () => widget.onTabSelected(2),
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
