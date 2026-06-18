import 'package:flutter/material.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/app_card.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:allflow/shared/widgets/app_press_motion.dart';

class AppTaskCard extends StatelessWidget {
  const AppTaskCard({
    super.key,
    required this.title,
    this.timeLabel,
    this.isDone = false,
    this.onTap,
    this.onToggleDone,
    this.margin,
    this.leading,
    this.trailing,
    this.subtitle,
    this.isCompleted = false,
    this.doneButtonScale = 1,
    this.isImportant = false,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.showShadow = true,
    this.shadow,
    this.compact = false,
  });

  final String title;
  final String? timeLabel;
  final bool isDone;
  final VoidCallback? onTap;
  final VoidCallback? onToggleDone;
  final EdgeInsetsGeometry? margin;
  final Widget? leading;
  final Widget? trailing;
  final String? subtitle;
  final bool isCompleted;
  final double doneButtonScale;
  final bool isImportant;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderRadius;
  final bool showShadow;
  final List<BoxShadow>? shadow;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final done = isDone || isCompleted;
    final titleColor = done
        ? (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
        : (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary);
    final metaColor = done
        ? (isDark ? AppColors.darkTextTertiary : AppColors.textTertiary)
        : (isDark ? AppColors.darkTextSecondary : AppColors.textSecondary);
    final baseTitleStyle =
        compact ? AppTypography.bodyMedium : AppTypography.cardTitle;
    final baseMetaStyle = compact ? AppTypography.caption : AppTypography.meta;
    final titleStyle = baseTitleStyle.copyWith(
      color: titleColor,
      decoration: done ? TextDecoration.lineThrough : null,
      decorationColor: titleColor.withValues(alpha: 0.6),
      decorationThickness: compact ? 1.2 : null,
    );
    final metaStyle = baseMetaStyle.copyWith(color: metaColor);

    final card = AppCard(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      borderRadius: borderRadius ?? AppRadius.taskCard,
      backgroundColor: backgroundColor ??
          (isDark ? AppColors.darkTaskCardSurface : AppColors.card),
      borderColor: borderColor,
      shadow: shadow,
      showShadow: showShadow,
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onToggleDone != null) ...[
            _DoneButton(
              done: done,
              scale: doneButtonScale,
              onTap: onToggleDone,
              compact: compact,
            ),
            SizedBox(width: compact ? AppSpacing.md3 : AppSpacing.md),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: DefaultTextStyle(
                        style: titleStyle,
                        child: Text(title),
                      ),
                    ),
                    if (isImportant) ...[
                      const SizedBox(width: AppSpacing.sm),
                      AppMetaBadge(
                        label: '重要',
                        leading: Icon(AppIcons.star),
                        variant: done
                            ? AppMetaBadgeVariant.muted
                            : AppMetaBadgeVariant.important,
                      ),
                    ],
                  ],
                ),
                if (timeLabel != null || subtitle != null) ...[
                  SizedBox(height: compact ? 2 : AppSpacing.xs),
                  DefaultTextStyle(
                    style: metaStyle,
                    child: Text(timeLabel ?? subtitle!),
                  ),
                ],
                if (leading != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  leading!,
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppSpacing.sm),
            trailing!,
          ],
        ],
      ),
    );

    return card;
  }
}

class _DoneButton extends StatelessWidget {
  const _DoneButton({
    required this.done,
    required this.scale,
    required this.compact,
    this.onTap,
  });

  final bool done;
  final double scale;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = done
        ? (isDark ? AppColors.darkSuccess : AppColors.success)
        : (isDark ? AppColors.darkBorder : AppColors.border);
    final size = compact ? AppSpacing.lg : AppSpacing.lg + AppSpacing.xs;
    final iconSize = compact ? AppSpacing.md : AppSpacing.md3;
    final tapTarget = compact ? 40.0 : 48.0;
    final doneBackground =
        compact ? color.withValues(alpha: isDark ? 0.18 : 0.12) : color;
    final doneBorderColor =
        compact ? color.withValues(alpha: isDark ? 0.34 : 0.24) : color;
    const doneIconColor = AppColors.taskCompletedFg;

    return Semantics(
      button: true,
      label: done ? '标记为未完成' : '标记为已完成',
      child: SizedBox(
        width: tapTarget,
        height: tapTarget,
        child: AppPressMotion(
          enabled: onTap != null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Center(
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: size,
                  height: size,
                  decoration: ShapeDecoration(
                    color: done ? doneBackground : Colors.transparent,
                    shape: AppShapes.smoothRect(
                      AppRadius.sm,
                      side: BorderSide(
                        color: done ? doneBorderColor : color,
                        width: done ? 1.5 : 1.8,
                      ),
                    ),
                  ),
                  child: done
                      ? Icon(AppIcons.check,
                          size: iconSize, color: doneIconColor)
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
