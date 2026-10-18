import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_menu_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_context_menu.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:motor/motor.dart';

/// Opens [items] as a menu that grows out of the tapped button: the button's
/// surface expands into the panel (corner radius, size and fill all morph),
/// while the page behind dims and softly blurs. Closing runs it in reverse.
///
/// Resolves to the chosen item's value once the menu has closed, or null when
/// it was dismissed.
Future<T?> showAppMorphMenu<T>({
  required BuildContext context,
  required Rect sourceRect,
  required IconData icon,
  required List<AppContextMenuItem<T>> items,
  AppContextMenuPlacement placement = AppContextMenuPlacement.below,
  Color? sourceColor,
  double sourceInset = 0,
  bool? requestFocus,
}) {
  HapticFeedback.selectionClick();
  return Navigator.of(context, rootNavigator: true).push<T>(
    _MorphMenuRoute<T>(
      sourceRect: sourceRect.deflate(sourceInset),
      icon: icon,
      items: items,
      placement: placement,
      sourceColor: sourceColor ?? AppColors.of(context).surfaceRaised,
      requestFocus: requestFocus,
    ),
  );
}

class _MorphMenuRoute<T> extends PopupRoute<T> {
  _MorphMenuRoute({
    required this.sourceRect,
    required this.icon,
    required this.items,
    required this.placement,
    required this.sourceColor,
    super.requestFocus,
  });

  final Rect sourceRect;
  final IconData icon;
  final List<AppContextMenuItem<T>> items;
  final AppContextMenuPlacement placement;
  final Color sourceColor;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  String? get barrierLabel => null;

  // The page drives its own spring; the route itself never animates.
  @override
  Duration get transitionDuration => Duration.zero;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return _MorphMenuPage<T>(route: this);
  }
}

class _MorphMenuPage<T> extends StatefulWidget {
  const _MorphMenuPage({required this.route});

  final _MorphMenuRoute<T> route;

  @override
  State<_MorphMenuPage<T>> createState() => _MorphMenuPageState<T>();
}

class _MorphMenuPageState<T> extends State<_MorphMenuPage<T>> {
  static const double _maxBlurSigma = 5;

  bool _open = true;
  bool _popped = false;
  T? _result;

  void _close([T? result]) {
    if (!_open) return;
    _result = result;
    if (AppMotion.reduced(context)) {
      _open = false;
      _pop();
      return;
    }
    setState(() => _open = false);
  }

  void _pop() {
    if (_popped || !mounted) return;
    _popped = true;
    widget.route.navigator?.removeRoute(widget.route, _result);
  }

