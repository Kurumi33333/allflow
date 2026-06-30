import 'package:allflow/core/theme/app_bottom_panel_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:flutter/material.dart';

class AppBottomActionSheet extends StatelessWidget {
  const AppBottomActionSheet({
    super.key,
    this.surfaceKey,
    required this.height,
    required this.children,
    required this.actions,
  });

  final Key? surfaceKey;
  final double height;
  final List<Widget> children;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final bottomPadding =
        MediaQuery.viewPaddingOf(context).bottom + AppSpacing.lg;
    return AppBottomSheetScaffold(
      surfaceKey: surfaceKey,
      height: height +
          AppBottomPanelTokens.dragHandleTouchHeight +
          AppSpacing.sm +
          bottomPadding,
      maxHeightFactor: AppBottomPanelTokens.fixedHeightMaxFactor,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.md3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRect(
                child: SingleChildScrollView(
                  primary: false,
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: children,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            actions,
          ],
        ),
      ),
    );
  }
}
