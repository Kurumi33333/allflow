import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_shadows.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/core/theme/app_typography.dart';
import 'package:allflow/shared/widgets/actions/app_context_menu.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:motor/motor.dart';

part '_app_slidable_action_row_internals.dart';

class AppSlidableAction {
  const AppSlidableAction({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.onPressed,
    this.showLabel = false,
    this.foregroundColor = Colors.white,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;
  final bool showLabel;
}

enum AppSlidableSurfaceStyle {
  card,
  divider,
}

class AppSlidableActionRow extends StatelessWidget {
  const AppSlidableActionRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.groupTag,
    this.surfaceStyle = AppSlidableSurfaceStyle.card,
    this.horizontalSurfaceInset = AppSpacing.none,
    this.showBottomDivider = true,
    this.dividerIndent,
    this.contextMenuItems = const [],
    this.contextMenuRadius,
    this.contextMenuPreviewInset = AppSpacing.none,
  });

  final Widget child;
  final List<AppSlidableAction> startActions;
  final List<AppSlidableAction> endActions;
  final Object? groupTag;
  final AppSlidableSurfaceStyle surfaceStyle;
  final double horizontalSurfaceInset;
  final bool showBottomDivider;

  /// With [AppSlidableSurfaceStyle.divider]: draws the separator as a 0.5px
  /// hairline starting this far from the leading edge (iOS plain list).
  final double? dividerIndent;
  final List<AppContextMenuItem<void>> contextMenuItems;
  final double? contextMenuRadius;
  final double contextMenuPreviewInset;

  @override
  Widget build(BuildContext context) {
    final movingSurface = _AppSlidableMovingSurface(
      surfaceStyle: surfaceStyle,
      horizontalInset: horizontalSurfaceInset,
      showBottomDivider: showBottomDivider,
      dividerIndent: dividerIndent,
      child: child,
    );
    final surface = contextMenuItems.isEmpty
        ? movingSurface
        : AppContextMenuRegion<void>(
            items: contextMenuItems,
            liftRadius: contextMenuRadius,
            previewHorizontalInset: contextMenuPreviewInset,
            child: movingSurface,
          );

    final bottomGap = switch (surfaceStyle) {
      AppSlidableSurfaceStyle.card => AppSpacing.sm,
      AppSlidableSurfaceStyle.divider => AppSpacing.none,
    };

    return Padding(
      padding: EdgeInsets.only(bottom: bottomGap),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (startActions.isEmpty && endActions.isEmpty) {
            return surface;
          }
          final rowWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : AppSpacing.none;
          return Slidable(
            key: key,
            groupTag: groupTag,
            startActionPane: _buildPane(startActions, rowWidth),
            endActionPane: _buildPane(endActions, rowWidth),
            child: surface,
          );
        },
      ),
    );
  }

  ActionPane? _buildPane(List<AppSlidableAction> actions, double rowWidth) {
    if (actions.isEmpty) return null;
    final actionWidth = actions.first.showLabel
        ? AppSlidableTokens.labeledActionWidth
        : AppSlidableTokens.capsuleHeight;
    final extentRatio = rowWidth <= AppSpacing.none
        ? AppMotion.visibleProgress
        : (AppSlidableTokens.actionPaneWidth(
                  actions.length,
                  actionWidth: actionWidth,
                ) /
                rowWidth)
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
    return ActionPane(
      motion: const _AppSlidableActionLaneMotion(),
      extentRatio: extentRatio,
      children: [
        for (var index = 0; index < actions.length; index += 1)
          AppSlideCapsuleAction(
            action: actions[index],
            actionIndex: index,
            actionCount: actions.length,
            actionWidth: actionWidth,
          ),
      ],
    );
  }
}

class AppSlidableActionScope extends StatelessWidget {
  const AppSlidableActionScope({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SlidableAutoCloseBehavior(child: child);
  }
}

class AppSlidableTaskRow extends StatelessWidget {
  static const surfaceKey = ValueKey('app-slidable-task-row-surface');

  const AppSlidableTaskRow({
    super.key,
    required this.taskId,
    required this.completed,
    required this.onCompleteToggle,
    required this.onEdit,
    required this.onDelete,
    required this.child,
    this.onSendToSpace,
    this.onReschedule,
    this.surfaceStyle = AppSlidableSurfaceStyle.card,
    this.horizontalSurfaceInset = AppSpacing.none,
    this.showBottomDivider = true,
    this.dividerIndent,
  });

  final String taskId;
  final bool completed;
  final VoidCallback onCompleteToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onSendToSpace;
  final VoidCallback? onReschedule;
  final Widget child;
  final AppSlidableSurfaceStyle surfaceStyle;
  final double horizontalSurfaceInset;
  final bool showBottomDivider;
  final double? dividerIndent;

  @override
  Widget build(BuildContext context) {
    final contextItems = [
      if (onSendToSpace != null)
        AppContextMenuItem<void>(
          label: '发布到空间',
          icon: AppIcons.send,
          onPressed: onSendToSpace,
        ),
      AppContextMenuItem<void>(
        label: completed ? '恢复' : '完成',
        icon:
            completed ? AppIcons.restart_alt_outlined : AppIcons.check_rounded,
        onPressed: onCompleteToggle,
      ),
      if (!completed)
        AppContextMenuItem<void>(
          label: '改期',
          icon: AppIcons.calendar_month,
          onPressed: onReschedule ?? onEdit,
        ),
      AppContextMenuItem<void>(
        label: '编辑',
        icon: AppIcons.edit_outlined,
        onPressed: onEdit,
      ),
      const AppContextMenuItem<void>.separator(),
      AppContextMenuItem<void>(
        label: '删除',
        icon: AppIcons.delete_outline,
        destructive: true,
        onPressed: onDelete,
      ),
    ];

    return AppSlidableActionRow(
      key: ValueKey('slidable-task-$taskId'),
      groupTag: 'task-actions',
      surfaceStyle: surfaceStyle,
      horizontalSurfaceInset: horizontalSurfaceInset,
      showBottomDivider: showBottomDivider,
      dividerIndent: dividerIndent,
      contextMenuPreviewInset: AppSpacing.sm,
      endActions: [
        if (!completed)
          AppSlidableAction(
            icon: onReschedule == null
                ? AppIcons.edit_outlined
                : AppIcons.calendar_month,
            label: onReschedule == null ? '编辑' : '改期',
            backgroundColor: AppColors.of(context).primary,
            foregroundColor: AppColors.of(context).primaryForeground,
            onPressed: onReschedule ?? onEdit,
          ),
        AppSlidableAction(
          icon: AppIcons.delete_outline,
          label: '删除',
          backgroundColor: AppColors.danger,
          onPressed: onDelete,
        ),
      ],
      contextMenuItems: contextItems,
      contextMenuRadius: surfaceStyle == AppSlidableSurfaceStyle.card
          ? AppSlidableTokens.rowRadius
          : null,
      child: child,
    );
  }
}
