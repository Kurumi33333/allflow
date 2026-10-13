import 'dart:math' as math;
import 'dart:ui' as ui show ImageFilter;

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_menu_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';

enum AppContextMenuPlacement { below, above }

class AppContextMenuItem<T> {
  const AppContextMenuItem({
    required this.label,
    this.value,
    this.icon,
    this.onPressed,
    this.disabled = false,
    this.destructive = false,
  }) : isSeparator = false;

  const AppContextMenuItem.separator()
      : label = '',
        value = null,
        icon = null,
        onPressed = null,
        disabled = false,
        destructive = false,
        isSeparator = true;

  final String label;
  final T? value;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool disabled;
  final bool destructive;
  final bool isSeparator;
}

class AppContextMenuAction<T> extends StatelessWidget {
  const AppContextMenuAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.items,
    required this.onSelected,
    this.semanticLabel,
    this.requestFocus,
    this.placement = AppContextMenuPlacement.below,
  });

  final IconData icon;
  final String tooltip;
  final String? semanticLabel;
  final bool? requestFocus;
  final AppContextMenuPlacement placement;
  final List<AppContextMenuItem<T>> items;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (buttonContext) {
        final trigger = AppHeaderRoundIconAction(
          icon: icon,
          tooltip: tooltip,
          semanticLabel: semanticLabel ?? tooltip,
          onPressed: () => _showTapMenu(buttonContext),
        );

        return trigger;
      },
    );
  }

  Future<void> _showTapMenu(BuildContext context) async {
    final anchor = _anchorRect(context);
    final selected = await showMenu<T>(
      context: context,
      requestFocus: requestFocus,
      position: _menuPosition(context, anchor),
      items: [
        for (final item in items)
          if (item.isSeparator)
            const PopupMenuDivider()
          else
            PopupMenuItem<T>(
              value: item.disabled ? null : item.value,
              enabled: !item.disabled && item.value != null,
              child: _AppContextMenuFallbackItem(item: item),
            ),
      ],
    );
    if (selected != null) {
      onSelected(selected);
    }
  }

  RelativeRect _menuPosition(BuildContext context, Rect anchor) {
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final overlaySize = overlay.size;
    final actionCount = items.where((item) => !item.isSeparator).length;
    final separatorCount = items.length - actionCount;
    final menuHeight = AppMenuTokens.panelPadding * 2 +
        actionCount * AppMenuTokens.rowHeight +
        separatorCount * kMinInteractiveDimension / 2;
    final top = placement == AppContextMenuPlacement.above
        ? (anchor.top - menuHeight).clamp(0.0, overlaySize.height)
        : anchor.bottom;
    final bottomAnchor = placement == AppContextMenuPlacement.above
        ? anchor.top
        : anchor.bottom + menuHeight;
    final bottom =
        (overlaySize.height - bottomAnchor).clamp(0.0, overlaySize.height);
    return RelativeRect.fromLTRB(
      anchor.left,
      top,
      overlaySize.width - anchor.right,
      bottom,
    );
  }

  Rect _anchorRect(BuildContext context) {
    final button = context.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final topLeft = button.localToGlobal(Offset.zero, ancestor: overlay);
    final bottomRight = button.localToGlobal(
      button.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );
    return Rect.fromPoints(topLeft, bottomRight);
  }
}

class AppContextMenuRegion<T> extends StatefulWidget {
  static const sourceOpacityKey = ValueKey('app-context-menu-source-opacity');
  static const mobileOverlayKey = ValueKey('app-context-menu-mobile-overlay');
  static const mobilePreviewKey = ValueKey('app-context-menu-mobile-preview');
  static const mobilePreviewScaleKey =
      ValueKey('app-context-menu-mobile-preview-scale');
  static const mobileMenuKey = ValueKey('app-context-menu-mobile-menu');

  const AppContextMenuRegion({
    super.key,
    required this.items,
    required this.child,
    this.enabled = true,
    this.liftRadius,
  });

  final List<AppContextMenuItem<T>> items;
  final Widget child;
  final bool enabled;
  final double? liftRadius;

  @override
  State<AppContextMenuRegion<T>> createState() =>
      _AppContextMenuRegionState<T>();
}

