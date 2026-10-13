import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppMotionIndexedStack extends StatefulWidget {
  const AppMotionIndexedStack({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<AppMotionIndexedStack> createState() => _AppMotionIndexedStackState();
}

class _AppMotionIndexedStackState extends State<AppMotionIndexedStack> {
  double _slideDirection = 1;

  @override
  void didUpdateWidget(covariant AppMotionIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _slideDirection = widget.index > oldWidget.index ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final animate = !AppMotion.systemReduced(context);
    final pageIndexes = [
      for (var childIndex = 0;
          childIndex < widget.children.length;
          childIndex++)
        if (childIndex != widget.index) childIndex,
      if (widget.index >= 0 && widget.index < widget.children.length)
        widget.index,
    ];
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final childIndex in pageIndexes)
          _MotionPage(
            key: ValueKey(childIndex),
            selected: childIndex == widget.index,
            animate: animate,
            slideDirection: _slideDirection,
            child: widget.children[childIndex],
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
    required this.slideDirection,
    required this.child,
  });

  final bool selected;
  final bool animate;
  final double slideDirection;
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
    if (widget.selected != oldWidget.selected) {
      _rendered = widget.selected;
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
                    motion: AppMotion.pageSwitchMotion(context),
                    active: widget.selected,
                    value: widget.selected
                        ? AppMotion.visibleProgress
                        : AppMotion.hiddenProgress,
                    onAnimationStatusChanged: _handleStatus,
                    builder: (context, progress, child) {
                      final normalizedProgress = progress
                          .clamp(
                            AppMotion.hiddenProgress,
                            AppMotion.visibleProgress,
                          )
                          .toDouble();
                      return AppMotionOpacityValue(
                        value: normalizedProgress,
                        child: Transform.translate(
                          offset: Offset(
                            (AppMotion.visibleProgress - normalizedProgress) *
                                AppMotion.pageSwitchOffset *
                                widget.slideDirection,
                            0,
                          ),
                          child: child,
                        ),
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
