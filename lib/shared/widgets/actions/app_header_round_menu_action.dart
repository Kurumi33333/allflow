import 'dart:math' as math;

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_menu_tokens.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

enum AppHeaderRoundMenuPlacement { below, above }

class AppHeaderRoundMenuActionItem<T> {
  const AppHeaderRoundMenuActionItem({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

class AppHeaderRoundMenuAction<T> extends StatelessWidget {
  const AppHeaderRoundMenuAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.items,
    required this.onSelected,
    this.semanticLabel,
    this.requestFocus,
    this.placement = AppHeaderRoundMenuPlacement.below,
  });

  final IconData icon;
  final String tooltip;
  final String? semanticLabel;
  final bool? requestFocus;
  final AppHeaderRoundMenuPlacement placement;
  final List<AppHeaderRoundMenuActionItem<T>> items;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (buttonContext) => AppHeaderRoundIconAction(
        icon: icon,
        tooltip: tooltip,
        semanticLabel: semanticLabel ?? tooltip,
        onPressed: () {
          _showMenu(buttonContext);
        },
      ),
    );
  }

  Future<void> _showMenu(BuildContext context) async {
    final anchor = _menuAnchor(context);
    final selected = await showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '关闭菜单',
      barrierColor: Colors.transparent,
      requestFocus: requestFocus == true,
      transitionDuration: AppMotion.fast,
      pageBuilder: (context, animation, secondaryAnimation) => Focus(
        autofocus: requestFocus == true,
        child: _AppHeaderMenuPanel<T>(
          items: items,
        ),
      ),
      transitionBuilder: (context, animation, secondaryAnimation, child) =>
          _AppHeaderMenuPositionedTransition(
        anchor: anchor,
        placement: placement,
        itemCount: items.length,
        animation: animation,
        child: child,
      ),
    );
    if (selected != null) {
      onSelected(selected);
    }
  }

  Rect _menuAnchor(BuildContext context) {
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

class _AppHeaderMenuPositionedTransition extends StatelessWidget {
  const _AppHeaderMenuPositionedTransition({
    required this.anchor,
    required this.placement,
    required this.itemCount,
    required this.animation,
    required this.child,
  });

  final Rect anchor;
  final AppHeaderRoundMenuPlacement placement;
  final int itemCount;
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final panelWidth = math.min(
          AppMenuTokens.panelWidth,
          constraints.maxWidth - AppSpacing.pageHorizontal * 2,
        );
        final panelHeight = AppMenuTokens.panelPadding * 2 +
            itemCount * AppMenuTokens.rowHeight;
        final left = (anchor.right - panelWidth).clamp(
          AppSpacing.pageHorizontal,
          constraints.maxWidth - AppSpacing.pageHorizontal - panelWidth,
        );
        final preferredTop = placement == AppHeaderRoundMenuPlacement.above
            ? anchor.top - AppMenuTokens.panelOffset - panelHeight
            : anchor.bottom + AppMenuTokens.panelOffset;
        final top = preferredTop.clamp(
          AppSpacing.pageTop,
          constraints.maxHeight - AppSpacing.pageBottom - panelHeight,
        );

        return Stack(
          children: [
            Positioned(
              left: left.toDouble(),
              top: top.toDouble(),
              width: panelWidth.toDouble(),
              child: _AppHeaderMenuTransition(
                routeProgress: animation.value,
                placement: placement,
                child: child,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AppHeaderMenuTransition extends StatefulWidget {
  const _AppHeaderMenuTransition({
    required this.routeProgress,
    required this.placement,
    required this.child,
  });

  final double routeProgress;
  final AppHeaderRoundMenuPlacement placement;
  final Widget child;

  @override
  State<_AppHeaderMenuTransition> createState() =>
      _AppHeaderMenuTransitionState();
}

class _AppHeaderMenuTransitionState extends State<_AppHeaderMenuTransition> {
  var _entered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _entered = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final alignment = widget.placement == AppHeaderRoundMenuPlacement.above
        ? Alignment.bottomRight
        : Alignment.topRight;
    if (!_entered) {
      return Transform.scale(
        alignment: alignment,
        scale: AppMenuTokens.anchorScale,
        child: widget.child,
      );
    }
    final routeProgress = widget.routeProgress
        .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
        .toDouble();
    return SingleMotionBuilder(
      motion: AppMotion.menuAnchorMotion(context),
      from: AppMotion.hiddenProgress,
      value: routeProgress,
      child: widget.child,
      builder: (context, value, child) {
        final progress = value
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        final scale = AppMenuTokens.anchorScale +
            (AppMotion.restScale - AppMenuTokens.anchorScale) * progress;
        return Transform.scale(
          alignment: alignment,
          scale: scale,
          child: child,
        );
      },
    );
  }
}

class _AppHeaderMenuPanel<T> extends StatelessWidget {
  const _AppHeaderMenuPanel({
    required this.items,
  });

  final List<AppHeaderRoundMenuActionItem<T>> items;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      borderRadius: AppMenuTokens.panelRadius,
      padding: const EdgeInsets.symmetric(
        vertical: AppMenuTokens.panelPadding,
      ),
      backgroundColor: isDark ? AppColors.darkSurfaceRaised : AppColors.card,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items) _AppHeaderMenuItem<T>(item: item),
        ],
      ),
    );
  }
}

class _AppHeaderMenuItem<T> extends StatelessWidget {
  const _AppHeaderMenuItem({required this.item});

  final AppHeaderRoundMenuActionItem<T> item;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final contentColor =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    return AppPressableSurface(
      onPressed: () => Navigator.of(context).pop(item.value),
      padding: const EdgeInsets.symmetric(
        horizontal: AppMenuTokens.rowHorizontalPadding,
      ),
      constraints: const BoxConstraints.tightFor(
        height: AppMenuTokens.rowHeight,
      ),
      child: Row(
        children: [
          if (item.icon != null) ...[
            Icon(
              item.icon,
              size: AppIconTokens.smPlus,
              color: contentColor,
            ),
            const SizedBox(width: AppMenuTokens.iconTextGap),
          ],
          Expanded(
            child: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium.copyWith(color: contentColor),
            ),
          ),
        ],
      ),
    );
  }
}
