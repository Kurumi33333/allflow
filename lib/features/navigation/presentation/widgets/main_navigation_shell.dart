import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_page_layout_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/shared/widgets/app_bottom_nav.dart';
import 'package:allflow/shared/widgets/app_motion_indexed_stack.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:allflow/shared/widgets/app_modal_bottom_panel.dart';
import 'package:allflow/shared/widgets/sync_status_banner.dart';
import 'package:allflow/shared/widgets/actions/app_capture_fab.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({
    super.key,
    required this.selectedIndex,
    required this.pages,
    required this.onTabSelected,
    required this.onCaptureTap,
    required this.onBackToHome,
    this.capturePanel,
    this.capturePanelVisible = false,
    this.capturePanelDismissEnabled = true,
    this.onCaptureDismiss,
    this.syncStatus,
    this.hasPendingSharedTasks,
  });

  final int selectedIndex;
  final List<Widget> pages;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCaptureTap;
  final VoidCallback onBackToHome;
  final Widget? capturePanel;
  final bool capturePanelVisible;
  final bool capturePanelDismissEnabled;
  final VoidCallback? onCaptureDismiss;
  final SyncRuntimeStatus? syncStatus;
  final bool? hasPendingSharedTasks;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  static const _spacesIndex = 2;
  static const _profileIndex = 3;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final contentInset = AppPageLayoutTokens.contentHorizontalInset(
      MediaQuery.sizeOf(context).width,
    );
    final captureFabRight = contentInset > AppSpacing.pageHorizontal
        ? contentInset
        : AppSpacing.pageHorizontal;
    final actionBottom =
        MediaQuery.viewPaddingOf(context).bottom + 72 + AppSpacing.sm;
    final captureLabel = AppLocalizations.of(context)?.navCapture ?? '捕获';
    final showCaptureFab = widget.selectedIndex != _spacesIndex &&
        widget.selectedIndex != _profileIndex;
    return PopScope(
      canPop: !widget.capturePanelVisible && widget.selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.capturePanelVisible) {
          if (widget.capturePanelDismissEnabled) {
            widget.onCaptureDismiss?.call();
          }
          return;
        }
        if (widget.selectedIndex != 0) {
          widget.onBackToHome();
        }
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          Scaffold(
            backgroundColor:
                isDark ? AppColors.darkSurface : AppColors.background,
            extendBody: true,
            resizeToAvoidBottomInset: false,
            body: Stack(
              fit: StackFit.expand,
              children: [
                AppMotionIndexedStack(
                  index: widget.selectedIndex,
                  children: widget.pages,
                ),
                _SyncStatusOverlay(
                  statusOverride: widget.syncStatus,
                ),
                if (showCaptureFab)
                  Positioned(
                    right: captureFabRight,
                    bottom: actionBottom,
                    child: AppCaptureFab(
                      buttonKey: const Key('bottom-tab-capture'),
                      onPressed: widget.onCaptureTap,
                      tooltip: captureLabel,
                      semanticLabel: captureLabel,
                    ),
                  ),
              ],
            ),
            bottomNavigationBar: _NavigationBottomBar(
              currentIndex: widget.selectedIndex,
              hasPendingOverride: widget.hasPendingSharedTasks,
              onTap: widget.onTabSelected,
            ),
          ),
          if (widget.capturePanel case final panel?)
            AppModalBottomPanel(
              visible: widget.capturePanelVisible,
              dismissEnabled: widget.capturePanelDismissEnabled,
              onDismiss: widget.onCaptureDismiss ?? _noop,
              child: panel,
            ),
        ],
      ),
    );
  }
}

void _noop() {}

class _SyncStatusOverlay extends StatelessWidget {
  const _SyncStatusOverlay({this.statusOverride});

  final SyncRuntimeStatus? statusOverride;

  @override
  Widget build(BuildContext context) {
    if (statusOverride case final status?) {
      return _SyncStatusPositioned(status: status);
    }
    return Consumer(
      builder: (context, ref, _) {
        final status = ref.watch(syncStatusProvider).valueOrNull ??
            const SyncRuntimeStatus.idle();
        return _SyncStatusPositioned(status: status);
      },
    );
  }
}

class _SyncStatusPositioned extends StatelessWidget {
  const _SyncStatusPositioned({required this.status});

  final SyncRuntimeStatus status;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      top: MediaQuery.paddingOf(context).top + AppSpacing.sm,
      child: Align(
        alignment: Alignment.topCenter,
        child: AppMotionOpacity(
          visible: status.isSyncing,
          child: SyncStatusBanner(status: status),
        ),
      ),
    );
  }
}

class _NavigationBottomBar extends StatelessWidget {
  const _NavigationBottomBar({
    required this.currentIndex,
    required this.hasPendingOverride,
    required this.onTap,
  });

  final int currentIndex;
  final bool? hasPendingOverride;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    if (hasPendingOverride case final hasPending?) {
      return _AppBottomNavView(
        currentIndex: currentIndex,
        hasPendingSharedTasks: hasPending,
        onTap: onTap,
      );
    }
    return Consumer(
      builder: (context, ref, _) {
        final hasPending = ref.watch(
          sharedTasksProvider.select(
            (value) => value.valueOrNull?.isNotEmpty ?? false,
          ),
        );
        return _AppBottomNavView(
          currentIndex: currentIndex,
          hasPendingSharedTasks: hasPending,
          onTap: onTap,
        );
      },
    );
  }
}

class _AppBottomNavView extends StatelessWidget {
  const _AppBottomNavView({
    required this.currentIndex,
    required this.hasPendingSharedTasks,
    required this.onTap,
  });

  final int currentIndex;
  final bool hasPendingSharedTasks;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return AppBottomNav(
      currentIndex: currentIndex,
      hasPendingSharedTasks: hasPendingSharedTasks,
      onTap: onTap,
    );
  }
}
