import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:smooth_sheets/smooth_sheets.dart';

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

class _AppModalBottomPanelState extends State<AppModalBottomPanel> {
  final GlobalKey _surfaceMeasureKey = GlobalKey();
  late final SheetController _controller;
  late bool _rendered;
  var _dismissArmed = false;
  var _dismissRequested = false;
  var _handleDragDistance = 0.0;
  var _syncEpoch = 0;

  @override
  void initState() {
    super.initState();
    _rendered = widget.visible;
    _controller = SheetController()..addListener(_handleSheetOffset);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncVisibility();
    });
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
      ..removeListener(_handleSheetOffset)
      ..dispose();
    super.dispose();
  }

  Future<void> _syncVisibility() async {
    final epoch = ++_syncEpoch;
    if (widget.visible) {
      _dismissRequested = false;
      _dismissArmed = false;
      if (!_rendered) setState(() => _rendered = true);
      await _animateTo(const SheetOffset(1));
      if (!mounted || epoch != _syncEpoch || !widget.visible) return;
      _dismissArmed = true;
      return;
    }

    _dismissArmed = false;
    await _animateTo(const SheetOffset(0));
    if (!mounted || epoch != _syncEpoch || widget.visible || !_rendered) return;
    setState(() => _rendered = false);
  }

  Future<void> _animateTo(SheetOffset offset) {
    if (!_controller.hasClient) {
      return Future<void>.delayed(Duration.zero, () => _animateTo(offset));
    }
    if (AppMotion.systemReduced(context)) {
      return _controller.animateTo(
        offset,
        duration: Duration.zero,
        curve: Curves.linear,
      );
    }
    return _controller.animateTo(
      offset,
      duration: AppBottomPanelTokens.motionDuration,
      curve: AppMotion.standard,
    );
  }

  void _handleSheetOffset() {
    if (!widget.visible ||
        !widget.dismissEnabled ||
        !_dismissArmed ||
        _dismissRequested) {
      return;
    }
    final metrics = _controller.metrics;
    final offset = _controller.value;
    if (metrics == null || offset == null || metrics.maxOffset <= 0) return;
    final visibleFraction = offset / metrics.maxOffset;
    if (visibleFraction <= 1 - AppBottomPanelTokens.dismissDragFraction) {
      _requestDismiss();
    }
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!widget.visible || !widget.dismissEnabled || _dismissRequested) return;
    _handleDragDistance += details.delta.dy;
    if (_handleDragDistance <= 0) return;
    final metrics = _controller.metrics;
    if (metrics == null || metrics.maxOffset <= 0) return;
    if (_handleDragDistance >=
        metrics.maxOffset * AppBottomPanelTokens.dismissDragFraction) {
      _requestDismiss();
    }
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!widget.visible || !widget.dismissEnabled || _dismissRequested) return;
    final velocity = details.primaryVelocity ?? 0;
    final metrics = _controller.metrics;
    final draggedFarEnough = metrics != null &&
        metrics.maxOffset > 0 &&
        _handleDragDistance >=
            metrics.maxOffset * AppBottomPanelTokens.dismissDragFraction;
    _handleDragDistance = 0;

    if (velocity >= AppBottomPanelTokens.dismissVelocity || draggedFarEnough) {
      _requestDismiss();
    }
  }

  void _requestDismiss() {
    if (!widget.visible || !widget.dismissEnabled || _dismissRequested) return;
    _dismissRequested = true;
    widget.onDismiss();
  }

  double get _progress {
    final metrics = _controller.metrics;
    final offset = _controller.value;
    if (metrics == null || offset == null || metrics.maxOffset <= 0) {
      return widget.visible
          ? AppMotion.visibleProgress
          : AppMotion.hiddenProgress;
    }
    return (offset / metrics.maxOffset)
        .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
        .toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !widget.visible,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && widget.visible && widget.dismissEnabled) {
          _requestDismiss();
        }
      },
      child: Offstage(
        offstage: !_rendered,
        child: IgnorePointer(
          ignoring: !widget.visible && _progress <= AppMotion.hiddenProgress,
          child: AppBottomSheetOutsideDismissListener(
            enabled: widget.visible && widget.dismissEnabled,
            surfaceKey: _surfaceMeasureKey,
            onDismiss: _requestDismiss,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return ColoredBox(
                      key: AppModalBottomPanel.barrierKey,
                      color: Colors.black.withValues(
                        alpha: AppBottomPanelTokens.barrierOpacity * _progress,
                      ),
                    );
                  },
                ),
                SheetViewport(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: Sheet(
                    controller: _controller,
                    initialOffset: SheetOffset(
                      widget.visible ? AppMotion.visibleProgress : 0,
                    ),
                    snapGrid: const SheetSnapGrid(
                      snaps: [SheetOffset(0), SheetOffset(1)],
                    ),
                    dragConfiguration: widget.dismissEnabled
                        ? const SheetDragConfiguration()
                        : SheetDragConfiguration.disabled,
                    child: AppBottomSheetScaffold(
                      surfaceKey: AppModalBottomPanel.surfaceKey,
                      dragHandleKey: AppModalBottomPanel.dragHandleKey,
                      surfaceMeasureKey: _surfaceMeasureKey,
                      onHandleVerticalDragUpdate: _handleDragUpdate,
                      onHandleVerticalDragEnd: _handleDragEnd,
                      child: MediaQuery.removeViewInsets(
                        context: context,
                        removeBottom: true,
                        child: widget.child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
