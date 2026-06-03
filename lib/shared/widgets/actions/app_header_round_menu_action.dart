import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_header_round_icon_action.dart';
import 'package:flutter/material.dart';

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
  });

  final IconData icon;
  final String tooltip;
  final String? semanticLabel;
  final List<AppHeaderRoundMenuActionItem<T>> items;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      tooltip: null,
      position: PopupMenuPosition.under,
      offset: const Offset(0, AppSpacing.sm),
      onSelected: onSelected,
      itemBuilder: (context) => [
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
      child: AbsorbPointer(
        child: AppHeaderRoundIconAction(
          icon: icon,
          tooltip: tooltip,
          semanticLabel: semanticLabel ?? tooltip,
          onPressed: () {},
        ),
      ),
    );
  }
}
