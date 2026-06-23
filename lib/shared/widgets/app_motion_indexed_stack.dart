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
    final animate = !AppMotion.systemReduced(context);
    final pageIndexes = [
      for (var childIndex = 0; childIndex < children.length; childIndex++)
        if (childIndex != index) childIndex,
      if (index >= 0 && index < children.length) index,
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final childIndex in pageIndexes)
          _MotionPage(
            key: ValueKey(childIndex),
            selected: childIndex == index,
            animate: animate,
            child: children[childIndex],
          ),
      ],
    );
  }
}

class _MotionPage extends StatefulWidget {
  const _MotionPage({
    super.key,
    required this.selected,
    required this.animate,
    required this.child,
  });

  final bool selected;
  final bool animate;
  final Widget child;

  @override
  State<_MotionPage> createState() => _MotionPageState();
}

class _MotionPageState extends State<_MotionPage> {
  late bool _rendered;

  @override
  void initState() {
    super.initState();
    _rendered = widget.selected;
  }

  @override
  void didUpdateWidget(covariant _MotionPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) {
      _rendered = true;
    }
  }

  void _handleStatus(AnimationStatus status) {
    final settled = status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed;
    if (widget.selected || !settled || !_rendered || !mounted) {
      return;
    }
    setState(() => _rendered = false);
  }

  @override
  Widget build(BuildContext context) {
    return Offstage(
      offstage: widget.animate ? !_rendered : !widget.selected,
      child: TickerMode(
        enabled: widget.animate ? _rendered : widget.selected,
        child: IgnorePointer(
          ignoring: !widget.selected,
          child: ExcludeSemantics(
            excluding: !widget.selected,
            child: widget.animate
                ? SingleMotionBuilder(
                    motion: AppMotion.pageSwitchScaleMotion(context),
                    value: widget.selected
                        ? AppMotion.visibleProgress
                        : AppMotion.hiddenProgress,
                    onAnimationStatusChanged: _handleStatus,
                    builder: (context, progress, child) {
                      final clamped = progress.clamp(
                        AppMotion.hiddenProgress,
                        AppMotion.visibleProgress,
                      );
                      return Transform.scale(
                        scale: AppMotion.pageSwitchScaleValue(clamped),
                        child: child,
                      );
                    },
                    child: widget.child,
                  )
                : widget.child,
          ),
        ),
      ),
    );
  }
}
