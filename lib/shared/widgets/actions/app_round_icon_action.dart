import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';

class AppRoundIconAction extends StatelessWidget {
  const AppRoundIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    this.semanticLabel,
    this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final String? semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: icon,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
      onPressed: onPressed,
      variant: AppActionVariant.secondary,
      size: AppActionSize.md,
      shape: AppIconButtonShape.circle,
      buttonSize: AppActionTokens.iconBtnSizeMd,
      iconSize: AppActionTokens.iconBtnIconSizeMd,
    );
  }
}
