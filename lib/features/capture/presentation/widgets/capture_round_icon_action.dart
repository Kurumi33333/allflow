import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'capture_tokens.dart';

enum CaptureRoundIconActionSize { standard, quick }

class CaptureRoundIconAction extends StatelessWidget {
  const CaptureRoundIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    this.semanticLabel,
    this.iconWidget,
    this.onPressed,
    this.size = CaptureRoundIconActionSize.standard,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final String? semanticLabel;
  final Widget? iconWidget;
  final VoidCallback? onPressed;
  final CaptureRoundIconActionSize size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final resolvedButtonSize = switch (size) {
      CaptureRoundIconActionSize.standard => AppActionTokens.iconBtnSizeMd,
      CaptureRoundIconActionSize.quick => CaptureTokens.quickRoundActionSize,
    };
    final resolvedIconSize = switch (size) {
      CaptureRoundIconActionSize.standard => AppActionTokens.iconBtnIconSizeMd,
      CaptureRoundIconActionSize.quick =>
        CaptureTokens.quickRoundActionIconSize,
    };

    return AppIconButton(
      icon: icon,
      iconWidget: iconWidget,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
      onPressed: onPressed,
      variant: selected ? AppActionVariant.primary : AppActionVariant.secondary,
      size: AppActionSize.md,
      shape: AppIconButtonShape.circle,
      buttonSize: resolvedButtonSize,
      iconSize: resolvedIconSize,
    );
  }
}
