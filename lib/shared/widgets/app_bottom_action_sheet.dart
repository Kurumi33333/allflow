import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/material.dart';

class AppBottomActionSheet extends StatelessWidget {
  const AppBottomActionSheet({
    super.key,
    required this.height,
    required this.children,
    required this.actions,
  });

  final double height;
  final List<Widget> children;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    return AppBottomSheetScaffold(
      height: height + AppBottomPanelTokens.dragHandleTouchHeight,
      maxHeightFactor: AppBottomPanelTokens.fixedHeightMaxFactor,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md3),
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...children,
            const Spacer(),
            actions,
          ],
        ),
      ),
    );
  }
}
