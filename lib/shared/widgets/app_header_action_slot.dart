import 'package:allflow/core/theme/app_action_tokens.dart';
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

    return SizedBox(
      height: AppActionTokens.iconBtnSizeMd,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null && effectiveActions.isNotEmpty)
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: leading!,
              ),
            )
          else if (leading != null)
            leading!,
          if (leading == null && effectiveActions.isNotEmpty) const Spacer(),
          if (effectiveActions.isNotEmpty) ...[
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var index = 0;
                    index < effectiveActions.length;
                    index++) ...[
                  if (index > 0) const SizedBox(width: AppSpacing.sm),
                  effectiveActions[index],
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
