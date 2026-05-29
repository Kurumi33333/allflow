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
    this.variant = AppActionVariant.secondary,
    this.buttonSize = AppActionTokens.iconBtnSizeMd,
    this.iconSize = AppActionTokens.iconBtnIconSizeMd,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.shadow,
  });

  final IconData icon;
  final String tooltip;
  final String? semanticLabel;
  final VoidCallback? onPressed;
  final AppActionVariant variant;
  final double buttonSize;
  final double iconSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: icon,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
      onPressed: onPressed,
      variant: variant,
      size: AppActionSize.md,
      shape: AppIconButtonShape.circle,
      buttonSize: buttonSize,
      iconSize: iconSize,
      backgroundColor: backgroundColor,
      iconColor: iconColor,
      borderColor: borderColor,
      shadow: shadow,
    );
  }
}
