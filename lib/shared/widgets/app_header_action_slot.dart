import 'package:allflow/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class AppHeaderActionSlot extends StatelessWidget {
  const AppHeaderActionSlot({
    super.key,
    this.leading,
    this.actions,
  });

  final Widget? leading;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final effectiveActions = actions ?? const <Widget>[];
    if (leading == null && effectiveActions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        if (leading != null) leading!,
        const Spacer(),
        if (effectiveActions.isNotEmpty)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < effectiveActions.length; index++) ...[
                if (index > 0) const SizedBox(width: AppSpacing.sm),
                effectiveActions[index],
              ],
            ],
          ),
      ],
    );
  }
}
