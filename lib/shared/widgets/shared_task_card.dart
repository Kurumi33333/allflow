import 'package:allflow/core/formatters/date_formatters.dart';
import 'package:allflow/core/l10n/context_l10n.dart';
import 'package:allflow/core/auth/current_user.dart';
import 'package:allflow/l10n/app_localizations.dart';
import 'package:allflow/core/theme/app_action_tokens.dart';
import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icon_tokens.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_radius.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/models/shared_task.dart';
import 'package:allflow/shared/widgets/actions/app_button.dart';
import 'package:allflow/shared/widgets/actions/app_icon_button.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:allflow/shared/widgets/app_bottom_sheet_scaffold.dart';
import 'package:allflow/shared/widgets/app_meta_badge.dart';
import 'package:flutter/material.dart';

class SharedTaskCard extends StatelessWidget {
  const SharedTaskCard({
    super.key,
    required this.task,
    required this.onIgnore,
    required this.onAdd,
    this.onRestore,
    this.onEdit,
    this.onDelete,
    this.onClaim,
    this.onComplete,
    this.assigneeName,
    this.currentUserId,
    this.ignored = false,
    this.canManage = false,
    this.showDivider = true,
  });

  final SharedTask task;
  final VoidCallback onIgnore;
  final VoidCallback onAdd;
  final VoidCallback? onRestore;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onClaim;
  final VoidCallback? onComplete;
  final String? assigneeName;
  final String? currentUserId;
  final bool ignored;
  final bool canManage;

