import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_task_stack_tokens.dart';
import 'package:allflow/shared/widgets/app_diff_task_list_motion.dart';
import 'package:allflow/shared/widgets/app_stacked_task_list_layout.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:motor/motor.dart';

typedef AppStackedTaskItemKey<T> = String Function(T item);
typedef AppStackedTaskItemBuilder<T> = Widget Function(
  BuildContext context,
  T item,
);

/// Lazy sliver that keeps one render tree throughout stack expand/collapse.
class AppStackedTaskSliver<T> extends StatefulWidget {
  const AppStackedTaskSliver({
    super.key,
    required this.items,
    required this.itemKey,
    required this.builder,
    this.outgoingItems = const [],
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpandedChanged,
    this.onExpandedSettled,
    this.outgoingHoldDurationFor,
    this.onOutgoingChanged,
    this.onOutgoingComplete,
    this.backSheetColor,
  });

  final List<T> items;
  final List<T> outgoingItems;
  final AppStackedTaskItemKey<T> itemKey;
  final AppStackedTaskItemBuilder<T> builder;
  final bool initiallyExpanded;
  final bool? expanded;
  final ValueChanged<bool>? onExpandedChanged;
  final VoidCallback? onExpandedSettled;
  final Duration? Function(T item)? outgoingHoldDurationFor;
  final ValueChanged<bool>? onOutgoingChanged;
  final ValueChanged<T>? onOutgoingComplete;

  /// Fill of the rounded sheets peeking out behind a collapsed stack;
  /// defaults to the theme surface.
  final Color? backSheetColor;

  static const expandedRevealKey = ValueKey(
    'app-stacked-task-sliver-reveal',
  );

  @override
  State<AppStackedTaskSliver<T>> createState() =>
      _AppStackedTaskSliverState<T>();
}

