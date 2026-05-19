import 'package:flutter/material.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/features/home/presentation/pages/today_page.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/features/profile/presentation/pages/profile_page.dart';
import 'package:allflow/shared/widgets/app_bottom_nav.dart';

class MainNavigationHolder extends StatefulWidget {
  const MainNavigationHolder({super.key});

  @override
  State<MainNavigationHolder> createState() => _MainNavigationHolderState();
}

class _MainNavigationHolderState extends State<MainNavigationHolder> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const TodayPage(),
      const CalendarPage(),
      CapturePage(onBackToHome: _goHome),
      const SpacesPage(),
      const ProfilePage(),
    ];
  }

  void _goToTab(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  void _goHome() {
    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedIndex != 0) {
          _goHome();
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
            key: ValueKey<int>(_selectedIndex),
            child: _pages[_selectedIndex],
          ),
        ),
        bottomNavigationBar: AppBottomNav(
          currentIndex: _selectedIndex,
          onTap: _goToTab,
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