  void _handleStatus(AnimationStatus status) {
    if (_open) return;
    if (status == AnimationStatus.completed ||
        status == AnimationStatus.dismissed) {
      _pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    final geometry = _MorphGeometry.resolve(
      source: route.sourceRect,
      screen: media.size,
      topInset: media.padding.top,
      itemCount: route.items.where((item) => !item.isSeparator).length,
      separatorCount: route.items.where((item) => item.isSeparator).length,
      placement: route.placement,
    );
    final rows = RepaintBoundary(
      child: AppMenuRows<T>(
        items: route.items,
        onSelected: (item) => _close(item.value),
      ),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: SingleMotionBuilder(
        motion: _open
            ? AppMotion.morphMenuMotion(context)
            : AppMotion.morphMenuCloseMotion(context),
        from: AppMotion.hiddenProgress,
        value: _open ? AppMotion.visibleProgress : AppMotion.hiddenProgress,
        onAnimationStatusChanged: _handleStatus,
        builder: (context, progress, child) {
          final clamped = progress.clamp(0.0, 1.0);
          final radius = ui.lerpDouble(
            geometry.source.shortestSide / 2,
            AppMenuTokens.panelRadius,
            clamped,
          )!;
          final surfaceRect = Rect.lerp(
            geometry.source,
            geometry.menu,
            progress,
          )!;
          final rowsOpacity = ((clamped - 0.3) / 0.5).clamp(0.0, 1.0);
          final iconOpacity = (1 - clamped * 3.5).clamp(0.0, 1.0);
          final blurSigma = _maxBlurSigma * clamped;
          // Fade the surface in and out at the button so the hand-off to the
          // real button has no visible seam, and free the route as soon as
          // the menu is back on it instead of waiting for the spring tail.
          final surfaceOpacity =
              (clamped / (AppMotion.morphMenuHandoffProgress * 3))
                  .clamp(0.0, 1.0);
          if (!_open && progress <= AppMotion.morphMenuHandoffProgress) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _pop());
          }
          return Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                Positioned.fill(
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (_) => _close(),
                    child: ColoredBox(
                      color: Colors.black.withValues(
                        alpha: (isDark ? 0.32 : 0.16) * clamped,
                      ),
                      child: blurSigma < 0.1
                          ? null
                          : BackdropFilter(
                              filter: ui.ImageFilter.blur(
                                sigmaX: blurSigma,
                                sigmaY: blurSigma,
                              ),
                              child: const SizedBox.expand(),
                            ),
                    ),
                  ),
                ),
                Positioned.fromRect(
                  rect: surfaceRect,
                  child: AppMotionOpacityValue(
                    value: surfaceOpacity,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: AppShapes.smoothRect(radius),
                        shadows: [
                          for (final shadow in AppShadows.surfaceCard(isDark))
                            BoxShadow(
                              color: shadow.color.withValues(
                                alpha: shadow.color.a * clamped,
                              ),
                              blurRadius: shadow.blurRadius,
                              spreadRadius: shadow.spreadRadius,
                              offset: shadow.offset,
                            ),
                        ],
                      ),
                      child: ClipSmoothRect(
                        radius: AppShapes.smoothBorderRadius(radius),
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: Color.lerp(
                              route.sourceColor,
                              colors.surfaceRaised,
                              clamped,
                            ),
                            shape: AppShapes.smoothRect(
                              radius,
                              side: BorderSide(
                                color: colors.borderSubtle.withValues(
                                  alpha: colors.borderSubtle.a * clamped,
                                ),
                              ),
                            ),
                          ),
                          child: Stack(
                            clipBehavior: Clip.hardEdge,
                            children: [
                              Positioned.fill(
                                child: OverflowBox(
                                  alignment: geometry.cornerAlignment,
                                  minWidth: geometry.menu.width,
                                  maxWidth: geometry.menu.width,
                                  minHeight: geometry.menu.height,
                                  maxHeight: geometry.menu.height,
                                  child: AppMotionOpacityValue(
                                    value: rowsOpacity,
                                    child: IgnorePointer(
                                      ignoring: !_open || rowsOpacity < 0.6,
                                      child: child,
                                    ),
                                  ),
                                ),
                              ),
                              if (iconOpacity > 0)
                                Positioned.fill(
                                  child: Align(
                                    alignment: geometry.cornerAlignment,
                                    child: SizedBox.fromSize(
                                      size: geometry.source.size,
                                      child: AppMotionOpacityValue(
                                        value: iconOpacity,
                                        child: Center(
                                          child: Icon(
                                            route.icon,
                                            size: AppIconTokens.smPlus,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        child: rows,
      ),
    );
  }
}

/// Where the menu panel ends up and which corner of it the button sits in.
class _MorphGeometry {
  const _MorphGeometry({
    required this.source,
    required this.menu,
    required this.cornerAlignment,
  });

  final Rect source;
  final Rect menu;
  final Alignment cornerAlignment;

  static _MorphGeometry resolve({
    required Rect source,
    required Size screen,
    required double topInset,
    required int itemCount,
    required int separatorCount,
    required AppContextMenuPlacement placement,
  }) {
    const margin = AppSpacing.sm;
    final width = math.min(
      AppMenuTokens.mobilePanelWidth,
      math.max(0.0, screen.width - margin * 2),
    );
    final height = AppMenuTokens.panelPadding * 2 +
        itemCount * AppMenuTokens.rowHeight +
        separatorCount * kMinInteractiveDimension / 2;

    final alignRight = source.center.dx > screen.width / 2;
    final left = (alignRight ? source.right - width : source.left)
        .clamp(margin, math.max(margin, screen.width - margin - width))
        .toDouble();

    var growUp = placement == AppContextMenuPlacement.above;
    var top = growUp ? source.bottom - height : source.top;
    final minTop = topInset + margin;
    final maxTop = screen.height - margin - height;
    if (top < minTop) {
      growUp = false;
      top = source.top;
    } else if (top > maxTop) {
      growUp = true;
      top = source.bottom - height;
    }
    top = top.clamp(minTop, math.max(minTop, maxTop)).toDouble();

    return _MorphGeometry(
      source: source,
      menu: Rect.fromLTWH(left, top, width, height),
      cornerAlignment: Alignment(alignRight ? 1 : -1, growUp ? 1 : -1),
    );
  }
}