class _AppContextMenuRegionState<T> extends State<AppContextMenuRegion<T>> {
  final GlobalKey _captureKey = GlobalKey();
  bool _menuVisible = false;
  OverlayEntry? _mobileOverlayEntry;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled ||
        widget.items.where((item) => !item.isSeparator).isEmpty) {
      return widget.child;
    }

    final source = Opacity(
      key: AppContextMenuRegion.sourceOpacityKey,
      opacity: _menuVisible ? 0 : 1,
      child: KeyedSubtree(
        key: _captureKey,
        child: widget.child,
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPressStart: (_) => _showContextMenu(),
      onSecondaryTapDown: (_) => _showContextMenu(),
      child: source,
    );
  }

  @override
  void dispose() {
    _removeMobileOverlay();
    super.dispose();
  }

  void _showContextMenu() {
    if (_mobileOverlayEntry != null) return;

    final overlay = Overlay.of(context, rootOverlay: true);
    final overlayBox = overlay.context.findRenderObject();
    final sourceBox = _captureKey.currentContext?.findRenderObject();
    if (overlayBox is! RenderBox || sourceBox is! RenderBox) {
      return;
    }

    final sourceRect = MatrixUtils.transformRect(
      sourceBox.getTransformTo(overlayBox),
      Offset.zero & sourceBox.size,
    );
    if (!mounted) {
      return;
    }

    setState(() => _menuVisible = true);

    _mobileOverlayEntry = OverlayEntry(
      builder: (overlayContext) => Positioned.fill(
        child: _AppMobileContextMenuOverlay<T>(
          key: AppContextMenuRegion.mobileOverlayKey,
          sourceRect: sourceRect,
          previewChild: widget.child,
          previewRadius: widget.liftRadius ?? AppMenuTokens.panelRadius,
          items: widget.items,
          onHidden: _handleMobileOverlayHidden,
        ),
      ),
    );
    overlay.insert(_mobileOverlayEntry!);
  }

  void _handleMobileOverlayHidden() {
    _removeMobileOverlay();
    if (mounted) setState(() => _menuVisible = false);
  }

  void _removeMobileOverlay() {
    _mobileOverlayEntry?.remove();
    _mobileOverlayEntry = null;
  }
}

class _AppMobileContextMenuOverlay<T> extends StatefulWidget {
  const _AppMobileContextMenuOverlay({
    super.key,
    required this.sourceRect,
    required this.previewChild,
    required this.previewRadius,
    required this.items,
    required this.onHidden,
  });

  final Rect sourceRect;
  final Widget previewChild;
  final double previewRadius;
  final List<AppContextMenuItem<T>> items;
  final VoidCallback onHidden;

  @override
  State<_AppMobileContextMenuOverlay<T>> createState() =>
      _AppMobileContextMenuOverlayState<T>();
}

