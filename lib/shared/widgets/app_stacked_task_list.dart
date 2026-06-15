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
    this.onOutgoingChanged,
    this.onOutgoingComplete,
  });

  final List<T> items;
  final List<T> outgoingItems;
  final AppStackedTaskItemKey<T> itemKey;
  final AppStackedTaskItemBuilder<T> builder;
  final bool initiallyExpanded;
  final bool? expanded;
  final ValueChanged<bool>? onExpandedChanged;
  final ValueChanged<bool>? onOutgoingChanged;
  final ValueChanged<T>? onOutgoingComplete;

  static const expandedRevealKey = ValueKey('app-stacked-task-list-reveal');

  @override
  State<AppStackedTaskList<T>> createState() => _AppStackedTaskListState<T>();
}

class _AppStackedTaskListState<T> extends State<AppStackedTaskList<T>> {
  late bool _expanded;
  bool _showExpandedList = false;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _showExpandedList = widget.initiallyExpanded;
  }

  @override
  void didUpdateWidget(covariant AppStackedTaskList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_effectiveExpanded && _showExpandedList) {
      _showExpandedList = false;
    }
  }

  bool get _effectiveExpanded =>
      (widget.expanded ?? _expanded) || widget.outgoingItems.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final expanded = _effectiveExpanded;
    if (AppMotion.systemReduced(context)) {
      return expanded
          ? _buildExpandedList(context)
          : _buildStaticStack(context);
    }
    if (expanded && _showExpandedList) {
      return _buildExpandedList(context);
    }

    return _buildPhysicsStack(context, expanded: expanded);
  }

  Widget _buildPhysicsStack(
    BuildContext context, {
    required bool expanded,
  }) {
    final itemCount = widget.items.length;
    final targetHeight =
        expanded ? _expandedHeight(itemCount) : _collapsedHeight(itemCount);
    final initialHeight =
        expanded ? _collapsedHeight(itemCount) : _expandedHeight(itemCount);

    return SingleMotionBuilder(
      motion: AppMotion.taskStackMotion(context, expanded: expanded),
      value: targetHeight,
      from: initialHeight,
      onAnimationStatusChanged: (status) {
        // motor 的 bouncy 弹簧在展开方向落定时上报的是 dismissed 而非
        // completed，两个终止态都视为「动画结束」，否则永远切不回真实列表。
        final settled = status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed;
        if (!settled || !expanded || !mounted) {
          return;
        }
        setState(() => _showExpandedList = true);
      },
      builder: (context, height, child) {
        return ClipRect(
          child: Align(
            key: AppStackedTaskList.expandedRevealKey,
            alignment: Alignment.topCenter,
            heightFactor: _heightFactorFor(height, itemCount),
            child: SizedBox(
              height: _expandedHeight(itemCount),
              child: child,
            ),
          ),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = itemCount - 1; index >= 0; index -= 1)
            _StackPositionedCard(
              motion: AppMotion.taskStackMotion(context, expanded: expanded),
              expanded: expanded,
              index: index,
              child: widget.builder(context, widget.items[index]),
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
      ),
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

  void _setExpanded(bool value) {
    _showExpandedList = false;
    if (widget.expanded != null) {
      widget.onExpandedChanged?.call(value);
      return;
    }
    setState(() => _expanded = value);
  }
}

class _StackPositionedCard extends StatelessWidget {
  const _StackPositionedCard({
    required this.motion,
    required this.expanded,
    required this.index,
    required this.child,
  });

  final Motion motion;
  final bool expanded;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final targetPose =
        expanded ? _expandedPoseFor(index) : _collapsedPoseFor(index);
    final initialPose =
        expanded ? _collapsedPoseFor(index) : _expandedPoseFor(index);

    return MotionBuilder<_StackCardPose>(
      motion: motion,
      value: targetPose,
      from: initialPose,
      converter: const _StackCardPoseConverter(),
      builder: (context, pose, child) {
        final visible =
            pose.opacity > AppTaskStackTokens.motionEndpointTolerance;
        return Positioned(
          top: pose.top,
          left: AppMotion.hiddenProgress,
          right: AppMotion.hiddenProgress,
          child: IgnorePointer(
            ignoring: !visible,
            child: ExcludeSemantics(
              excluding: !visible,
              child: Transform.scale(
                alignment: Alignment.topCenter,
                scale: pose.scale,
                child: Opacity(
                  opacity: pose.opacity
                      .clamp(
                        AppMotion.hiddenProgress,
                        AppMotion.visibleProgress,
                      )
                      .toDouble(),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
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

class _StackCardPoseConverter extends MotionConverter<_StackCardPose> {
  const _StackCardPoseConverter();

  @override
  List<double> normalize(_StackCardPose value) {
    return [value.top, value.scale, value.opacity];
  }

  @override
  _StackCardPose denormalize(List<double> values) {
    return _StackCardPose(
      top: values[0],
      scale: values[1],
      opacity: values[2],
    );
  }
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
