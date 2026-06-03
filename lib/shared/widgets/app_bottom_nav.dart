import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_glass_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return RepaintBoundary(
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: AppGlassTokens.blurSigma,
            sigmaY: AppGlassTokens.blurSigma,
          ),
          child: Container(
            key: const Key('bottom-tab-bar'),
            color: AppGlassTokens.backdropColor(context),
            padding: EdgeInsets.only(bottom: bottomInset),
            child: SizedBox(
              height: 72,
              child: Row(
                children: [
                  Expanded(
                    child: _NavButton(
                      key: const Key('bottom-tab-today'),
                      icon: AppIcons.inbox_outlined,
                      label: '收集箱',
                      isActive: currentIndex == 0,
                      onTap: () => onTap(0),
                    ),
                  ),
                  Expanded(
                    child: _NavButton(
                      key: const Key('bottom-tab-calendar'),
                      icon: AppIcons.calendar_month,
                      label: '日历',
                      isActive: currentIndex == 1,
                      onTap: () => onTap(1),
                    ),
                  ),
                  Expanded(
                    child: _NavButton(
                      key: const Key('bottom-tab-spaces'),
                      icon: AppIcons.groups_outlined,
                      label: '空间',
                      isActive: currentIndex == 2,
                      onTap: () => onTap(2),
                    ),
                  ),
                  Expanded(
                    child: _NavButton(
                      key: const Key('bottom-tab-profile'),
                      icon: AppIcons.person_outline,
                      label: '我的',
                      isActive: currentIndex == 3,
                      onTap: () => onTap(3),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    super.key,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = colorScheme.primary;
    final inactiveColor = colorScheme.onSurfaceVariant;
    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel: label,
      overlayColor: Colors.transparent,
      constraints: const BoxConstraints(minHeight: 72),
      child: Icon(
        icon,
        color: isActive ? activeColor : inactiveColor,
        size: 22,
      ),
    );
  }
}
