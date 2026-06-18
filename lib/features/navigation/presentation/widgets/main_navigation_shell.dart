import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_large_title_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/shared/widgets/app_bottom_nav.dart';
import 'package:allflow/shared/widgets/app_glass_app_bar.dart';
import 'package:allflow/shared/widgets/app_motion_indexed_stack.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:allflow/shared/widgets/sync_status_banner.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({
    super.key,
    required this.selectedIndex,
    required this.pages,
    required this.onTabSelected,
    required this.onCaptureTap,
    required this.onBackToHome,
    required this.syncStatus,
    this.hasPendingSharedTasks = false,
  });

  final int selectedIndex;
  final List<Widget> pages;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCaptureTap;
  final VoidCallback onBackToHome;
  final SyncRuntimeStatus syncStatus;
  final bool hasPendingSharedTasks;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return PopScope(
      canPop: widget.selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.selectedIndex != 0) {
          widget.onBackToHome();
        }
      },
      child: Scaffold(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.background,
        extendBody: true,
        extendBodyBehindAppBar: true,
        appBar: widget.selectedIndex == 0
            ? null
            : AppGlassAppBar(title: _titleForIndex(widget.selectedIndex)),
        body: Stack(
          fit: StackFit.expand,
          children: [
            AppMotionIndexedStack(
              index: widget.selectedIndex,
              children: widget.pages,
            ),
            Positioned(
              left: 0,
              right: 0,
              top: MediaQuery.paddingOf(context).top +
                  (widget.selectedIndex == 0
                      ? AppLargeTitleTokens.expandedHeight
                      : kToolbarHeight) +
                  AppSpacing.xs,
              child: Align(
                alignment: Alignment.topCenter,
                child: AppMotionOpacity(
                  visible: widget.syncStatus.isSyncing,
                  child: SyncStatusBanner(status: widget.syncStatus),
                ),
              ),
            ),
            Positioned(
              right: AppSpacing.pageHorizontal,
              bottom: MediaQuery.paddingOf(context).bottom + 72 + AppSpacing.sm,
              child: _CaptureFab(onTap: widget.onCaptureTap),
            ),
            IgnorePointer(
              child: const SizedBox.shrink(),
            ),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          currentIndex: widget.selectedIndex,
          hasPendingSharedTasks: widget.hasPendingSharedTasks,
          onTap: widget.onTabSelected,
        ),
      ),
    );
  }

  String _titleForIndex(int index) {
    return switch (index) {
      0 => '收集箱',
      1 => '日历',
      2 => '空间',
      3 => '我的',
      _ => '收集箱',
    };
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
