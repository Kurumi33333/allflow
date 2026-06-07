import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:flutter/material.dart';

/// Reusable row for inbox tasks (pending and completed).
/// Layout: [checkbox] [gap] [title/time stack]
class InboxTaskRow extends StatefulWidget {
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
    this.isCollaborative = false,
    this.checkboxSemanticLabel = '标记为已完成',
  });

  final String title;
  final String timeLabel;
  final VoidCallback onTap;

  /// 触发完成切换。回调入参为 checkbox 视觉区域的全局中心点。
  final void Function(Offset globalCenter) onCheckboxTap;

  /// The checkbox widget (circle, checked circle, etc).
  final Widget checkbox;

  final EdgeInsetsGeometry? padding;

  final TextStyle? titleStyle;
  final TextStyle? timeStyle;
  final Color? timeColor;
  final bool isCollaborative;
  final String checkboxSemanticLabel;

  @override
  State<InboxTaskRow> createState() => _InboxTaskRowState();
}

class _InboxTaskRowState extends State<InboxTaskRow> {
  final GlobalKey _checkboxKey = GlobalKey();

  void _handleCheckboxTap() {
    final renderObject = _checkboxKey.currentContext?.findRenderObject();
    Offset center = Offset.zero;
    if (renderObject is RenderBox && renderObject.hasSize) {
      center = renderObject.localToGlobal(
        renderObject.size.center(Offset.zero),
      );
    }
    widget.onCheckboxTap(center);
  }

  @override
  Widget build(BuildContext context) {
    return AppPressableSurface(
      onPressed: widget.onTap,
      semanticLabel: '打开任务',
      clipBehavior: Clip.none,
      padding: widget.padding ??
          const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs2,
            vertical: AppSpacing.sm2,
          ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // GlobalKey 必须挂在 PressMotion **外层**的稳定盒子上：
          // AppPressableSurface 内部用 AppPressMotion 包了 Transform.scale，
          // 把 key 放进去会让 localToGlobal 受按压 spring 影响，
          // 同一 checkbox 测量值在不同按压状态下漂移 1-2px → 动画位置抖动。
          KeyedSubtree(
            key: _checkboxKey,
            child: AppPressableSurface(
              onPressed: _handleCheckboxTap,
              semanticLabel: widget.checkboxSemanticLabel,
              customBorder: AppShapes.smoothRect(AppRadius.button),
              overlayColor: Colors.transparent,
              constraints: const BoxConstraints(
                minWidth: InboxTaskRowTokens.checkboxTapTargetSize,
                minHeight: InboxTaskRowTokens.checkboxTapTargetSize,
              ),
              child: widget.checkbox,
            ),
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
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textHeightBehavior: const TextHeightBehavior(
                        applyHeightToFirstAscent: false,
                        applyHeightToLastDescent: false,
                      ),
                      style: widget.titleStyle ??
                          AppTypography.inboxTaskTitle.copyWith(
                            color: AppColors.textPrimary,
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: InboxTaskRowTokens.contentVerticalGap),
                Transform.translate(
                  offset: const Offset(0, -InboxTaskRowTokens.metaTextLift),
                  child: Row(
                    children: [
                      if (widget.isCollaborative) ...[
                        AppMetaBadge.collaborative(),
                        const SizedBox(width: AppSpacing.xs2),
                      ],
                      Flexible(
                        child: Text(
                          widget.timeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textHeightBehavior: const TextHeightBehavior(
                            applyHeightToFirstAscent: false,
                            applyHeightToLastDescent: false,
                          ),
                          style: widget.timeStyle ??
                              AppTypography.inboxTaskMetaTight.copyWith(
                                color:
                                    widget.timeColor ?? AppColors.textTertiary,
                              ),
                        ),
                      ),
                    ],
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