  /// Hairline under the row; the last row of a list turns it off.
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    final publisher =
        task.postedBy.trim().isEmpty ? '未知' : task.postedBy.trim();
    final initial = task.postedBy.isNotEmpty
        ? task.postedBy.substring(0, 1).toUpperCase()
        : '?';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(l10n, publisher, initial, colors),
              Padding(
                padding: const EdgeInsets.only(left: _contentIndent),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    _buildDueDateRow(colors),
                    if (task.assigneeId != null ||
                        task.status != SharedTaskStatus.open) ...[
                      const SizedBox(height: AppSpacing.sm),
                      _buildResponsibilityRow(colors),
                    ],
                    if (_hasReadableDetails(task)) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _buildDetailsRow(context, l10n, colors),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    _buildActionRow(l10n, colors),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Padding(
            padding: const EdgeInsets.only(left: _contentIndent),
            child: SizedBox(
              height: AppSlidableTokens.hairlineThickness,
              child: ColoredBox(color: colors.border),
            ),
          ),
      ],
    );
  }

  /// Avatar (2 * radius) plus its gap: where the title text starts.
  static const double _contentIndent = 32 + AppSpacing.sm;

  Widget _buildResponsibilityRow(AppColorsExtension colors) {
    final status = task.status;
    final statusBadge = AppMetaBadge(
      label: switch (status) {
        SharedTaskStatus.open => '待认领',
        SharedTaskStatus.inProgress => '进行中',
        SharedTaskStatus.completed => '已完成',
      },
      leading: Icon(switch (status) {
        SharedTaskStatus.open => AppIcons.person_outline,
        SharedTaskStatus.inProgress => AppIcons.access_time_outlined,
        SharedTaskStatus.completed => AppIcons.check_circle_outline,
      }),
      variant: switch (status) {
        SharedTaskStatus.open => AppMetaBadgeVariant.neutral,
        SharedTaskStatus.inProgress => AppMetaBadgeVariant.collaborative,
        SharedTaskStatus.completed => AppMetaBadgeVariant.muted,
      },
    );
    final assignee = assigneeName?.trim();
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        statusBadge,
        if (task.assigneeId != null)
          AppMetaBadge(
            label: assignee == null || assignee.isEmpty
                ? '已分配负责人'
                : '负责人：$assignee',
            leading: Icon(AppIcons.person),
            variant: AppMetaBadgeVariant.muted,
          ),
      ],
    );
  }

  Widget _buildHeader(
    AppLocalizations l10n,
    String publisher,
    String initial,
    AppColorsExtension colors,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: colors.primary,
          child: Text(
            initial,
            style: AppTypography.captionBold.copyWith(
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.spacesPostedBy(publisher),
                style: AppTypography.meta.copyWith(
                  color: colors.textTertiary,
                ),
              ),
              const SizedBox(height: AppSpacing.micro),
              Text(
                task.title,
                style: AppTypography.titleMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (task.isImportant) ...[
          AppMetaBadge.important(),
          if (!ignored && canManage) ...[
            const SizedBox(width: AppSpacing.xs2),
            AppIconButton(
              icon: AppIcons.edit_outlined,
              tooltip: l10n.sharedTaskEditTitle,
              semanticLabel: l10n.sharedTaskEditTitle,
              variant: AppActionVariant.tertiary,
              size: AppActionSize.sm,
              shape: AppIconButtonShape.roundedRect,
              onPressed: onEdit,
            ),
            const SizedBox(width: AppSpacing.xs2),
            AppIconButton(
              icon: AppIcons.delete_outline,
              tooltip: l10n.sharedTaskDeleteTitle,
              semanticLabel: l10n.sharedTaskDeleteTitle,
              variant: AppActionVariant.danger,
              size: AppActionSize.sm,
              shape: AppIconButtonShape.roundedRect,
              onPressed: onDelete,
            ),
          ],
        ] else if (!ignored && canManage) ...[
          const SizedBox(width: AppSpacing.xs2),
          AppIconButton(
            icon: AppIcons.edit_outlined,
            tooltip: l10n.sharedTaskEditTitle,
            semanticLabel: l10n.sharedTaskEditTitle,
            variant: AppActionVariant.tertiary,
            size: AppActionSize.sm,
            shape: AppIconButtonShape.roundedRect,
            onPressed: onEdit,
          ),
          const SizedBox(width: AppSpacing.xs2),
          AppIconButton(
            icon: AppIcons.delete_outline,
            tooltip: l10n.sharedTaskDeleteTitle,
            semanticLabel: l10n.sharedTaskDeleteTitle,
            variant: AppActionVariant.danger,
            size: AppActionSize.sm,
            shape: AppIconButtonShape.roundedRect,
            onPressed: onDelete,
          ),
        ],
      ],
    );
  }

  Widget _buildDueDateRow(AppColorsExtension colors) {
    return Row(
      children: [
        Icon(
          AppIcons.calendar_today_outlined,
          size: AppIconTokens.xxs,
          color: colors.error,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          formatSharedDue(task.dueAt),
          style: AppTypography.meta.copyWith(
            color: colors.error,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsRow(
    BuildContext context,
    AppLocalizations l10n,
    AppColorsExtension colors,
  ) {
    return AppPressableSurface(
      onPressed: () {
        showAppBottomSheet<void>(
          context: context,
          builder: (_) => _SharedTaskDetailsSheet(task: task),
        );
      },
      tooltip: l10n.sharedTaskViewDetails,
      semanticLabel: l10n.sharedTaskViewDetails,
      customBorder: AppShapes.smoothRect(AppRadius.sm),
      constraints: const BoxConstraints(minHeight: AppSpacing.xxl),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Icon(
            AppIcons.notes_outlined,
            size: AppSpacing.md,
            color: colors.primary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              l10n.sharedTaskViewDetails,
              style: AppTypography.bodySmall.copyWith(color: colors.primary),
            ),
          ),
          Icon(
            AppIcons.chevron_right,
            size: AppSpacing.sm2,
            color: colors.textTertiary,
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow(
    AppLocalizations l10n,
    AppColorsExtension colors,
  ) {
    if (ignored) {
      return AppButton(
        label: l10n.spacesRestoreTask,
        size: AppActionSize.sm,
        leading: Icon(AppIcons.restart_alt_outlined),
        onPressed: onRestore,
      );
    }

    if (task.status == SharedTaskStatus.completed) {
      return Text(
        '此任务已标记完成',
        style: AppTypography.meta.copyWith(color: colors.textTertiary),
      );
    }

    final activeUserId = currentUserId ?? currentUserIdOrLocal();
    final isAssignedToCurrentUser = task.assigneeId == activeUserId;
    if (onClaim != null && task.assigneeId == null) {
      return Row(
        children: [
          Expanded(
            child: AppButton(
              label: l10n.spacesIgnore,
              size: AppActionSize.sm,
              variant: AppActionVariant.tertiary,
              onPressed: onIgnore,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            flex: 2,
            child: AppButton(
              label: '认领并加入待办',
              size: AppActionSize.sm,
              leading: Icon(AppIcons.check),
              onPressed: onClaim,
            ),
          ),
        ],
      );
    }

    if (isAssignedToCurrentUser && onComplete != null) {
      return Row(
        children: [
          Expanded(
            child: AppButton(
              label: '加入我的待办',
              size: AppActionSize.sm,
              variant: AppActionVariant.tertiary,
              onPressed: onAdd,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppButton(
              label: '标记完成',
              size: AppActionSize.sm,
              leading: Icon(AppIcons.check),
              onPressed: onComplete,
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: AppButton(
            label: l10n.spacesIgnore,
            size: AppActionSize.sm,
            variant: AppActionVariant.tertiary,
            onPressed: onIgnore,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppButton(
            label: l10n.spacesAddToMyTodo,
            size: AppActionSize.sm,
            onPressed: onAdd,
          ),
        ),
      ],
    );
  }
}

class _SharedTaskDetailsSheet extends StatelessWidget {
  const _SharedTaskDetailsSheet({required this.task});

  final SharedTask task;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = AppColors.of(context);
    final note = _readableSharedTaskNote(task);
    final source = _readableSharedTaskSource(task);

    return AppBottomSheetScaffold(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: AppTypography.titleLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  AppIcons.calendar_today_outlined,
                  size: AppSpacing.md,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  formatSharedDue(task.dueAt),
                  style: AppTypography.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
            if (note != null)
              _SharedTaskDetailsSection(
                label: l10n.sharedTaskNoteLabel,
                content: note,
                colors: colors,
              ),
            if (source != null)
              _SharedTaskDetailsSection(
                label: l10n.sharedTaskSourceLabel,
                content: source,
                colors: colors,
              ),
          ],
        ),
      ),
    );
  }
}

class _SharedTaskDetailsSection extends StatelessWidget {
  const _SharedTaskDetailsSection({
    required this.label,
    required this.content,
    required this.colors,
  });

  final String label;
  final String content;
  final AppColorsExtension colors;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(color: colors.textTertiary),
          ),
          const SizedBox(height: AppSpacing.xs2),
          Text(
            content,
            style: AppTypography.bodyMedium.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}

bool _hasReadableDetails(SharedTask task) =>
    _readableSharedTaskNote(task) != null ||
    _readableSharedTaskSource(task) != null;

String? _readableSharedTaskNote(SharedTask task) => _nonEmptyText(task.note);

String? _readableSharedTaskSource(SharedTask task) =>
    task.sourceVisible ? _nonEmptyText(task.sourceText) : null;

String? _nonEmptyText(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}
