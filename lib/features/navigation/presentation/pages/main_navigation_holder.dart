import 'package:allflow/features/capture/presentation/providers/capture_drafts_provider.dart';
import 'package:allflow/features/capture/presentation/widgets/capture_panel.dart';
import 'package:allflow/features/home/presentation/pages/inbox_page.dart';
import 'package:allflow/features/navigation/presentation/widgets/main_navigation_shell.dart';
import 'package:allflow/features/profile/presentation/pages/profile_page.dart';
import 'package:allflow/features/spaces/presentation/pages/spaces_page.dart';
import 'package:flutter/material.dart';
import 'package:allflow/features/calendar/presentation/pages/calendar_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainNavigationHolder extends ConsumerStatefulWidget {
  const MainNavigationHolder({super.key});

  @override
  ConsumerState<MainNavigationHolder> createState() =>
      _MainNavigationHolderState();
}

class _MainNavigationHolderState extends ConsumerState<MainNavigationHolder> {
  static const _inboxIndex = 0;
  static const _calendarIndex = 1;
  static const _spacesIndex = 2;
  static const _profileIndex = 3;

  int _selectedIndex = _inboxIndex;
  final Set<int> _visitedIndexes = {_inboxIndex};
  bool _capturePanelCreated = false;
  bool _capturePanelVisible = false;
  DateTime? _captureInitialDueAt;
  DateTime? _calendarFocusDate;
  var _calendarFocusRequest = 0;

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

  void _openCapture({DateTime? initialDueAt}) {
    if (_capturePanelVisible) return;
    setState(() {
      _capturePanelCreated = true;
      _capturePanelVisible = true;
      _captureInitialDueAt = initialDueAt ?? _captureInitialDueAt;
    });
  }

  void _openCaptureAt(DateTime dueAt) {
    _openCapture(initialDueAt: dueAt);
  }

  void _openCalendarForDate(DateTime date) {
    setState(() {
      _calendarFocusDate = date;
      _calendarFocusRequest++;
      _visitedIndexes.add(_calendarIndex);
      _selectedIndex = _calendarIndex;
    });
  }

  void _closeCapture() {
    if (!_capturePanelVisible) return;
    setState(() => _capturePanelVisible = false);
  }

  void _closeCaptureForDestination() {
    if (!_capturePanelVisible && _captureInitialDueAt == null) return;
    setState(() {
      _capturePanelVisible = false;
      _captureInitialDueAt = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final captureProcessing = ref.watch(
      captureDraftsProvider.select((value) => value.isProcessing),
    );
    return MainNavigationShell(
      selectedIndex: _selectedIndex,
      pages: [
        InboxPage(onOpenCalendarDate: _openCalendarForDate),
        if (_visitedIndexes.contains(_calendarIndex))
          CalendarPage(
            focusDate: _calendarFocusDate,
            focusDateRequest: _calendarFocusRequest,
            onCreateTaskAt: _openCaptureAt,
          )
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
      capturePanelVisible: _capturePanelVisible,
      capturePanelDismissEnabled: !captureProcessing,
      onCaptureDismiss: _closeCapture,
      capturePanel: _capturePanelCreated
          ? CapturePanel(
              key: const Key('main-navigation-capture-panel'),
              isActive: _capturePanelVisible,
              initialDueAt: _captureInitialDueAt,
              onDestinationOpening: _closeCaptureForDestination,
            )
          : null,
    );
  }
}
