import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_task_stack_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_diff_task_list_motion.dart';
import 'package:allflow/shared/widgets/app_stacked_task_list_layout.dart';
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
    final fullHeight = expandedHeight(itemCount);

    final animatedCards = Flow(
      delegate: StackCardsFlowDelegate(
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
            height: fullHeight,
            child: animatedCards,
          ),
          builder: (context, child) {
            final height = stackLerp(
              collapsedHeight(itemCount),
              fullHeight,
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
    final fullHeight = expandedHeight(itemCount);
    if (fullHeight <= AppMotion.hiddenProgress) {
      return AppMotion.hiddenProgress;
    }
    return (height / fullHeight)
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
      height: collapsedHeight(widget.items.length),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var index = visibleItems.length - 1; index >= 0; index -= 1)
            Positioned(
              top: collapsedTopFor(index),
              left: AppMotion.hiddenProgress,
              right: AppMotion.hiddenProgress,
              child: Transform.scale(
                alignment: Alignment.topCenter,
                scale: collapsedScaleFor(index),
                child: Opacity(
                  opacity: collapsedOpacityFor(index),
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
