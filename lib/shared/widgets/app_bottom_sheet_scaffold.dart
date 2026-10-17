import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';
import 'package:smooth_sheets/smooth_sheets.dart';

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  final surfaceKey = GlobalKey();
  return Navigator.of(context).push<T>(
    _AppModalSheetRoute<T>(
      barrierDismissible: isDismissible,
      swipeDismissible: enableDrag,
      transitionDuration: AppBottomPanelTokens.motionDuration,
      transitionCurve: AppMotion.standard,
      barrierColor: Colors.black.withValues(
        alpha: AppBottomPanelTokens.barrierOpacity,
      ),
      viewportBuilder: (context, child) {
        return AppBottomSheetOutsideDismissListener(
          enabled: isDismissible,
          surfaceKey: surfaceKey,
          onDismiss: () => Navigator.of(context).maybePop(),
          child: SheetViewport(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: child,
          ),
        );
      },
      builder: (context) {
        return Sheet(
          snapGrid: const SheetSnapGrid.single(snap: SheetOffset(1)),
          dragConfiguration: enableDrag
              ? const SheetDragConfiguration()
              : SheetDragConfiguration.disabled,
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: _AppBottomSheetSurfaceMeasureScope(
              surfaceKey: surfaceKey,
              child: builder(context),
            ),
          ),
        );
      },
    ),
  );
}

class _AppModalSheetRoute<T> extends ModalSheetRoute<T> {
  _AppModalSheetRoute({
    required super.builder,
    super.viewportBuilder,
    super.barrierDismissible,
    super.barrierColor,
    super.swipeDismissible,
    super.transitionDuration,
    super.transitionCurve,
  });

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) => false;

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) => false;
}

class AppBottomSheetOutsideDismissListener extends StatelessWidget {
  const AppBottomSheetOutsideDismissListener({
    super.key,
    required this.enabled,
    required this.surfaceKey,
    required this.onDismiss,
    required this.child,
  });

  final bool enabled;
  final GlobalKey surfaceKey;
  final VoidCallback onDismiss;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        final renderObject = surfaceKey.currentContext?.findRenderObject();
        if (renderObject is! RenderBox || !renderObject.hasSize) return;
        final topLeft = renderObject.localToGlobal(Offset.zero);
        final surfaceRect = topLeft & renderObject.size;
        if (!surfaceRect.contains(event.position)) {
          onDismiss();
        }
      },
      child: child,
    );
  }
}

class AppBottomSheetScaffold extends StatelessWidget {
  const AppBottomSheetScaffold({
    super.key,
    required this.child,
    this.height,
    this.maxHeightFactor = AppBottomPanelTokens.maxHeightFactor,
    this.surfaceKey,
    this.dragHandleKey,
    this.showDragHandle = true,
    this.includeBottomSafeArea = true,
    this.onHandleVerticalDragUpdate,
    this.onHandleVerticalDragEnd,
    this.surfaceMeasureKey,
    this.backgroundColor,
  });

  static const heightMotionKey = Key('app-bottom-sheet-height-motion');

  final Widget child;
  final double? height;
  final double maxHeightFactor;
  final Key? surfaceKey;
  final Key? dragHandleKey;
  final bool showDragHandle;
  final bool includeBottomSafeArea;
  final GestureDragUpdateCallback? onHandleVerticalDragUpdate;
  final GestureDragEndCallback? onHandleVerticalDragEnd;
  final GlobalKey? surfaceMeasureKey;