class _AppMobileContextMenuOverlayState<T>
    extends State<_AppMobileContextMenuOverlay<T>>
    with TickerProviderStateMixin {
  late final AnimationController _visibilityController;
  late final AnimationController _liftController;
  bool _closing = false;
  bool _hiddenNotified = false;

  @override
  void initState() {
    super.initState();
    _visibilityController = AnimationController(
      vsync: this,
      duration: AppMotion.fast,
      reverseDuration: AppMotion.fast,
    );
    _liftController = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
    );
    _visibilityController.forward();
    _liftController.forward();
  }

  @override
  void dispose() {
    _visibilityController.dispose();
    _liftController.dispose();
    super.dispose();
  }

  void _notifyHidden() {
    if (_hiddenNotified) return;
    _hiddenNotified = true;
    widget.onHidden();
  }

  void _hide() {
    if (_closing) return;
    setState(() => _closing = true);
    _liftController.stop();
    _notifyHidden();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_visibilityController, _liftController]),
      builder: (context, child) {
        final visibility = _visibilityController.value;
        final liftWave = math.sin(_liftController.value * math.pi);
        final previewScale = _closing
            ? AppMotion.restScale
            : AppMotion.restScale +
                (AppMotion.pressScale - AppMotion.restScale) * liftWave;
        final menuScale = AppMenuTokens.anchorScale +
            (AppMotion.restScale - AppMenuTokens.anchorScale) * visibility;

        return Material(
          type: MaterialType.transparency,
          child: Stack(
            children: [
              Positioned.fill(
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) => _hide(),
                  child: Opacity(
                    opacity: visibility,
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(
                        sigmaX: AppMotion.titleBlurSigma,
                        sigmaY: AppMotion.titleBlurSigma,
                      ),
                      child: const ColoredBox(color: Colors.black38),
                    ),
                  ),
                ),
              ),
              _buildPreview(context, previewScale, visibility),
              _buildMenu(context, menuScale, visibility),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPreview(
    BuildContext context,
    double scale,
    double opacity,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Positioned.fromRect(
      rect: widget.sourceRect,
      child: IgnorePointer(
        child: Transform.scale(
          key: AppContextMenuRegion.mobilePreviewScaleKey,
          alignment: Alignment.center,
          scale: scale,
          child: Opacity(
            opacity: opacity,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: isDark
                    ? AppColors.darkTaskCardSurface
                    : AppColors.surfaceRaised,
                shape: AppShapes.smoothRect(widget.previewRadius),
                shadows: AppShadows.surfaceCard(isDark),
              ),
              child: ClipSmoothRect(
                key: AppContextMenuRegion.mobilePreviewKey,
                radius: AppShapes.smoothBorderRadius(widget.previewRadius),
                child: widget.previewChild,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenu(
    BuildContext context,
    double scale,
    double opacity,
  ) {
    final menuRect = _menuRect(MediaQuery.sizeOf(context));
    return Positioned.fromRect(
      rect: menuRect,
      child: Transform.scale(
        alignment: Alignment.topLeft,
        scale: scale,
        child: Opacity(
          opacity: opacity,
          child: _AppMobileContextMenuPanel<T>(
            key: AppContextMenuRegion.mobileMenuKey,
            items: widget.items,
            onSelected: (item) {
              item.onPressed?.call();
              _hide();
            },
          ),
        ),
      ),
    );
  }

  Rect _menuRect(Size overlaySize) {
    final menuHeight = _menuHeight();
    final maxWidth = math.max(
      AppSpacing.none,
      overlaySize.width - AppSpacing.sm * 2,
    );
    final menuWidth = math.min(AppMenuTokens.mobilePanelWidth, maxWidth);
    final maxLeft = math.max(
      AppSpacing.sm,
      overlaySize.width - AppSpacing.sm - menuWidth,
    );
    final left =
        widget.sourceRect.left.clamp(AppSpacing.sm, maxLeft).toDouble();
    final belowTop = widget.sourceRect.bottom + AppMenuTokens.panelOffset;
    final aboveTop =
        widget.sourceRect.top - AppMenuTokens.panelOffset - menuHeight;
    final maxTop = math.max(
      AppSpacing.sm,
      overlaySize.height - AppSpacing.sm - menuHeight,
    );
    final fitsBelow =
        belowTop + menuHeight <= overlaySize.height - AppSpacing.sm;
    final preferredTop = fitsBelow ? belowTop : aboveTop;
    final top = preferredTop.clamp(AppSpacing.sm, maxTop).toDouble();
    return Rect.fromLTWH(left, top, menuWidth, menuHeight);
  }

  double _menuHeight() {
    final actionCount = widget.items.where((item) => !item.isSeparator).length;
    final separatorCount = widget.items.length - actionCount;
    return AppMenuTokens.panelPadding * 2 +
        actionCount * AppMenuTokens.rowHeight +
        separatorCount * kMinInteractiveDimension / 2;
  }
}

class _AppMobileContextMenuPanel<T> extends StatelessWidget {
  const _AppMobileContextMenuPanel({
    super.key,
    required this.items,
    required this.onSelected,
  });

  final List<AppContextMenuItem<T>> items;
  final ValueChanged<AppContextMenuItem<T>> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: AppShapes.smoothRect(AppMenuTokens.panelRadius),
        shadows: AppShadows.surfaceCard(isDark),
      ),
      child: ClipSmoothRect(
        radius: AppShapes.smoothBorderRadius(AppMenuTokens.panelRadius),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: colors.surfaceRaised,
            shape: AppShapes.smoothRect(
              AppMenuTokens.panelRadius,
              side: BorderSide(color: colors.borderSubtle),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppMenuTokens.panelPadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in items)
                  if (item.isSeparator)
                    Divider(
                      height: kMinInteractiveDimension / 2,
                      thickness: AppSpacing.micro / 2,
                      color: colors.borderSubtle,
                    )
                  else
                    _AppMobileContextMenuItem<T>(
                      item: item,
                      onSelected: onSelected,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppMobileContextMenuItem<T> extends StatelessWidget {
  const _AppMobileContextMenuItem({
    required this.item,
    required this.onSelected,
  });

  final AppContextMenuItem<T> item;
  final ValueChanged<AppContextMenuItem<T>> onSelected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = item.disabled
        ? (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
        : item.destructive
            ? AppColors.error
            : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);

    return AppPressableSurface(
      onPressed: item.disabled || item.onPressed == null
          ? null
          : () => onSelected(item),
      pressFeedback: AppPressFeedback.none,
      constraints: const BoxConstraints(minHeight: AppMenuTokens.rowHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppMenuTokens.rowHorizontalPadding,
      ),
      child: Row(
        children: [
          if (item.icon != null) ...[
            Icon(
              item.icon,
              size: AppIconTokens.smPlus,
              color: textColor,
            ),
            const SizedBox(width: AppMenuTokens.iconTextGap),
          ],
          Expanded(
            child: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium.copyWith(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _AppContextMenuFallbackItem<T> extends StatelessWidget {
  const _AppContextMenuFallbackItem({required this.item});

  final AppContextMenuItem<T> item;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = item.disabled
        ? (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
        : item.destructive
            ? AppColors.error
            : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);

    return Row(
      children: [
        if (item.icon != null) ...[
          Icon(
            item.icon,
            size: AppIconTokens.smPlus,
            color: textColor,
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.bodyMedium.copyWith(color: textColor),
          ),
        ),
      ],
    );
  }
}
