import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/shared/widgets/app_pill_bottom_nav.dart';
import 'package:flutter/material.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({
    super.key,
    required this.selectedIndex,
    required this.pages,
    required this.onTabSelected,
    required this.onBackToHome,
  });

  final int selectedIndex;
  final List<Widget> pages;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onBackToHome;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  double _veilOpacity = 0;
  Duration _veilDuration = Duration.zero;
  int _animationToken = 0;

  @override
  void didUpdateWidget(covariant MainNavigationShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex == widget.selectedIndex) {
      return;
    }
    if (AppMotion.reduced(context)) {
      _animationToken++;
      _veilDuration = Duration.zero;
      _veilOpacity = 0;
      return;
    }
    final token = ++_animationToken;
    setState(() {
      _veilDuration = Duration.zero;
      _veilOpacity = 1;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || token != _animationToken) {
        return;
      }
      setState(() {
        _veilDuration = AppMotion.duration(
          context,
          const Duration(milliseconds: 260),
        );
        _veilOpacity = 0;
      });
    });
  }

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
        body: Stack(
          fit: StackFit.expand,
          children: [
            IndexedStack(
              index: widget.selectedIndex,
              children: widget.pages,
            ),
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _veilOpacity,
                duration: _veilDuration,
                curve: AppMotion.enter,
                child: const ColoredBox(color: AppColors.background),
              ),
            ),
          ],
        ),
        bottomNavigationBar: AppPillBottomNav(
          currentIndex: _navIndexFromPage(widget.selectedIndex),
          onChanged: (index) {
            widget.onTabSelected(_pageIndexFromNav(index));
          },
          onCenterTap: () => widget.onTabSelected(2),
        ),
      ),
    );
  }

  int _navIndexFromPage(int pageIndex) {
    return switch (pageIndex) {
      0 => 0,
      1 => 1,
      3 => 2,
      4 => 3,
      _ => 0,
    };
  }

  int _pageIndexFromNav(int navIndex) {
    return switch (navIndex) {
      0 => 0,
      1 => 1,
      2 => 3,
      3 => 4,
      _ => 0,
    };
  }
}
