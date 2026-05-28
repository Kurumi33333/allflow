import 'dart:ui';

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_bottom_nav.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';
import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({
    super.key,
    required this.selectedIndex,
    required this.pages,
    required this.onTabSelected,
    required this.onCaptureTap,
    required this.onBackToHome,
  });

  final int selectedIndex;
  final List<Widget> pages;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCaptureTap;
  final VoidCallback onBackToHome;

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
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(color: glassColor),
      ),
    );
  }
}

class _CaptureFab extends StatelessWidget {
  const _CaptureFab({required this.onTap});

  final VoidCallback onTap;

  static const double _baseSize = 44;
  static const double _scale = 1.5;

  @override
  Widget build(BuildContext context) {
    return AppPressMotion(
      enabled: true,
      child: IconButton(
        key: const Key('bottom-tab-capture'),
        onPressed: onTap,
        tooltip: 'capture',
        icon: Container(
          key: const Key('bottom-tab-capture-icon'),
          width: _baseSize * _scale,
          height: _baseSize * _scale,
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.32),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            AppIcons.add,
            color: Colors.white,
            size: 24 * _scale,
          ),
        ),
      ),
    );
  }
}






