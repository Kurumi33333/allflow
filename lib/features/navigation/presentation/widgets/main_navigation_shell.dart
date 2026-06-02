import 'dart:ui';

import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/data/sync/sync_runtime_status.dart';
import 'package:allflow/shared/widgets/app_bottom_nav.dart';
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
  });

  final int selectedIndex;
  final List<Widget> pages;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCaptureTap;
  final VoidCallback onBackToHome;
  final SyncRuntimeStatus syncStatus;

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
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: Text(_titleForIndex(widget.selectedIndex)),
          centerTitle: false,
          titleSpacing: AppSpacing.pageHorizontal,
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          flexibleSpace: const _GlassTopBar(),
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            IndexedStack(
              index: widget.selectedIndex,
              children: widget.pages,
            ),
            Positioned(
              left: 0,
              right: 0,
              top: MediaQuery.paddingOf(context).top +
                  kToolbarHeight +
                  AppSpacing.xs,
              child: Align(
                alignment: Alignment.topCenter,
                child: AnimatedOpacity(
                  duration: AppMotion.duration(context, AppMotion.fast),
                  curve: AppMotion.curve(context, AppMotion.standard),
                  opacity: widget.syncStatus.isSyncing ? 1 : 0,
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

class _GlassTopBar extends StatelessWidget {
  const _GlassTopBar();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final glassColor = isDark
        ? Colors.black.withValues(alpha: 0.28)
        : AppColors.background.withValues(alpha: 0.30);
    // RepaintBoundary 隔离 blur 区域，避免页面内容重绘连带 blur 重采样。
    // sigma 14 → 6：GPU blur 成本 O(σ²)，约 -82%；视觉差异在毛玻璃半透下肉眼几乎不可辨。
    return RepaintBoundary(
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(color: glassColor),
        ),
      ),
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
