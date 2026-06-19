import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_task_stack_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_diff_task_list_motion.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

typedef AppStackedTaskItemKey<T> = String Function(T item);
typedef AppStackedTaskItemBuilder<T> = Widget Function(
  BuildContext context,
  T item,
);

class AppStackedTaskList<T> extends StatefulWidget {
  const AppStackedTaskList({
    super.key,
    required this.items,
    required this.itemKey,
    required this.builder,
    this.outgoingItems = const [],
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpandedChanged,
    this.onExpandedSettled,
    this.onOutgoingChanged,
    this.onOutgoingComplete,
    this.renderExpandedList = true,
  });

  final List<T> items;
  final List<T> outgoingItems;
  final AppStackedTaskItemKey<T> itemKey;
  final AppStackedTaskItemBuilder<T> builder;
  final bool initiallyExpanded;
  final bool? expanded;
  final ValueChanged<bool>? onExpandedChanged;
  final VoidCallback? onExpandedSettled;
  final ValueChanged<bool>? onOutgoingChanged;
  final ValueChanged<T>? onOutgoingComplete;
  final bool renderExpandedList;

  static const expandedRevealKey = ValueKey('app-stacked-task-list-reveal');

  @override
  State<AppStackedTaskList<T>> createState() => _AppStackedTaskListState<T>();
}

