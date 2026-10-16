import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

class AppColorSwatchButton extends StatelessWidget {
  const AppColorSwatchButton({
    super.key,
    required this.color,
    required this.selected,
    required this.tooltip,
    required this.onPressed,
    this.semanticLabel,
  });

  final Color color;
  final bool selected;
  final String tooltip;
  final VoidCallback onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ringColor = isDark ? Theme.of(context).colorScheme.outline : color;
    final checkColor =
        color.computeLuminance() > 0.42 ? AppColors.textPrimary : Colors.white;

    return AppPressableSurface(
      onPressed: onPressed,
      tooltip: tooltip,
      semanticLabel: semanticLabel,
      selected: selected,
      customBorder: AppShapes.circle(),
      constraints: BoxConstraints.tight(
        Size.square(AppActionTokens.iconButtonSize(AppActionSize.md)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (selected)
            Positioned.fill(
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: AppShapes.circle(
                    side: BorderSide(
                      color: ringColor,
                      width: AppSpacing.micro,
                    ),
                  ),
                ),
              ),
            ),
          SizedBox.square(
            dimension: AppIconTokens.xl,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: color,
                shape: AppShapes.circle(),
              ),
            ),
          ),
          if (selected)
            Icon(
              AppIcons.check_circle_outline,
              color: checkColor,
              size: AppIconTokens.iconSizeSm,
            ),
        ],
      ),
    );
  }
}
