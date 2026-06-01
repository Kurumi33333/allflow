import 'package:allflow/shared/widgets/actions/app_round_icon_action.dart';
import 'package:flutter/material.dart';

class AppHeaderRoundIconAction extends StatelessWidget {
  const AppHeaderRoundIconAction({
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
    return AppRoundIconAction(
      icon: icon,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
      onPressed: onPressed,
    );
  }
}