class _AppStackedTaskListState<T> extends State<AppStackedTaskList<T>>
    with SingleTickerProviderStateMixin {
  late bool _expanded;
  bool _showExpandedList = false;
  bool _transitioning = false;
  late final BoundedSingleMotionController _progress;

  @override
  void initState() {
    super.initState();
    final expanded = widget.expanded ?? widget.initiallyExpanded;
    _expanded = expanded;
    _showExpandedList = expanded && widget.renderExpandedList;
    _progress = BoundedSingleMotionController(
      motion: const CupertinoMotion.bouncy(
        duration: AppTaskStackTokens.taskStackExpand,
        extraBounce: AppTaskStackTokens.taskStackBounce,
        snapToEnd: true,
      ),
      vsync: this,
      initialValue:
          expanded ? AppMotion.visibleProgress : AppMotion.hiddenProgress,
      lowerBound: AppMotion.hiddenProgress,
      upperBound: AppMotion.visibleProgress,
    )..addStatusListener(_handleMotionStatus);
  }

  @override
  void didUpdateWidget(covariant AppStackedTaskList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldExpanded = _expandedFor(oldWidget);
    final expanded = _effectiveExpanded;
    if (oldExpanded != expanded) {
      _animateTo(expanded);
    } else if (!expanded && _showExpandedList) {
      setState(() => _showExpandedList = false);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AppMotion.systemReduced(context)) return;
    _progress.value = _effectiveExpanded
        ? AppMotion.visibleProgress
        : AppMotion.hiddenProgress;
    _transitioning = false;
    _showExpandedList = _effectiveExpanded && widget.renderExpandedList;
  }

  @override
  void dispose() {
    _progress
      ..removeStatusListener(_handleMotionStatus)
      ..dispose();
    super.dispose();
  }

  bool get _effectiveExpanded =>
      (widget.expanded ?? _expanded) || widget.outgoingItems.isNotEmpty;

  bool _expandedFor(AppStackedTaskList<T> value) {
    return (value.expanded ?? _expanded) || value.outgoingItems.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final expanded = _effectiveExpanded;
    if (AppMotion.systemReduced(context)) {
      if (expanded && widget.renderExpandedList) {
        return _buildExpandedList(context);
      }
      return expanded
          ? _buildPhysicsStack(context, expanded: true)
          : _buildStaticStack(context);
    }
    if (expanded && _showExpandedList && widget.renderExpandedList) {
      return _buildExpandedList(context);
    }

    return _buildPhysicsStack(context, expanded: expanded);
  }

  Widget _buildPhysicsStack(
    BuildContext context, {
    required bool expanded,
  }) {
    final itemCount = widget.items.length;
    final previewLimit = _transitioning || expanded
        ? widget.items.length
        : AppTaskStackTokens.maxCollapsedItems;
    final previewItems =
        widget.items.take(previewLimit).toList(growable: false);
    final expandedHeight = _expandedHeight(itemCount);

    final animatedCards = Flow(
      delegate: _StackCardsFlowDelegate(
        progress: _progress,
        itemCount: previewItems.length,
      ),
      children: [
        for (final item in previewItems)
          RepaintBoundary(child: widget.builder(context, item)),
      ],
    );

    return Stack(
      children: [
        AnimatedBuilder(
          animation: _progress,
          child: SizedBox(
            height: expandedHeight,
            child: animatedCards,
          ),
          builder: (context, child) {
            final height = _lerp(
              _collapsedHeight(itemCount),
              expandedHeight,
              _progress.value,
            );
            return ClipRect(
              child: Align(
                key: AppStackedTaskList.expandedRevealKey,
                alignment: Alignment.topCenter,
                heightFactor: _heightFactorFor(height, itemCount),
                child: child,
              ),
            );
          },
        ),
        if (!expanded)
          Positioned.fill(
            child: AppPressableSurface(
              onPressed: () => _setExpanded(true),
              semanticLabel: '展开待办任务堆叠',
              clipBehavior: Clip.none,
              padding: EdgeInsets.zero,
              child: const SizedBox.expand(),
            ),
          ),
      ],
    );
  }

  void _animateTo(bool expanded) {
    _showExpandedList = false;
    if (AppMotion.systemReduced(context)) {
      _progress.value =
          expanded ? AppMotion.visibleProgress : AppMotion.hiddenProgress;
      _transitioning = false;
      _showExpandedList = expanded && widget.renderExpandedList;
      return;
    }
    setState(() => _transitioning = true);
    _progress.motion = AppMotion.taskStackMotion(
      context,
      expanded: expanded,
    );
    if (expanded) {
      _progress.forward();
    } else {
      _progress.reverse();
    }
  }

  void _handleMotionStatus(AnimationStatus status) {
    final settled = status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed;
    if (!settled || !mounted || !_transitioning) return;
    setState(() {
      _transitioning = false;
      _showExpandedList = _effectiveExpanded && widget.renderExpandedList;
    });
    if (_effectiveExpanded) {
      widget.onExpandedSettled?.call();
    }
  }

  double _heightFactorFor(double height, int itemCount) {
    final expandedHeight = _expandedHeight(itemCount);
    if (expandedHeight <= AppMotion.hiddenProgress) {
      return AppMotion.hiddenProgress;
    }
    return (height / expandedHeight)
        .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
        .toDouble();
  }

  Widget _buildExpandedList(BuildContext context) {
    return AppDiffTaskListMotion<T>(
      items: widget.items,
      outgoingItems: widget.outgoingItems,
      itemKey: widget.itemKey,
      onOutgoingChanged: widget.onOutgoingChanged,
      onOutgoingComplete: widget.onOutgoingComplete,
      builder: widget.builder,
    );
  }

  Widget _buildStaticStack(BuildContext context) {
    final visibleItems = widget.items
        .take(AppTaskStackTokens.maxCollapsedItems)
        .toList(growable: false);
    return SizedBox(
      height: _collapsedHeight(widget.items.length),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = visibleItems.length - 1; index >= 0; index -= 1)
            Positioned(
              top: _collapsedTopFor(index),
              left: AppMotion.hiddenProgress,
              right: AppMotion.hiddenProgress,
              child: Transform.scale(
                alignment: Alignment.topCenter,
                scale: _collapsedScaleFor(index),
                child: Opacity(
                  opacity: _collapsedOpacityFor(index),
                  child: widget.builder(context, visibleItems[index]),
                ),
              ),
            ),
          Positioned.fill(
            child: AppPressableSurface(
              onPressed: () => _setExpanded(true),
              semanticLabel: '展开待办任务堆叠',
              clipBehavior: Clip.none,
              padding: EdgeInsets.zero,
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }

  void _setExpanded(bool value) {
    if (widget.expanded != null) {
      widget.onExpandedChanged?.call(value);
      return;
    }
    setState(() => _expanded = value);
    _animateTo(value);
  }
}

class _StackCardsFlowDelegate extends FlowDelegate {
  _StackCardsFlowDelegate({
    required this.progress,
    required this.itemCount,
  }) : super(repaint: progress);

  final Animation<double> progress;
  final int itemCount;

  @override
  BoxConstraints getConstraintsForChild(
    int index,
    BoxConstraints constraints,
  ) {
    return BoxConstraints.tightFor(width: constraints.maxWidth);
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final rawProgress = progress.value;
    final opacityProgress = rawProgress
        .clamp(
          AppMotion.hiddenProgress,
          AppMotion.visibleProgress,
        )
        .toDouble();
    for (var index = itemCount - 1; index >= 0; index -= 1) {
      final collapsed = _collapsedPoseFor(index);
      final expanded = _expandedPoseFor(index);
      final top = _lerp(collapsed.top, expanded.top, rawProgress);
      final scale = _lerp(collapsed.scale, expanded.scale, rawProgress);
      final opacity =
          _lerp(collapsed.opacity, expanded.opacity, opacityProgress).clamp(
        AppMotion.hiddenProgress,
        AppMotion.visibleProgress,
      );
      final childWidth =
          context.getChildSize(index)?.width ?? context.size.width;
      final horizontalInset = (context.size.width - childWidth * scale) / 2;
      final transform = Matrix4.identity()
        ..translateByDouble(horizontalInset, top, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
      context.paintChild(
        index,
        transform: transform,
        opacity: opacity.toDouble(),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StackCardsFlowDelegate oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.itemCount != itemCount;
  }
}

class _StackCardPose {
  const _StackCardPose({
    required this.top,
    required this.scale,
    required this.opacity,
  });

  final double top;
  final double scale;
  final double opacity;

  @override
  bool operator ==(Object other) {
    return other is _StackCardPose &&
        other.top == top &&
        other.scale == scale &&
        other.opacity == opacity;
  }

  @override
  int get hashCode => Object.hash(top, scale, opacity);
}

_StackCardPose _expandedPoseFor(int index) {
  return _StackCardPose(
    top: AppTaskStackTokens.expandedItemStride * index,
    scale: AppMotion.restScale,
    opacity: AppMotion.visibleProgress,
  );
}

_StackCardPose _collapsedPoseFor(int index) {
  return _StackCardPose(
    top: _collapsedTopFor(index),
    scale: _collapsedScaleFor(index),
    opacity: _collapsedOpacityFor(index),
  );
}

double _collapsedTopFor(int index) {
  final visibleIndex = _visibleStackIndexFor(index);
  return AppTaskStackTokens.backCardOffset * visibleIndex;
}

double _collapsedScaleFor(int index) {
  return switch (_visibleStackIndexFor(index)) {
    0 => AppMotion.restScale,
    1 => AppTaskStackTokens.secondCardScale,
    _ => AppTaskStackTokens.thirdCardScale,
  };
}

double _collapsedOpacityFor(int index) {
  if (index >= AppTaskStackTokens.maxCollapsedItems) {
    return AppMotion.hiddenProgress;
  }
  return switch (index) {
    0 => AppMotion.visibleProgress,
    1 => AppTaskStackTokens.secondCardOpacity,
    _ => AppTaskStackTokens.thirdCardOpacity,
  };
}

int _visibleStackIndexFor(int index) {
  return index.clamp(0, AppTaskStackTokens.maxCollapsedItems - 1);
}

double _collapsedHeight(int itemCount) {
  if (itemCount <= 0) return AppMotion.hiddenProgress;
  final visibleCount = itemCount.clamp(1, AppTaskStackTokens.maxCollapsedItems);
  return AppTaskStackTokens.expandedItemStride +
      AppTaskStackTokens.backCardOffset * (visibleCount - 1);
}

double _expandedHeight(int itemCount) {
  return AppTaskStackTokens.expandedItemStride * itemCount;
}

double _lerp(double begin, double end, double progress) {
  return begin + (end - begin) * progress;
}
