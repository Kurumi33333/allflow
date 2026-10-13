import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
import 'package:allflow/shared/widgets/app_search_highlighted_text.dart';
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
    this.isOverdue = false,
    this.isImportant = false,
    this.categoryKey,
    this.categoryName,
    this.categoryAnalyzing = false,
    this.metaBadgeMuted = false,
    this.checklistCompletedCount = 0,
    this.checklistTotalCount = 0,
    this.checklistItems = const [],
    this.onChecklistItemToggle,
    this.searchQuery = '',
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
  final bool isOverdue;
  final bool isImportant;
  final String? categoryKey;
  final String? categoryName;
  final bool categoryAnalyzing;
  final bool metaBadgeMuted;
  final int checklistCompletedCount;
  final int checklistTotalCount;
  final List<TaskChecklistItem> checklistItems;
  final Future<void> Function(String itemId)? onChecklistItemToggle;
  final String searchQuery;
  final String checkboxSemanticLabel;

  @override
  State<InboxTaskRow> createState() => _InboxTaskRowState();
}

class _InboxTaskRowState extends State<InboxTaskRow> {
  final GlobalKey _checkboxKey = GlobalKey();
  bool _checklistExpanded = false;
  bool _checklistUpdating = false;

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

  Future<void> _toggleChecklistItem(String itemId) async {
    final onToggle = widget.onChecklistItemToggle;
    if (onToggle == null || _checklistUpdating) return;
    setState(() => _checklistUpdating = true);
    try {
      await onToggle(itemId);
    } finally {
      if (mounted) setState(() => _checklistUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppPressableSurface(
      onPressed: widget.onTap,
      semanticLabel: '打开任务',
      clipBehavior: Clip.none,
      padding: widget.padding ??
          const EdgeInsets.symmetric(
            horizontal: InboxTaskRowTokens.rowHorizontalPadding,
            vertical: InboxTaskRowTokens.rowVerticalPadding,
          ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KeyedSubtree(
            key: _checkboxKey,
            child: AppPressableSurface(
              onPressed: _handleCheckboxTap,
              semanticLabel: widget.checkboxSemanticLabel,
              constraints: const BoxConstraints(
                minWidth: InboxTaskRowTokens.checkboxTapTargetSize,
                minHeight: InboxTaskRowTokens.checkboxTapTargetSize,
                maxHeight: InboxTaskRowTokens.checkboxTapTargetSize,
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
                    child: Row(
                      children: [
                        Expanded(
                          child: AppSearchHighlightedText(
                            text: widget.title,
                            query: widget.searchQuery,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textHeightBehavior: const TextHeightBehavior(
                              applyHeightToFirstAscent: false,
                              applyHeightToLastDescent: false,
                            ),
                            style: widget.titleStyle ??
                                AppTypography.inboxTaskTitle.copyWith(
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.textPrimary,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: InboxTaskRowTokens.contentVerticalGap),
                Transform.translate(
                  offset: const Offset(0, -InboxTaskRowTokens.metaTextLift),
                  child: Row(
                    children: [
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
                                color: widget.timeColor ??
                                    (isDark
                                        ? AppColors.darkTextTertiary
                                        : AppColors.textTertiary),
                              ),
                        ),
                      ),
                      if (widget.categoryAnalyzing) ...[
                        const SizedBox(width: AppSpacing.xs2),
                        AppMetaBadge.analyzing(),
                      ] else if (widget.categoryName != null &&
                          widget.categoryName!.trim().isNotEmpty) ...[
                        const SizedBox(width: AppSpacing.xs2),
                        if (widget.metaBadgeMuted)
                          AppMetaBadge(
                            label: widget.categoryName!.trim(),
                            leading: Icon(
                              AppTaskCategoryTokens.icon(widget.categoryKey),
                            ),
                            variant: AppMetaBadgeVariant.muted,
                          )
                        else
                          AppMetaBadge.category(
                            label: widget.categoryName!.trim(),
                            categoryKey: widget.categoryKey ?? '',
                          ),
                      ],
                      if (widget.isCollaborative) ...[
                        const SizedBox(width: AppSpacing.xs2),
                        AppMetaBadge(
                          label: '协同任务',
                          leading: Icon(AppIcons.groups_rounded),
                          variant: widget.metaBadgeMuted
                              ? AppMetaBadgeVariant.muted
                              : AppMetaBadgeVariant.collaborative,
                        ),
                      ],
                      if (widget.isOverdue) ...[
                        const SizedBox(width: AppSpacing.xs2),
                        AppMetaBadge(
                          label: '已逾期',
                          leading: Icon(AppIcons.warning_amber),
                          variant: widget.metaBadgeMuted
                              ? AppMetaBadgeVariant.muted
                              : AppMetaBadgeVariant.overdue,
                        ),
                      ],
                      if (widget.isImportant) ...[
                        const SizedBox(width: AppSpacing.xs2),
                        AppMetaBadge(
                          label: '重要',
                          leading: Icon(AppIcons.star),
                          variant: widget.metaBadgeMuted
                              ? AppMetaBadgeVariant.muted
                              : AppMetaBadgeVariant.important,
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.checklistTotalCount > 0) ...[
                  const SizedBox(height: AppSpacing.xs2),
                  _ChecklistProgress(
                    completed: widget.checklistCompletedCount,
                    total: widget.checklistTotalCount,
                    expanded: _checklistExpanded,
                    onTap: widget.checklistItems.isNotEmpty &&
                            widget.onChecklistItemToggle != null
                        ? () => setState(
                              () => _checklistExpanded = !_checklistExpanded,
                            )
                        : null,
                  ),
                  if (widget.checklistItems.isNotEmpty &&
                      widget.onChecklistItemToggle != null)
                    AppMotionReveal(
                      visible: _checklistExpanded,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: AppSpacing.xs,
                          top: AppSpacing.xs2,
                        ),
                        child: Column(
                          children: [
                            for (var index = 0;
                                index < widget.checklistItems.length;
                                index++) ...[
                              _ChecklistStepRow(
                                item: widget.checklistItems[index],
                                enabled: !_checklistUpdating,
                                onPressed: () => _toggleChecklistItem(
                                  widget.checklistItems[index].id,
                                ),
                              ),
                              if (index < widget.checklistItems.length - 1)
                                const SizedBox(height: AppSpacing.xs2),
                            ],
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistProgress extends StatelessWidget {
  const _ChecklistProgress({
    required this.completed,
    required this.total,
    required this.expanded,
    required this.onTap,
  });

  final int completed;
  final int total;
  final bool expanded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final safeTotal = total < 1 ? 1 : total;
    final safeCompleted = completed.clamp(0, safeTotal).toInt();
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final progressLabel = l10n.taskChecklistProgress(safeCompleted, safeTotal);
    final content = Row(
      children: [
        Icon(
          AppIcons.fact_check_rounded,
          size: AppSpacing.sm2,
          color: colors.textSecondary,
        ),
        const SizedBox(width: AppSpacing.xs2),
        Text(
          context.l10n.taskChecklistProgress(safeCompleted, safeTotal),
          style: AppTypography.inboxTaskMetaTight.copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: AppShapes.smoothRect(AppRadius.pill),
            ),
            child: LinearProgressIndicator(
              minHeight: AppSpacing.xs2,
              value: safeCompleted / safeTotal,
              color: colors.primary,
              backgroundColor: colors.primary.withValues(alpha: 0.14),
            ),
          ),
        ),
        if (onTap != null) ...[
          const SizedBox(width: AppSpacing.xs),
          Icon(
            expanded
                ? AppIcons.keyboard_arrow_up
                : AppIcons.keyboard_arrow_down,
            size: AppSpacing.md2,
            color: colors.textTertiary,
          ),
        ],
      ],
    );
    if (onTap == null) return content;

    return AppPressableSurface(
      onPressed: onTap,
      semanticLabel:
          '${l10n.taskChecklistTitle}, $progressLabel, ${expanded ? l10n.commonHide : l10n.commonShow}',
      customBorder: AppShapes.smoothRect(AppSpacing.xs2),
      constraints: const BoxConstraints(
        minHeight: InboxTaskRowTokens.checkboxTapTargetSize,
      ),
      alignment: Alignment.centerLeft,
      child: content,
    );
  }
}

class _ChecklistStepRow extends StatelessWidget {
  const _ChecklistStepRow({
    required this.item,
    required this.enabled,
    required this.onPressed,
  });

  final TaskChecklistItem item;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final l10n = context.l10n;
    final textColor =
        item.isCompleted ? colors.textTertiary : colors.textPrimary;
    return AppPressableSurface(
      onPressed: enabled ? onPressed : null,
      semanticLabel:
          '${item.title}, ${item.isCompleted ? l10n.editTaskCompleted : l10n.editTaskPending}',
      selected: item.isCompleted,
      customBorder: AppShapes.smoothRect(AppSpacing.xs2),
      constraints: const BoxConstraints(
        minHeight: InboxTaskRowTokens.checkboxTapTargetSize,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs2,
      ),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          InboxTaskCheckbox(
            checked: item.isCompleted,
            progress: item.isCompleted ? 1 : 0,
            borderColor: colors.border,
            checkColor: colors.primary,
            fillColor: item.isCompleted ? colors.primaryLight : null,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodySmall.copyWith(
                color: textColor,
                decoration:
                    item.isCompleted ? TextDecoration.lineThrough : null,
                decorationColor: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
