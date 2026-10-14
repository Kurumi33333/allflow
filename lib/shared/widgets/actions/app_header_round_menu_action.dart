import 'package:allflow/shared/widgets/actions/app_context_menu.dart';
import 'package:flutter/material.dart';

enum AppHeaderRoundMenuPlacement { below, above }

class AppHeaderRoundMenuActionItem<T> extends AppContextMenuItem<T> {
  const AppHeaderRoundMenuActionItem({
    required T super.value,
    required super.label,
    super.icon,
    super.disabled,
    super.destructive,
  });

  const AppHeaderRoundMenuActionItem.separator() : super.separator();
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
    this.triggerBuilder,
  });

  final IconData icon;
  final String tooltip;
  final String? semanticLabel;
  final bool? requestFocus;
  final AppHeaderRoundMenuPlacement placement;
  final Widget Function(BuildContext context, VoidCallback onPressed)?
      triggerBuilder;
  final List<AppHeaderRoundMenuActionItem<T>> items;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return AppContextMenuAction<T>(
      icon: icon,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
      requestFocus: requestFocus,
      triggerBuilder: triggerBuilder,
      placement: switch (placement) {
        AppHeaderRoundMenuPlacement.below => AppContextMenuPlacement.below,
        AppHeaderRoundMenuPlacement.above => AppContextMenuPlacement.above,
      },
      items: items,
      onSelected: onSelected,
    );
  }
}
