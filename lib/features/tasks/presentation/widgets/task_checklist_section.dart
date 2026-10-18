import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_checkbox.dart';
import 'package:allflow/features/home/presentation/widgets/inbox_task_row_tokens.dart';
import 'package:allflow/features/tasks/presentation/widgets/edit_task_common_widgets.dart';
import 'package:allflow/models/task_checklist_item.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

class TaskChecklistSection extends StatefulWidget {
  const TaskChecklistSection({
    super.key,
    required this.items,
    required this.onChanged,
  });

  final List<TaskChecklistItem> items;
  final ValueChanged<List<TaskChecklistItem>> onChanged;

  @override
  State<TaskChecklistSection> createState() => _TaskChecklistSectionState();
}

class _TaskChecklistSectionState extends State<TaskChecklistSection> {
  static const _uuid = Uuid();

  late final TextEditingController _newItemController;

  @override
  void initState() {
    super.initState();
    _newItemController = TextEditingController();
  }

  @override
  void dispose() {
    _newItemController.dispose();
    super.dispose();
  }

  void _addItem() {
    final title = _newItemController.text.trim();
    if (title.isEmpty) return;
    widget.onChanged([
      ...widget.items,
      TaskChecklistItem(id: _uuid.v4(), title: title),
    ]);
    _newItemController.clear();
  }

  void _toggleItem(TaskChecklistItem item, bool? value) {
    if (value == null) return;
    widget.onChanged([
      for (final current in widget.items)
        if (current.id == item.id)
          current.copyWith(isCompleted: value)
        else
          current,
    ]);
  }

  void _removeItem(TaskChecklistItem item) {
    widget.onChanged([
      for (final current in widget.items)
        if (current.id != item.id) current,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    final completed = widget.items.where((item) => item.isCompleted).length;
    final total = widget.items.length;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EditTaskSectionHeader(
          title: l10n.taskChecklistTitle,
          trailing: total > 0
              ? Text(
                  l10n.taskChecklistProgress(completed, total),
                  style: AppTypography.meta.copyWith(
                    color: colors.textTertiary,
                  ),
                )
              : null,
        ),
        EditTaskSectionCard(
          isDark: isDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.items.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.cardPadding,
                    AppSpacing.md,
                    AppSpacing.cardPadding,
                    AppSpacing.xs,
                  ),
                  child: AppProgressBar(
                    height: AppSpacing.xs2,
                    value: completed / total,
                    color: colors.primary,
                    trackColor: colors.primary.withValues(alpha: 0.14),
                  ),
                ),
                for (final item in widget.items) ...[
                  _buildItemRow(context, item),
                  EditTaskDivider(isDark: isDark, indented: false),
                ],
              ],
              Row(
                children: [
                  const SizedBox(width: AppSpacing.cardPadding),
                  Expanded(
                    child: TextField(
                      controller: _newItemController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addItem(),
                      decoration: InputDecoration(
                        hintText: l10n.taskChecklistAddHint,
                        hintStyle: AppTypography.bodyLarge.copyWith(
                          color: colors.textTertiary,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                      ),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _newItemController,
                    builder: (context, value, _) => AppIconButton(
                      icon: AppIcons.add,
                      tooltip: l10n.taskChecklistAddHint,
                      variant: AppActionVariant.tertiary,
                      size: AppActionSize.sm,
                      shape: AppIconButtonShape.roundedRect,
                      shadowEnabled: false,
                      onPressed: value.text.trim().isEmpty ? null : _addItem,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItemRow(BuildContext context, TaskChecklistItem item) {
    final colors = AppColors.of(context);
    final textColor = item.isCompleted
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : Theme.of(context).colorScheme.onSurface;
    return Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.sm,
          right: AppSpacing.sm,
        ),
        child: Row(
          children: [
            AppPressableSurface(
              key: ValueKey('task-checklist-toggle-${item.id}'),
              onPressed: () {
                HapticFeedback.selectionClick();
                _toggleItem(item, !item.isCompleted);
              },
              semanticLabel: item.title,
              selected: item.isCompleted,
              customBorder: const CircleBorder(),
              constraints: const BoxConstraints.tightFor(
                width: InboxTaskRowTokens.checkboxTapTargetSize,
                height: InboxTaskRowTokens.checkboxTapTargetSize,
              ),
              child: InboxTaskCheckbox(
                checked: item.isCompleted,
                progress: item.isCompleted ? 1 : 0,
                borderColor: colors.border,
                checkColor: colors.primary,
                fillColor: item.isCompleted ? colors.primaryLight : null,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodyLarge.copyWith(
                  color: textColor,
                  decoration:
                      item.isCompleted ? TextDecoration.lineThrough : null,
                  decorationColor: textColor,
                ),
              ),
            ),
            AppIconButton(
              icon: AppIcons.delete_outline,
              tooltip: context.l10n.taskChecklistRemove,
              variant: AppActionVariant.tertiary,
              size: AppActionSize.sm,
              shape: AppIconButtonShape.roundedRect,
              shadowEnabled: false,
              onPressed: () => _removeItem(item),
            ),
          ],
        ));
  }
}
