import 'package:allflow/shared/widgets/app_progress_bar.dart';
import 'package:flutter/services.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_task_category_tokens.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:allflow/shared/widgets/app_motion_reveal.dart';
import 'package:allflow/shared/widgets/app_search_highlighted_text.dart';
import 'package:allflow/shared/widgets/app_motion_opacity.dart';
import 'package:flutter/material.dart';
import 'package:motor/motor.dart';

enum InboxTaskCompletionMotion { none, completing, uncompleting }

typedef InboxTaskCheckboxAnimationBuilder = Widget Function({
  required double progress,
  required double pressScale,
  required bool unchecking,
});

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
    this.showCheckbox = true,
    this.trailing,
    this.checkboxChecked = false,
    this.completionMotion = InboxTaskCompletionMotion.none,
    this.checkboxAnimationBuilder,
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

  /// Hides the leading completion checkbox, e.g. while multi-selecting.
  final bool showCheckbox;

  /// Optional widget after the text column, e.g. a multi-select indicator.
  final Widget? trailing;
  final bool checkboxChecked;
  final InboxTaskCompletionMotion completionMotion;
  final InboxTaskCheckboxAnimationBuilder? checkboxAnimationBuilder;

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

class _InboxTaskRowState extends State<InboxTaskRow>
    with TickerProviderStateMixin {
  final GlobalKey _checkboxKey = GlobalKey();
  late final MotionController<double> _completionMotion;
  late final MotionController<double> _pressMotion;
  var _activeUnchecking = false;
  var _hasStartedTransition = false;
  bool _checklistExpanded = false;
  bool _checklistUpdating = false;

  @override
  void initState() {
    super.initState();
    _completionMotion = MotionController<double>(
      motion: Motion.curved(AppMotion.checkComplete, AppMotion.checkTimeline),
      vsync: this,
      converter: const SingleMotionConverter(),
      initialValue: widget.checkboxChecked ? 1 : 0,
    );
    _pressMotion = MotionController<double>(
      motion: Motion.curved(
        AppMotion.checkboxPress,
        const Cubic(0.2, 0.8, 0.3, 1),
      ),
      vsync: this,
      converter: const SingleMotionConverter(),
      initialValue: AppMotion.restScale,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startInitialTransition();
  }

  @override
  void didUpdateWidget(covariant InboxTaskRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.completionMotion != oldWidget.completionMotion) {
      if (widget.completionMotion == InboxTaskCompletionMotion.completing &&
          _completionMotion.value < AppMotion.visibleProgress &&
          !_completionMotion.isAnimating) {
        _startTransition(unchecking: false);
      } else if (widget.completionMotion ==
              InboxTaskCompletionMotion.uncompleting &&
          _completionMotion.value > AppMotion.hiddenProgress &&
          !_completionMotion.isAnimating) {
        _startTransition(unchecking: true);
      } else if (widget.completionMotion == InboxTaskCompletionMotion.none &&
          !widget.checkboxChecked &&
          _completionMotion.value >= AppMotion.visibleProgress &&
          !_completionMotion.isAnimating) {
        _startTransition(unchecking: true);
      }
    }
  }

  void _startInitialTransition() {
    if (_hasStartedTransition) return;
    if (widget.completionMotion == InboxTaskCompletionMotion.completing) {
      _startTransition(unchecking: false);
    } else if (widget.completionMotion ==
        InboxTaskCompletionMotion.uncompleting) {
      _startTransition(unchecking: true);
    }
  }

  void _startTransition({required bool unchecking}) {
    _hasStartedTransition = true;
    _activeUnchecking = unchecking;
    if (AppMotion.reduced(context)) {
      _completionMotion.value =
          unchecking ? AppMotion.hiddenProgress : AppMotion.visibleProgress;
      return;
    }
    final duration =
        unchecking ? AppMotion.checkboxUncheck : AppMotion.checkComplete;
    _completionMotion
      ..motion = Motion.curved(duration, AppMotion.checkTimeline)
      ..value =
          unchecking ? AppMotion.visibleProgress : AppMotion.hiddenProgress;
    _completionMotion.animateTo(
      unchecking ? AppMotion.hiddenProgress : AppMotion.visibleProgress,
    );
  }

  void _setCheckboxPressed(bool pressed) {
    final target = pressed ? 0.81 : AppMotion.restScale;
    if (AppMotion.reduced(context)) {
      _pressMotion.value = target;
      return;
    }
    _pressMotion
      ..motion = Motion.curved(
        AppMotion.checkboxPress,
        const Cubic(0.2, 0.8, 0.3, 1),
      )
      ..animateTo(target);
  }

  void _handleCheckboxTap() {
    if (_completionMotion.isAnimating) return;
    final renderObject = _checkboxKey.currentContext?.findRenderObject();
    Offset center = Offset.zero;
    if (renderObject is RenderBox && renderObject.hasSize) {
      center = renderObject.localToGlobal(
        renderObject.size.center(Offset.zero),
      );
    }
    if (widget.checkboxAnimationBuilder != null) {
      _startTransition(unchecking: widget.checkboxChecked);
    }
    HapticFeedback.lightImpact();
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
  void dispose() {
    _completionMotion.dispose();
    _pressMotion.dispose();
    super.dispose();
  }

  double get _textCompletionProgress {
    final elapsed = _activeUnchecking
        ? (AppMotion.checkboxUncheck.inMilliseconds *
            (1 - _completionMotion.value))
        : AppMotion.checkComplete.inMilliseconds * _completionMotion.value;
    if (_activeUnchecking) {
      return 1 -
          AppMotion.checkTextFade.transform(
            (elapsed / 340).clamp(0.0, 1.0).toDouble(),
          );
    }
    return AppMotion.checkTextFade.transform(
      ((elapsed - 160) / 340).clamp(0.0, 1.0).toDouble(),
    );
  }

  double get _strikeProgress {
    final elapsed = _activeUnchecking
        ? (AppMotion.checkboxUncheck.inMilliseconds *
            (1 - _completionMotion.value))
        : AppMotion.checkComplete.inMilliseconds * _completionMotion.value;
    if (_activeUnchecking) {
      return 1 -
          const Cubic(0.26, 0.9, 0.2, 1)
              .transform((elapsed / 360).clamp(0.0, 1.0).toDouble());
    }
    return const Cubic(0.26, 0.9, 0.2, 1).transform(
      ((elapsed - 240) / 360).clamp(0.0, 1.0).toDouble(),
    );
  }

  double get _metadataCompletionProgress {
    final elapsed = _activeUnchecking
        ? (AppMotion.checkboxUncheck.inMilliseconds *
            (1 - _completionMotion.value))
        : AppMotion.checkComplete.inMilliseconds * _completionMotion.value;
    final progress = (elapsed / 320).clamp(0.0, 1.0).toDouble();
    return _activeUnchecking ? 1 - progress : progress;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_completionMotion, _pressMotion]),
      builder: (context, child) => _buildRow(context),
    );
  }

  Widget _buildRow(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final checkboxBuilder = widget.checkboxAnimationBuilder;
    final completionProgress = _completionMotion.value;
    final textProgress =
        checkboxBuilder == null ? 0.0 : _textCompletionProgress;
    final strikeProgress = checkboxBuilder == null ? 0.0 : _strikeProgress;
    final metadataProgress =
        checkboxBuilder == null ? 0.0 : _metadataCompletionProgress;
    final baseTitleStyle = widget.titleStyle ??
        AppTypography.inboxTaskTitle.copyWith(
          color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
        );
    final titleStyle = baseTitleStyle.copyWith(
      color: Color.lerp(
        baseTitleStyle.color,
        isDark ? AppColors.darkTextSecondary : AppColors.completedText,
        textProgress,
      ),
    );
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
          _CheckboxReveal(
            visible: widget.showCheckbox,
            child: KeyedSubtree(
              key: _checkboxKey,
              child: Listener(
                onPointerDown: (_) => _setCheckboxPressed(true),
                onPointerUp: (_) => _setCheckboxPressed(false),
                onPointerCancel: (_) => _setCheckboxPressed(false),
                child: AppPressableSurface(
                  onPressed: _handleCheckboxTap,
                  semanticLabel: widget.checkboxSemanticLabel,
                  overlayColor: Colors.transparent,
                  constraints: const BoxConstraints(
                    minWidth: InboxTaskRowTokens.checkboxTapTargetSize,
                    minHeight: InboxTaskRowTokens.checkboxTapTargetSize,
                    maxHeight: InboxTaskRowTokens.checkboxTapTargetSize,
                  ),
                  child: checkboxBuilder?.call(
                        progress: completionProgress,
                        pressScale: _pressMotion.value,
                        unchecking: _activeUnchecking,
                      ) ??
                      widget.checkbox,
                ),
              ),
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
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              const titleTextHeightBehavior =
                                  TextHeightBehavior(
                                applyHeightToFirstAscent: false,
                                applyHeightToLastDescent: false,
                              );
                              final titlePainter = TextPainter(
                                text: TextSpan(
                                  text: widget.title,
                                  style: titleStyle,
                                ),
                                textDirection: Directionality.of(context),
                                textScaler: MediaQuery.textScalerOf(context),
                                textHeightBehavior: titleTextHeightBehavior,
                                maxLines: 1,
                                ellipsis: '…',
                              )..layout(maxWidth: constraints.maxWidth);
                              return SizedBox(
                                width: constraints.maxWidth,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    AppSearchHighlightedText(
                                      text: widget.title,
                                      query: widget.searchQuery,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textHeightBehavior:
                                          titleTextHeightBehavior,
                                      style: titleStyle,
                                    ),
                                    if (strikeProgress > 0)
                                      Positioned(
                                        left: 0,
                                        top: 0,
                                        child: CustomPaint(
                                          size: Size(
                                            titlePainter.width,
                                            titlePainter.height,
                                          ),
                                          painter: _InboxTaskTitleStrikePainter(
                                            progress: strikeProgress,
                                            color: isDark
                                                ? AppColors.darkTextTertiary
                                                : AppColors.completedMeta,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: InboxTaskRowTokens.contentVerticalGap),
                AppMotionOpacityValue(
                  value: 1 - 0.4 * metadataProgress,
                  child: Transform.translate(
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
          if (widget.trailing case final trailing?) ...[
            const SizedBox(width: AppSpacing.sm),
            SizedBox(
              height: InboxTaskRowTokens.checkboxTapTargetSize,
              child: Center(child: trailing),
            ),
          ],
        ],
      ),
    );
  }
}

class _InboxTaskTitleStrikePainter extends CustomPainter {
  const _InboxTaskTitleStrikePainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width * progress, size.height * 0.5),
      Paint()
        ..color = color
        ..strokeWidth = AppSpacing.micro
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _InboxTaskTitleStrikePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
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
          child: AppProgressBar(
            height: AppSpacing.xs2,
            value: safeCompleted / safeTotal,
            color: colors.primary,
            trackColor: colors.primary.withValues(alpha: 0.14),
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

/// Fades the leading checkbox out in place, keeping its layout slot so the
/// row never shifts.
class _CheckboxReveal extends StatelessWidget {
  const _CheckboxReveal({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: AppMotionOpacity(visible: visible, child: child),
      ),
    );
  }
}
