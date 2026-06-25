import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class AppModalBottomPanel extends StatefulWidget {
  const AppModalBottomPanel({
    super.key,
    required this.visible,
    required this.dismissEnabled,
    required this.onDismiss,
    required this.child,
  });

  static const barrierKey = Key('app-modal-bottom-panel-barrier');
  static const surfaceKey = Key('app-modal-bottom-panel-surface');
  static const dragHandleKey = Key('app-modal-bottom-panel-drag-handle');

  final bool visible;
  final bool dismissEnabled;
  final VoidCallback onDismiss;
  final Widget child;

  @override
  State<AppModalBottomPanel> createState() => _AppModalBottomPanelState();
}

class _AppModalBottomPanelState extends State<AppModalBottomPanel>
    with SingleTickerProviderStateMixin {
  final GlobalKey _surfaceKey = GlobalKey();
  late final BoundedSingleMotionController _controller;
  late bool _rendered;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _rendered = widget.visible;
    _controller = BoundedSingleMotionController(
      motion: const CupertinoMotion(
        duration: AppBottomPanelTokens.motionDuration,
        bounce: AppBottomPanelTokens.motionBounce,
        snapToEnd: true,
      ),
      vsync: this,
      initialValue: AppMotion.hiddenProgress,
      lowerBound: AppMotion.hiddenProgress,
      upperBound: AppMotion.visibleProgress,
    )..addStatusListener(_handleMotionStatus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncVisibility();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = AppMotion.reduced(context);
    if (_reduceMotion == reduceMotion) return;
    _reduceMotion = reduceMotion;
    _syncVisibility();
  }

  @override
  void didUpdateWidget(covariant AppModalBottomPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.visible != widget.visible) {
      _syncVisibility();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleMotionStatus)
      ..dispose();
    super.dispose();
  }

  void _handleMotionStatus(AnimationStatus status) {
    if (status != AnimationStatus.dismissed ||
        widget.visible ||
        !_rendered ||
        !mounted) {
      return;
    }
    setState(() => _rendered = false);
  }

  void _syncVisibility() {
    if (widget.visible) {
      if (!_rendered) setState(() => _rendered = true);
      if (_reduceMotion) {
        _controller.value = AppMotion.visibleProgress;
      } else {
        _controller.forward();
      }
      return;
    }

    if (_reduceMotion) {
      _controller.value = AppMotion.hiddenProgress;
      if (_rendered) setState(() => _rendered = false);
    } else if (_controller.value <= AppMotion.hiddenProgress) {
      if (_rendered) setState(() => _rendered = false);
    } else {
      _controller.reverse();
    }
  }

  double get _panelHeight {
    final renderObject = _surfaceKey.currentContext?.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      return renderObject.size.height;
    }
    return MediaQuery.sizeOf(context).height *
        AppBottomPanelTokens.maxHeightFactor;
  }

  double get _progress => _controller.value
      .clamp(
        AppMotion.hiddenProgress,
        AppMotion.visibleProgress,
      )
      .toDouble();

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    if (!widget.dismissEnabled || _reduceMotion) return;
    final height = _panelHeight;
    if (height <= 0) return;
    _controller.value =
        _controller.value - (details.primaryDelta ?? 0) / height;
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    if (!widget.dismissEnabled || _reduceMotion) return;
    final draggedFraction = AppMotion.visibleProgress -
        _controller.value.clamp(
          AppMotion.hiddenProgress,
          AppMotion.visibleProgress,
        );
    final velocity = details.primaryVelocity ?? 0;
    if (draggedFraction >= AppBottomPanelTokens.dismissDragFraction ||
        velocity >= AppBottomPanelTokens.dismissVelocity) {
      widget.onDismiss();
      return;
    }
    _controller.forward(withVelocity: -velocity / _panelHeight);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final panelColor =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;
    final handleColor = isDark ? AppColors.darkBorder : AppColors.border;

    return PopScope(
      canPop: !widget.visible,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.visible && widget.dismissEnabled) {
          widget.onDismiss();
        }
      },
      child: Offstage(
        offstage: !_rendered,
        child: AnimatedBuilder(
          animation: _controller,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return GestureDetector(
                    key: AppModalBottomPanel.barrierKey,
                    behavior: HitTestBehavior.opaque,
                    onTap: widget.dismissEnabled ? widget.onDismiss : null,
                    child: ColoredBox(
                      color: Colors.black.withValues(
                        alpha: AppBottomPanelTokens.barrierOpacity * _progress,
                      ),
                    ),
                  );
                },
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final maxHeight = (constraints.maxHeight *
                          AppBottomPanelTokens.maxHeightFactor)
                      .clamp(0.0, constraints.maxHeight)
                      .toDouble();
                  return AnimatedBuilder(
                    animation: _controller,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: maxHeight,
                      ),
                      child: RepaintBoundary(
                        child: Material(
                          key: _surfaceKey,
                          color: Colors.transparent,
                          child: Container(
                            key: AppModalBottomPanel.surfaceKey,
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.cardPadding,
                              AppSpacing.sm,
                              AppSpacing.cardPadding,
                              AppSpacing.lg,
                            ),
                            decoration: ShapeDecoration(
                              color: panelColor,
                              shape: AppShapes.smoothRectOnly(
                                topLeft: AppRadius.sheet,
                                topRight: AppRadius.sheet,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onVerticalDragUpdate:
                                      _handleVerticalDragUpdate,
                                  onVerticalDragEnd: _handleVerticalDragEnd,
                                  child: Semantics(
                                    label: '下滑关闭面板',
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: AppSpacing.sm,
                                      ),
                                      child: Container(
                                        key: AppModalBottomPanel.dragHandleKey,
                                        width: AppBottomPanelTokens
                                            .dragHandleWidth,
                                        height: AppBottomPanelTokens
                                            .dragHandleHeight,
                                        decoration: BoxDecoration(
                                          color: handleColor,
                                          borderRadius:
                                              AppShapes.smoothBorderRadius(
                                            AppBottomPanelTokens
                                                    .dragHandleHeight /
                                                2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Flexible(
                                  child: _BottomInsetFree(
                                    child: widget.child,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    builder: (context, child) {
                      final bottomInset =
                          MediaQuery.viewInsetsOf(context).bottom;
                      return Align(
                        alignment: Alignment.bottomCenter,
                        child: Transform.translate(
                          offset: Offset(
                            0,
                            (AppMotion.visibleProgress - _progress) *
                                    constraints.maxHeight -
                                bottomInset,
                          ),
                          child: child,
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
          builder: (context, child) {
            return IgnorePointer(
              ignoring:
                  !widget.visible && _progress <= AppMotion.hiddenProgress,
              child: child,
            );
          },
        ),
      ),
    );
  }
}

class _BottomInsetFree extends StatelessWidget {
  const _BottomInsetFree({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: child,
    );
  }
}
