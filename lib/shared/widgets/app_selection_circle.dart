import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

/// iOS-style round multi-select indicator: an empty ring that fills with a
/// check when [selected]. Kept visually distinct from the square task
/// completion checkbox so the two meanings never get confused.
class AppSelectionCircle extends StatelessWidget {
  const AppSelectionCircle({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return SizedBox.square(
      dimension: AppIconTokens.iconSizeMd,
      child: SingleMotionBuilder(
        motion: AppMotion.taskInteractiveMotion(context),
        value: selected ? AppMotion.visibleProgress : AppMotion.hiddenProgress,
        builder: (context, progress, _) {
          final t = progress.clamp(0.0, 1.0);
          return Stack(
            alignment: Alignment.center,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.borderStrong.withValues(alpha: 1 - t),
                    width: AppSpacing.checkboxStroke,
                  ),
                ),
                child: const SizedBox.expand(),
              ),
              Transform.scale(
                scale: t,
                child: AppMotionOpacityValue(
                  value: t,
                  child: Icon(
                    AppIcons.check_circle_outline,
                    size: AppIconTokens.iconSizeMd,
                    color: colors.primary,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
