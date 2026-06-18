import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/navigation/presentation/widgets/main_navigation_shell.dart';
import 'package:allflow/features/profile/presentation/pages/profile_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:flutter/material.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';

class MainNavigationHolder extends StatefulWidget {
  const MainNavigationHolder({super.key});

  @override
  State<MainNavigationHolder> createState() => _MainNavigationHolderState();
}

class _MainNavigationHolderState extends State<MainNavigationHolder> {
  static const _inboxIndex = 0;
  static const _calendarIndex = 1;
  static const _spacesIndex = 2;
  static const _profileIndex = 3;

  int _selectedIndex = _inboxIndex;
  final Set<int> _visitedIndexes = {_inboxIndex};

  void _goToTab(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _visitedIndexes.add(index);
      _selectedIndex = index;
    });
  }

  void _goHome() {
    if (_selectedIndex != _inboxIndex) {
      setState(() => _selectedIndex = _inboxIndex);
    }
  }

  void _openCapture() {
    Navigator.of(context).push(
      appSecondaryPageRoute(
        builder: (_) => const CapturePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainNavigationShell(
      selectedIndex: _selectedIndex,
      pages: [
        const InboxPage(),
        if (_visitedIndexes.contains(_calendarIndex))
          const CalendarPage()
        else
          const SizedBox.shrink(),
        if (_visitedIndexes.contains(_spacesIndex))
          const SpacesPage()
        else
          const SizedBox.shrink(),
        if (_visitedIndexes.contains(_profileIndex))
          const ProfilePage()
        else
          const SizedBox.shrink(),
      ],
      onTabSelected: _goToTab,
      onCaptureTap: _openCapture,
      onBackToHome: _goHome,
    );
  }
}
