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
    this.checkboxSemanticLabel = '标记为已完成',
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
  final String checkboxSemanticLabel;

  @override
  Widget build(BuildContext context) {
    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel: '打开任务',
      clipBehavior: Clip.none,
      padding: padding ??
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs2,
            vertical: AppSpacing.sm2,
          ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppPressableSurface(
            onPressed: onCheckboxTap,
            semanticLabel: checkboxSemanticLabel,
            borderRadius: BorderRadius.circular(AppRadius.button),
            overlayColor: Colors.transparent,
            constraints: const BoxConstraints(
              minWidth: InboxTaskRowTokens.checkboxTapTargetSize,
              minHeight: InboxTaskRowTokens.checkboxTapTargetSize,
            ),
            child: checkbox,
          ),
          const SizedBox(width: InboxTaskRowTokens.rowContentGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: InboxTaskRowTokens.titleCenterBandHeight,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: const TextHeightBehavior(
                        applyHeightToFirstAscent: false,
                        applyHeightToLastDescent: false,
                      ),
                      style: titleStyle ??
                          AppTypography.inboxTaskTitle.copyWith(
                            color: AppColors.textPrimary,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: InboxTaskRowTokens.contentVerticalGap),
                Transform.translate(
                  offset: const Offset(0, -InboxTaskRowTokens.metaTextLift),
                  child: Text(
                    timeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textHeightBehavior: const TextHeightBehavior(
                      applyHeightToFirstAscent: false,
                      applyHeightToLastDescent: false,
                    ),
                    style: timeStyle ??
                        AppTypography.inboxTaskMetaTight.copyWith(
                          color: timeColor ?? AppColors.textTertiary,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
