import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:flutter/material.dart';

class AppCaptureFab extends StatelessWidget {
  const AppCaptureFab({
    super.key,
    required this.onPressed,
    required this.tooltip,
    this.semanticLabel,
    this.buttonKey,
  });

  final VoidCallback onPressed;
  final String tooltip;
  final String? semanticLabel;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      key: buttonKey,
      onPressed: onPressed,
      tooltip: tooltip,
      icon: AppIcons.plus,
      variant: AppActionVariant.primary,
      size: AppActionSize.lg,
      buttonSize: AppActionTokens.captureFabSize,
      iconSize: AppActionTokens.captureFabIconSize,
      semanticLabel: semanticLabel ?? tooltip,
      shadow: AppMotion.reduceExpensiveEffects(context)
          ? null
          : [
              BoxShadow(
                color: AppColors.primary.withValues(
                  alpha: AppActionTokens.captureFabShadowAlpha,
                ),
                blurRadius: AppActionTokens.captureFabShadowBlurRadius,
                offset: AppActionTokens.captureFabShadowOffset,
              ),
            ],
    );
  }
}
