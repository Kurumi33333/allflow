import 'package:flutter/material.dart';
import 'package:nowa_runtime/nowa_runtime.dart';
import 'package:allflow/pages/today_page.dart';
import 'package:allflow/pages/capture_page.dart';
import 'package:allflow/pages/profile_page.dart';

@NowaGenerated()
class MainNavigationHolder extends StatefulWidget {
  @NowaGenerated({'loader': 'auto-constructor'})
  const MainNavigationHolder({super.key});

  @override
  State<MainNavigationHolder> createState() {
    return _MainNavigationHolderState();
  }
}

@NowaGenerated()
class _MainNavigationHolderState extends State<MainNavigationHolder> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = [
    TodayPage(),
    CapturePage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: '捕获',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}
