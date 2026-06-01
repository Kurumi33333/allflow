import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/capture/presentation/pages/capture_page.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/navigation/presentation/widgets/main_navigation_shell.dart';
import 'package:allflow/features/profile/presentation/pages/profile_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';

class MainNavigationHolder extends ConsumerStatefulWidget {
  const MainNavigationHolder({super.key});

  @override
  ConsumerState<MainNavigationHolder> createState() =>
      _MainNavigationHolderState();
}

class _MainNavigationHolderState extends ConsumerState<MainNavigationHolder> {
  int _selectedIndex = 0;

  void _goToTab(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  void _goHome() {
    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
    }
  }

  void _openCapture() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CapturePage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final syncStatus = ref.watch(syncStatusProvider).valueOrNull ??
        const SyncRuntimeStatus.idle();
    final pages = <Widget>[
      const InboxPage(),
      const CalendarPage(),
      const SpacesPage(),
      const ProfilePage(),
    ];
    return MainNavigationShell(
      selectedIndex: _selectedIndex,
      pages: pages,
      onTabSelected: _goToTab,
      onCaptureTap: _openCapture,
      onBackToHome: _goHome,
      syncStatus: syncStatus,
    );
  }
}
