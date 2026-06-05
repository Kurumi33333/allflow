import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppMotionIndexedStack extends StatelessWidget {
  const AppMotionIndexedStack({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.systemReduced(context) ||
        AppMotion.reduceExpensiveEffects(context)) {
      return IndexedStack(index: index, children: children);
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        for (var childIndex = 0; childIndex < children.length; childIndex++)
          _MotionPage(
            selected: childIndex == index,
            child: children[childIndex],
          ),
      ],
    );
  }
}

class _MotionPage extends StatelessWidget {
  const _MotionPage({
    required this.selected,
    required this.child,
  });

  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleMotionBuilder(
      motion: AppMotion.subtleMotion(context, AppMotionPreset.spatial),
      value: selected ? AppMotion.visibleProgress : AppMotion.hiddenProgress,
      builder: (context, progress, child) {
        final clamped = progress.clamp(
          AppMotion.hiddenProgress,
          AppMotion.visibleProgress,
        );
        return IgnorePointer(
          ignoring: !selected,
          child: ExcludeSemantics(
            excluding: !selected,
            child: Opacity(
              opacity: AppMotion.pageSwitchOpacity(clamped),
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
