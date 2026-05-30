import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';

/// Reusable row for inbox tasks (pending and completed).
/// Layout: [checkbox] [gap] [title/time stack]
class InboxTaskRow extends StatelessWidget {
  const InboxTaskRow({
    super.key,
    required this.title,
    required this.timeLabel,
    required this.onTap,
    required this.onCheckboxTap,
    required this.checkbox,
    this.padding,
    this.titleStyle,
    this.timeStyle,
    this.timeColor,
  });

  final String title;
  final String timeLabel;
  final VoidCallback onTap;
  final VoidCallback onCheckboxTap;

  /// The checkbox widget (circle, checked circle, etc).
  final Widget checkbox;

  final EdgeInsetsGeometry? padding;

  final TextStyle? titleStyle;
  final TextStyle? timeStyle;
  final Color? timeColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel: '打开任务',
      clipBehavior: Clip.none,
      padding: padding ??
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + AppSpacing.sm2,
            vertical: AppSpacing.sm2,
          ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Transform.translate(
            offset: const Offset(0, -InboxTaskRowTokens.checkboxLiftOffset),
            child: AppPressableSurface(
              onPressed: onCheckboxTap,
              semanticLabel: '标记为已完成',
              borderRadius: BorderRadius.circular(AppRadius.button),
              overlayColor: Colors.transparent,
              constraints: const BoxConstraints(
                minWidth: InboxTaskRowTokens.checkboxTapTargetSize,
                minHeight: InboxTaskRowTokens.checkboxTapTargetSize,
              ),
              child: Transform.translate(
                offset: const Offset(
                    0, -InboxTaskRowTokens.checkboxVisualLiftDelta),
                child: checkbox,
              ),
            ),
          ),
          const SizedBox(width: InboxTaskRowTokens.rowContentGap),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: InboxTaskRowTokens.rowContentHorizontalInset,
                vertical: AppSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: titleStyle ??
                        (textTheme.titleLarge ?? AppTypography.titleLarge)
                            .copyWith(
                          fontSize: ((textTheme.titleLarge ??
                                          AppTypography.titleLarge)
                                      .fontSize ??
                                  AppTypography.titleLarge.fontSize!) +
                              1,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: InboxTaskRowTokens.contentVerticalGap),
                  Text(
                    timeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: timeStyle ??
                        (textTheme.bodySmall ?? AppTypography.meta).copyWith(
                          color: timeColor ?? AppColors.textTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
