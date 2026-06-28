import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useSafeArea: false,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(
      alpha: AppBottomPanelTokens.barrierOpacity,
    ),
    constraints: const BoxConstraints(maxWidth: double.infinity),
    builder: (context) {
      final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
      return AnimatedPadding(
        duration: AppBottomPanelTokens.motionDuration,
        curve: AppMotion.standard,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: builder(context),
        ),
      );
    },
  );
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
  });

  final Widget child;
  final double? height;
  final double maxHeightFactor;
  final Key? surfaceKey;
  final Key? dragHandleKey;
  final bool showDragHandle;
  final bool includeBottomSafeArea;
  final GestureDragUpdateCallback? onHandleVerticalDragUpdate;
  final GestureDragEndCallback? onHandleVerticalDragEnd;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final panelColor =
        isDark ? AppColors.darkSurfaceRaised : AppColors.surfaceRaised;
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
              child: Container(
                key: surfaceKey,
                width: double.infinity,
                height: height,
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
                  hasFixedHeight: height != null,
                  dragHandle: showDragHandle
                      ? _AppBottomSheetDragHandle(
                          key: dragHandleKey,
                          onVerticalDragUpdate: onHandleVerticalDragUpdate,
                          onVerticalDragEnd: onHandleVerticalDragEnd,
                        )
                      : null,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final handleColor = isDark ? AppColors.darkBorder : AppColors.border;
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
