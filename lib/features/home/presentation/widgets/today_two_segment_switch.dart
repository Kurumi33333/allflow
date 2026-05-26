import 'dart:ui';

import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

class TodayTwoSegmentSwitch extends StatelessWidget {
  const TodayTwoSegmentSwitch({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final tabs = ['今日任务', '共享任务'];
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.button),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: AppSpacing.md, sigmaY: AppSpacing.md),
        child: Container(
          height: AppSpacing.xxl + AppSpacing.lg,
          padding: const EdgeInsets.all(AppSpacing.xs),
          decoration: BoxDecoration(
            color: AppColors.surfaceOverlay.withValues(alpha: 0.24),
            borderRadius: BorderRadius.circular(AppRadius.button),
            border: Border.all(
                color: AppColors.borderSubtle.withValues(alpha: 0.75),
                width: 1),
          ),
          child: Row(
            children: List.generate(2, (index) {
              final active = selectedIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onChanged(index),
                  child: SingleMotionBuilder(
                    value: active ? 1.0 : 0.0,
                    from: active ? 0.0 : null,
                    motion: const MaterialSpringMotion.standardEffectsDefault(),
                    builder: (context, value, child) {
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer
                              .withValues(alpha: 0.42 * value),
                          borderRadius: BorderRadius.circular(AppRadius.button),
                          border: Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.24 * value),
                            width: 1,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: child,
                      );
                    },
                    child: Text(
                      tabs[index],
                      style: (textTheme.labelLarge ?? AppTypography.button).copyWith(
                        fontWeight: FontWeight.w700,
                        color: active
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
