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

  static const _tabSwitchDuration = Duration(milliseconds: 220);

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
    final pages = <Widget>[
      const TodayPage(),
      const CalendarPage(),
      CapturePage(onBackToHome: _goHome),
      const SpacesPage(),
      const ProfilePage(),
    ];
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _selectedIndex != 0) {
          _goHome();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surface,
        body: Stack(
          fit: StackFit.expand,
          children: List.generate(pages.length, (index) {
            final isActive = index == _selectedIndex;
            return AnimatedOpacity(
              opacity: isActive ? 1 : 0,
              duration: _tabSwitchDuration,
              curve: Curves.easeInOut,
              child: IgnorePointer(
                ignoring: !isActive,
                child: TickerMode(
                  enabled: isActive,
                  child: pages[index],
                ),
              ),
            );
          }),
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
