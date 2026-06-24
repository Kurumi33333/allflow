import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:flutter/material.dart';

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
    final selected = await showMenu<T>(
      context: context,
      position: _menuPosition(context),
      requestFocus: requestFocus,
      items: [
        for (final item in items)
          PopupMenuItem<T>(
            value: item.value,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item.icon != null) ...[
                  Icon(item.icon, size: AppIconTokens.smPlus),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(item.label),
              ],
            ),
          ),
      ],
    );
    if (selected != null) {
      onSelected(selected);
    }
  }

  RelativeRect _menuPosition(BuildContext context) {
    final button = context.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final topLeft = button.localToGlobal(Offset.zero, ancestor: overlay);
    final bottomRight = button.localToGlobal(
      button.size.bottomRight(Offset.zero),
      ancestor: overlay,
    );
    final menuPadding = PopupMenuTheme.of(context)
            .menuPadding
            ?.resolve(Directionality.of(context)) ??
        const EdgeInsets.symmetric(vertical: AppSpacing.sm);
    final menuHeight =
        menuPadding.vertical + items.length * kMinInteractiveDimension;
    final menuTop = placement == AppHeaderRoundMenuPlacement.above
        ? topLeft.dy - AppSpacing.sm - menuHeight
        : bottomRight.dy + AppSpacing.sm;
    return RelativeRect.fromLTRB(
      topLeft.dx,
      menuTop,
      overlay.size.width - bottomRight.dx,
      overlay.size.height - topLeft.dy,
    );
  }
}