class _AppStackedTaskSliverState<T> extends State<AppStackedTaskSliver<T>>
    with
        SingleTickerProviderStateMixin,
        AppDiffMotionTracking<T, AppStackedTaskSliver<T>> {
  late bool _expanded;
  bool _transitioning = false;
  late final BoundedSingleMotionController _progress;

  @override
  AppDiffItemKey<T> get diffItemKey => widget.itemKey;
  @override
  List<T> get diffItems => widget.items;
  @override
  List<T> get diffOutgoingItems => widget.outgoingItems;
  @override
  bool get diffAnimateInsert => true;
  @override
  bool get diffAnimateRemove => true;
  @override
  Duration? Function(T item)? get diffOutgoingHoldDurationFor =>
      widget.outgoingHoldDurationFor;
  @override
  ValueChanged<bool>? get diffOnOutgoingChanged => widget.onOutgoingChanged;
  @override
  ValueChanged<T>? get diffOnOutgoingComplete => widget.onOutgoingComplete;

  @override
  void initState() {
    super.initState();
    final expanded = widget.expanded ?? widget.initiallyExpanded;
    _expanded = expanded;
    diffPreviousItems = mapItems(widget.items);
    _progress = BoundedSingleMotionController(
      motion: const CupertinoMotion.smooth(
        duration: AppTaskStackTokens.taskStackExpand,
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
  void didUpdateWidget(covariant AppStackedTaskSliver<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldExpanded = _expandedFor(oldWidget);
    final expanded = _effectiveExpanded;
    if (oldExpanded != expanded) {
      _animateTo(expanded);
    }
    diffDidUpdateWidget();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AppMotion.systemReduced(context)) return;
    _progress.value = _effectiveExpanded
        ? AppMotion.visibleProgress
        : AppMotion.hiddenProgress;
    _transitioning = false;
  }

  @override
  void dispose() {
    diffDispose();
    _progress
      ..removeStatusListener(_handleMotionStatus)
      ..dispose();
    super.dispose();
  }

  bool get _effectiveExpanded =>
      (widget.expanded ?? _expanded) || widget.outgoingItems.isNotEmpty;

  bool _expandedFor(AppStackedTaskSliver<T> value) {
    return (value.expanded ?? _expanded) || value.outgoingItems.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return buildDiffSliver(
      widget.builder,
      (itemCount, itemBuilder, revision) => _AppStackedSliverLayout(
        key: AppStackedTaskSliver.expandedRevealKey,
        progress: _progress,
        itemCount: itemCount,
        onCollapsedTap: _effectiveExpanded ? null : () => _setExpanded(true),
        delegate: _AppStackedTaskSliverDelegate(
          revision: revision,
          itemCount: itemCount,
          itemBuilder: (context, index) {
            final child = itemBuilder(context, index);
            if (child == null) return null;
            return _AppStackedTaskPose(
              key: child.key,
              index: index,
              progress: _progress,
              backSheetColor: widget.backSheetColor,
              child: RepaintBoundary(child: child),
            );
          },
        ),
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

  void _animateTo(bool expanded) {
    if (AppMotion.systemReduced(context)) {
      _progress.value =
          expanded ? AppMotion.visibleProgress : AppMotion.hiddenProgress;
      _transitioning = false;
      if (expanded) widget.onExpandedSettled?.call();
      return;
    }
    _transitioning = true;
    _progress.motion = AppMotion.taskStackMotion(context);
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
    _transitioning = false;
    if (_effectiveExpanded) widget.onExpandedSettled?.call();
  }
}

class _AppStackedTaskPose extends StatelessWidget {
  const _AppStackedTaskPose({
    super.key,
    required this.index,
    required this.progress,
    required this.backSheetColor,
    required this.child,
  });

  final int index;
  final Animation<double> progress;
  final Color? backSheetColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (index == 0) return child;

    final scale = progress.drive(
      Tween<double>(
        begin: collapsedScaleFor(index),
        end: AppMotion.restScale,
      ),
    );
    final colors = AppColors.of(context);
    final sheetColor = backSheetColor ?? colors.surface;
    // 折叠时把后层任务盖成圆角卡片，露出的边缘读作叠放；展开过程中淡出。
    // 通过颜色透明度淡出，避免 Opacity 产生离屏图层。
    final backSheet = Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: progress,
          builder: (context, _) {
            final fade = (AppMotion.visibleProgress - progress.value)
                .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress);
            return DecoratedBox(
              decoration: ShapeDecoration(
                color: sheetColor.withValues(alpha: sheetColor.a * fade),
                shape: AppShapes.smoothRect(
                  AppTaskStackTokens.backCardRadius,
                  side: BorderSide(
                    color: colors.borderSubtle.withValues(
                      alpha: colors.borderSubtle.a * fade,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    final scaledChild = ScaleTransition(
      alignment: Alignment.topCenter,
      scale: scale,
      child: Stack(children: [child, backSheet]),
    );

    return scaledChild;
  }
}

class _AppStackedSliverLayout extends SliverMultiBoxAdaptorWidget {
  const _AppStackedSliverLayout({
    super.key,
    required super.delegate,
    required this.progress,
    required this.itemCount,
    required this.onCollapsedTap,
  });

  final Animation<double> progress;
  final int itemCount;
  final VoidCallback? onCollapsedTap;

  @override
  RenderSliverMultiBoxAdaptor createRenderObject(BuildContext context) {
    final element = context as SliverMultiBoxAdaptorElement;
    return _RenderAppStackedTaskSliver(
      childManager: element,
      progress: progress,
      itemCount: itemCount,
      onCollapsedTap: onCollapsedTap,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderAppStackedTaskSliver renderObject,
  ) {
    renderObject
      ..progress = progress
      ..itemCount = itemCount
      ..onCollapsedTap = onCollapsedTap;
  }
}

class _AppStackedTaskSliverDelegate extends SliverChildBuilderDelegate {
  _AppStackedTaskSliverDelegate({
    required this.revision,
    required int itemCount,
    required NullableIndexedWidgetBuilder itemBuilder,
  }) : super(
          itemBuilder,
          childCount: itemCount,
          addRepaintBoundaries: false,
        );

  final Object revision;

  @override
  bool shouldRebuild(covariant _AppStackedTaskSliverDelegate oldDelegate) {
    return revision != oldDelegate.revision;
  }
}

class _RenderAppStackedTaskSliver extends RenderSliverList {
  _RenderAppStackedTaskSliver({
    required super.childManager,
    required Animation<double> progress,
    required int itemCount,
    required VoidCallback? onCollapsedTap,
  })  : _progress = progress,
        _extentProgress = _clampProgress(progress.value),
        _itemCount = itemCount,
        _onCollapsedTap = onCollapsedTap {
    _tapRecognizer = TapGestureRecognizer(debugOwner: this)
      ..onTap = _onCollapsedTap;
  }

  late final TapGestureRecognizer _tapRecognizer;

  Animation<double> get progress => _progress;
  Animation<double> _progress;
  double _extentProgress;
  set progress(Animation<double> value) {
    if (identical(_progress, value)) return;
    if (attached) _progress.removeListener(_handleProgressChanged);
    _progress = value;
    _extentProgress = _clampProgress(value.value);
    if (attached) _progress.addListener(_handleProgressChanged);
    markNeedsLayout();
  }

  int get itemCount => _itemCount;
  int _itemCount;
  set itemCount(int value) {
    if (_itemCount == value) return;
    _itemCount = value;
    markNeedsLayout();
  }

  VoidCallback? get onCollapsedTap => _onCollapsedTap;
  VoidCallback? _onCollapsedTap;
  set onCollapsedTap(VoidCallback? value) {
    if (_onCollapsedTap == value) return;
    _onCollapsedTap = value;
    _tapRecognizer.onTap = value;
  }

  bool get _acceptsCollapsedTap =>
      _onCollapsedTap != null &&
      _progress.value <
          AppMotion.visibleProgress -
              AppTaskStackTokens.motionEndpointTolerance;

  bool get _blocksChildInteraction =>
      _progress.value <
      AppMotion.visibleProgress - AppTaskStackTokens.motionEndpointTolerance;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(_handleProgressChanged);
  }

  @override
  void detach() {
    _progress.removeListener(_handleProgressChanged);
    super.detach();
  }

  @override
  void dispose() {
    _tapRecognizer.dispose();
    super.dispose();
  }

  static double _clampProgress(double value) {
    return value
        .clamp(
          AppMotion.hiddenProgress,
          AppMotion.visibleProgress,
        )
        .toDouble();
  }

  void _handleProgressChanged() {
    final next = _clampProgress(_progress.value);
    switch (_progress.status) {
      case AnimationStatus.forward:
        if (next > _extentProgress) _extentProgress = next;
      case AnimationStatus.reverse:
        if (next < _extentProgress) _extentProgress = next;
      case AnimationStatus.completed:
        _extentProgress = AppMotion.visibleProgress;
      case AnimationStatus.dismissed:
        _extentProgress = AppMotion.hiddenProgress;
    }
    markNeedsLayout();
  }

  @override
  bool paintsChild(RenderBox child) {
    return super.paintsChild(child) &&
        (indexOf(child) < AppTaskStackTokens.maxCollapsedItems ||
            _progress.value > AppTaskStackTokens.motionEndpointTolerance);
  }

  @override
  void performLayout() {
    super.performLayout();
    final currentGeometry = geometry;
    if (currentGeometry == null ||
        currentGeometry.scrollOffsetCorrection != null) {
      return;
    }

    final rawProgress = _progress.value;
    final extentProgress = _progress.status == AnimationStatus.forward &&
            rawProgress > _extentProgress
        ? rawProgress
        : _extentProgress;
    final animatedExtent = stackLerp(
      collapsedHeight(_itemCount),
      expandedHeight(_itemCount),
      extentProgress,
    );
    final paintExtent = calculatePaintOffset(
      constraints,
      from: AppMotion.hiddenProgress,
      to: animatedExtent,
    );
    final cacheExtent = calculateCacheOffset(
      constraints,
      from: AppMotion.hiddenProgress,
      to: animatedExtent,
    );

    geometry = currentGeometry.copyWith(
      scrollExtent: animatedExtent,
      paintExtent: paintExtent,
      layoutExtent: paintExtent,
      maxPaintExtent: animatedExtent,
      hitTestExtent: paintExtent,
      cacheExtent: cacheExtent,
      visible: paintExtent > AppMotion.hiddenProgress,
      hasVisualOverflow: animatedExtent > constraints.remainingPaintExtent ||
          constraints.scrollOffset > AppMotion.hiddenProgress,
    );
  }

  @override
  double childMainAxisPosition(RenderBox child) {
    final index = indexOf(child);
    final expandedTop = childScrollOffset(child) ?? expandedPoseFor(index).top;
    return stackLerp(
          collapsedTopFor(index),
          expandedTop,
          _progress.value,
        ) -
        constraints.scrollOffset;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (firstChild == null || geometry!.paintExtent <= 0) return;
    assert(
      constraints.axis == Axis.vertical &&
          constraints.axisDirection == AxisDirection.down,
      'AppStackedTaskSliver supports a downward vertical viewport.',
    );

    var child = lastChild;
    while (child != null) {
      final mainAxisPosition = childMainAxisPosition(child);
      if (paintsChild(child) &&
          mainAxisPosition < geometry!.paintExtent &&
          mainAxisPosition + paintExtentOf(child) > 0) {
        context.paintChild(
          child,
          offset + Offset(0, mainAxisPosition),
        );
      }
      child = childBefore(child);
    }
  }

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    if (_blocksChildInteraction) return false;
    return super.hitTestChildren(
      result,
      mainAxisPosition: mainAxisPosition,
      crossAxisPosition: crossAxisPosition,
    );
  }

  @override
  bool hitTestSelf({
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    return _acceptsCollapsedTap;
  }

  @override
  void handleEvent(PointerEvent event, covariant SliverHitTestEntry entry) {
    if (event is PointerDownEvent && _acceptsCollapsedTap) {
      _tapRecognizer.addPointer(event);
    }
  }
}
