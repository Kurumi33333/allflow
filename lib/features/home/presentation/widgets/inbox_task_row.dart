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

    return Padding(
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
              constraints: const BoxConstraints(
                minWidth: InboxTaskRowTokens.checkboxTapTargetSize,
                minHeight: InboxTaskRowTokens.checkboxTapTargetSize,
              ),
              child: checkbox,
            ),
          ),
          const SizedBox(width: InboxTaskRowTokens.rowContentGap),
          Expanded(
            child: AppPressableSurface(
              onPressed: onTap,
              semanticLabel: '打开任务',
              customBorder: const RoundedRectangleBorder(),
              padding: const EdgeInsets.symmetric(
                horizontal: InboxTaskRowTokens.rowContentHorizontalInset,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: titleStyle ??
                              (textTheme.titleMedium ??
                                      AppTypography.titleMedium)
                                  .copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(
                            height: InboxTaskRowTokens.contentVerticalGap),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                timeLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: timeStyle ??
                                    (textTheme.bodySmall ?? AppTypography.meta)
                                        .copyWith(
                                      color:
                                          timeColor ?? AppColors.textTertiary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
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
