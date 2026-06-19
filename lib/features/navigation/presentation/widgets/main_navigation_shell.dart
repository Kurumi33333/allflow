import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/providers/sync_provider.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/features/spaces/presentation/providers/shared_tasks_provider.dart';
import 'package:allflow/shared/widgets/app_bottom_nav.dart';
import 'package:allflow/shared/widgets/app_motion_indexed_stack.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:allflow/shared/widgets/app_modal_bottom_panel.dart';
import 'package:allflow/shared/widgets/sync_status_banner.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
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
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                Positioned(
                  right: AppSpacing.pageHorizontal,
                  bottom:
                      MediaQuery.paddingOf(context).bottom + 72 + AppSpacing.sm,
                  child: _CaptureFab(onTap: widget.onCaptureTap),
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
      top: MediaQuery.paddingOf(context).top +
          AppLargeTitleTokens.expandedHeight +
          AppSpacing.xs,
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

class _CaptureFab extends StatelessWidget {
  const _CaptureFab({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      key: const Key('bottom-tab-capture'),
      onPressed: onTap,
      tooltip: 'capture',
      icon: AppIcons.plus,
      variant: AppActionVariant.primary,
      size: AppActionSize.lg,
      buttonSize: AppActionTokens.captureFabSize,
      iconSize: AppActionTokens.captureFabIconSize,
      shadow: [
        BoxShadow(
          color: AppColors.primary.withValues(
            alpha: AppActionTokens.captureFabShadowAlpha,
          ),
          blurRadius: AppActionTokens.captureFabShadowBlurRadius,
          offset: AppActionTokens.captureFabShadowOffset,
        ),
      ],
      semanticLabel: 'capture',
    );
  }
}