  /// Overrides the panel color (defaults to `surfaceRaised`), e.g. the iOS
  /// grouped background for sheets that hold inset-grouped cards.
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final panelColor = backgroundColor ?? AppColors.of(context).surfaceRaised;
    final bottomPadding = includeBottomSafeArea
        ? MediaQuery.viewPaddingOf(context).bottom + AppSpacing.lg
        : AppSpacing.lg;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = (constraints.maxHeight * maxHeightFactor)
            .clamp(0.0, constraints.maxHeight)
            .toDouble();
        return Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Material(
              color: Colors.transparent,
              child: _BottomSheetSurface(
                surfaceKey: surfaceKey,
                height: height,
                bottomPadding: bottomPadding,
                panelColor: panelColor,
                surfaceMeasureKey: surfaceMeasureKey ??
                    _AppBottomSheetSurfaceMeasureScope.maybeOf(context),
                showDragHandle: showDragHandle,
                dragHandleKey: dragHandleKey,
                onHandleVerticalDragUpdate: onHandleVerticalDragUpdate,
                onHandleVerticalDragEnd: onHandleVerticalDragEnd,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BottomSheetSurface extends StatelessWidget {
  const _BottomSheetSurface({
    required this.surfaceKey,
    required this.height,
    required this.bottomPadding,
    required this.panelColor,
    required this.surfaceMeasureKey,
    required this.showDragHandle,
    required this.dragHandleKey,
    required this.onHandleVerticalDragUpdate,
    required this.onHandleVerticalDragEnd,
    required this.child,
  });

  final Key? surfaceKey;
  final double? height;
  final double bottomPadding;
  final Color panelColor;
  final GlobalKey? surfaceMeasureKey;
  final bool showDragHandle;
  final Key? dragHandleKey;
  final GestureDragUpdateCallback? onHandleVerticalDragUpdate;
  final GestureDragEndCallback? onHandleVerticalDragEnd;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (height == null || AppMotion.systemReduced(context)) {
      return _buildContainer(height);
    }

    return SingleMotionBuilder(
      key: AppBottomSheetScaffold.heightMotionKey,
      motion: AppMotion.bottomSheetResizeMotion(context),
      value: height!,
      builder: (context, animatedHeight, child) {
        return _buildContainer(animatedHeight);
      },
    );
  }

  Widget _buildContainer(double? currentHeight) {
    final container = Container(
      key: surfaceKey,
      width: double.infinity,
      height: currentHeight,
      padding: EdgeInsets.fromLTRB(
        AppSpacing.cardPadding,
        AppSpacing.sm,
        AppSpacing.cardPadding,
        bottomPadding,
      ),
      decoration: ShapeDecoration(
        color: panelColor,
        shape: AppShapes.smoothRectOnly(
          topLeft: AppRadius.sheet,
          topRight: AppRadius.sheet,
        ),
      ),
      child: _BottomSheetColumn(
        hasFixedHeight: currentHeight != null,
        dragHandle: showDragHandle
            ? _AppBottomSheetDragHandle(
                key: dragHandleKey,
                onVerticalDragUpdate: onHandleVerticalDragUpdate,
                onVerticalDragEnd: onHandleVerticalDragEnd,
              )
            : null,
        child: child,
      ),
    );
    final measureKey = surfaceMeasureKey;
    if (measureKey == null) return container;
    return KeyedSubtree(key: measureKey, child: container);
  }
}

class _AppBottomSheetSurfaceMeasureScope extends InheritedWidget {
  const _AppBottomSheetSurfaceMeasureScope({
    required this.surfaceKey,
    required super.child,
  });

  final GlobalKey surfaceKey;

  static GlobalKey? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<
            _AppBottomSheetSurfaceMeasureScope>()
        ?.surfaceKey;
  }

  @override
  bool updateShouldNotify(_AppBottomSheetSurfaceMeasureScope oldWidget) {
    return surfaceKey != oldWidget.surfaceKey;
  }
}

class _BottomSheetColumn extends StatelessWidget {
  const _BottomSheetColumn({
    required this.hasFixedHeight,
    required this.dragHandle,
    required this.child,
  });

  final bool hasFixedHeight;
  final Widget? dragHandle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (hasFixedHeight) {
      return Column(
        children: [
          if (dragHandle case final handle?) handle,
          Expanded(child: child),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dragHandle case final handle?) handle,
        Flexible(child: child),
      ],
    );
  }
}

class _AppBottomSheetDragHandle extends StatelessWidget {
  const _AppBottomSheetDragHandle({
    super.key,
    this.onVerticalDragUpdate,
    this.onVerticalDragEnd,
  });

  final GestureDragUpdateCallback? onVerticalDragUpdate;
  final GestureDragEndCallback? onVerticalDragEnd;

  @override
  Widget build(BuildContext context) {
    final handleColor = AppColors.of(context).border;
    final handle = Semantics(
      label: '下滑关闭面板',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Container(
          width: AppBottomPanelTokens.dragHandleWidth,
          height: AppBottomPanelTokens.dragHandleHeight,
          decoration: BoxDecoration(
            color: handleColor,
            borderRadius: AppShapes.smoothBorderRadius(
              AppBottomPanelTokens.dragHandleHeight / 2,
            ),
          ),
        ),
      ),
    );

    if (onVerticalDragUpdate == null && onVerticalDragEnd == null) {
      return handle;
    }
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragUpdate: onVerticalDragUpdate,
      onVerticalDragEnd: onVerticalDragEnd,
      child: handle,
    );
  }
}
