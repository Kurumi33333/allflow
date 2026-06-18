import 'package:allflow/core/theme/app_colors.dart';
import 'package:allflow/core/theme/app_icons.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/core/theme/app_shapes.dart';
import 'package:allflow/core/theme/app_slidable_tokens.dart';
import 'package:allflow/core/theme/app_spacing.dart';
import 'package:allflow/shared/widgets/actions/app_pressable_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:motor/motor.dart';

class AppSlidableAction {
  const AppSlidableAction({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final VoidCallback onPressed;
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
  });

  final Widget child;
  final List<AppSlidableAction> startActions;
  final List<AppSlidableAction> endActions;
  final Object? groupTag;
  final AppSlidableSurfaceStyle surfaceStyle;
  final double horizontalSurfaceInset;
  final bool showBottomDivider;

  @override
  Widget build(BuildContext context) {
    final movingSurface = _AppSlidableMovingSurface(
      surfaceStyle: surfaceStyle,
      horizontalInset: horizontalSurfaceInset,
      showBottomDivider: showBottomDivider,
      child: child,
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
            return movingSurface;
          }
          final rowWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : AppSpacing.none;
          return Slidable(
            key: key,
            groupTag: groupTag,
            startActionPane: _buildPane(startActions, rowWidth),
            endActionPane: _buildPane(endActions, rowWidth),
            child: movingSurface,
          );
        },
      ),
    );
  }

  ActionPane? _buildPane(List<AppSlidableAction> actions, double rowWidth) {
    if (actions.isEmpty) return null;
    final extentRatio = rowWidth <= AppSpacing.none
        ? AppMotion.visibleProgress
        : (AppSlidableTokens.actionPaneWidth(actions.length) / rowWidth)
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
    this.surfaceStyle = AppSlidableSurfaceStyle.card,
    this.horizontalSurfaceInset = AppSpacing.none,
    this.showBottomDivider = true,
  });

  final String taskId;
  final bool completed;
  final VoidCallback onCompleteToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onSendToSpace;
  final Widget child;
  final AppSlidableSurfaceStyle surfaceStyle;
  final double horizontalSurfaceInset;
  final bool showBottomDivider;

  @override
  Widget build(BuildContext context) {
    return AppSlidableActionRow(
      key: ValueKey('slidable-task-$taskId'),
      groupTag: 'task-actions',
      surfaceStyle: surfaceStyle,
      horizontalSurfaceInset: horizontalSurfaceInset,
      showBottomDivider: showBottomDivider,
      startActions: [
        if (onSendToSpace != null)
          AppSlidableAction(
            icon: AppIcons.send,
            label: '发送',
            backgroundColor: AppColors.sharedFg,
            onPressed: onSendToSpace!,
          ),
        AppSlidableAction(
          icon: completed
              ? AppIcons.restart_alt_outlined
              : AppIcons.check_rounded,
          label: completed ? '恢复' : '完成',
          backgroundColor: completed ? AppColors.warning : AppColors.success,
          onPressed: onCompleteToggle,
        ),
      ],
      endActions: [
        AppSlidableAction(
          icon: AppIcons.edit_outlined,
          label: '编辑',
          backgroundColor: AppColors.primary,
          onPressed: onEdit,
        ),
        AppSlidableAction(
          icon: AppIcons.delete_outline,
          label: '删除',
          backgroundColor: AppColors.error,
          onPressed: onDelete,
        ),
      ],
      child: child,
    );
  }
}

class AppSlideCapsuleAction extends StatelessWidget {
  static const laneKey = ValueKey('app-slidable-action-lane');
  static const revealScaleKey = ValueKey('app-slidable-action-reveal-scale');

  const AppSlideCapsuleAction({
    super.key,
    required this.action,
    required this.actionIndex,
    required this.actionCount,
  });

  final AppSlidableAction action;
  final int actionIndex;
  final int actionCount;

  @override
  Widget build(BuildContext context) {
    final paneData = ActionPane.of(context);
    // startPane(alignment.x = -1) → 胶囊贴 lane 右沿（=卡片左沿）
    // endPane  (alignment.x =  1) → 胶囊贴 lane 左沿（=卡片右沿）
    final edge = paneData == null
        ? Alignment.center
        : Alignment(-paneData.alignment.x, 0);
    final leftGap = edge.x < 0 ? AppSlidableTokens.capsuleGap : AppSpacing.none;
    final rightGap =
        edge.x > 0 ? AppSlidableTokens.capsuleGap : AppSpacing.none;
    return Padding(
      padding: EdgeInsets.only(left: leftGap, right: rightGap),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : AppSlidableTokens.capsuleHeight;
          final buttonSize = maxWidth < AppSlidableTokens.capsuleHeight
              ? maxWidth
              : AppSlidableTokens.capsuleHeight;
          final content = AppPressableSurface(
            onPressed: action.onPressed,
            semanticLabel: action.label,
            backgroundColor: action.backgroundColor,
            customBorder: AppShapes.circle(),
            constraints: BoxConstraints(
              minWidth: buttonSize,
              maxWidth: buttonSize,
              minHeight: buttonSize,
              maxHeight: buttonSize,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  action.icon,
                  size: AppSlidableTokens.capsuleIconSize,
                  color: Colors.white,
                ),
              ],
            ),
          );

          return _SlideCapsuleReveal(
            actionIndex: actionIndex,
            actionCount: actionCount,
            child: content,
          );
        },
      ),
    );
  }
}

/// 滑动面 = 完整任务卡：白底 + 恒定四角圆角 + 细描边，作为实体整体滑出。
/// 不再依赖外层「大卡」分组，露出区直接是页面灰底 + 浮动胶囊。
class _AppSlidableMovingSurface extends StatelessWidget {
  const _AppSlidableMovingSurface({
    required this.surfaceStyle,
    required this.horizontalInset,
    required this.showBottomDivider,
    required this.child,
  });

  final AppSlidableSurfaceStyle surfaceStyle;
  final double horizontalInset;
  final bool showBottomDivider;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = _buildSurface(context, isDark);
    if (horizontalInset <= AppSpacing.none) return surface;

    final controller = Slidable.of(context);
    if (controller == null) return surface;

    return AnimatedBuilder(
      animation: controller.animation,
      child: surface,
      builder: (context, child) {
        final direction = controller.direction.value;
        final extentRatio = direction > 0
            ? controller.startActionPaneExtentRatio
            : direction < 0
                ? controller.endActionPaneExtentRatio
                : AppSpacing.none;
        final progress = extentRatio <= AppSpacing.none
            ? AppSpacing.none
            : (controller.animation.value / extentRatio)
                .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
                .toDouble();
        return Transform.translate(
          offset: Offset(-direction * horizontalInset * progress, 0),
          child: child,
        );
      },
    );
  }

  Widget _buildSurface(BuildContext context, bool isDark) {
    if (surfaceStyle == AppSlidableSurfaceStyle.divider) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: horizontalInset),
        child: Container(
          key: AppSlidableTaskRow.surfaceKey,
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border(
              bottom: showBottomDivider
                  ? const BorderSide(color: AppColors.divider)
                  : BorderSide.none,
            ),
          ),
          child: child,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalInset),
      child: Container(
        key: AppSlidableTaskRow.surfaceKey,
        clipBehavior: Clip.antiAlias,
        decoration: ShapeDecoration(
          color:
              isDark ? AppColors.darkTaskCardSurface : AppColors.surfaceRaised,
          shape: AppShapes.smoothRect(
            AppSlidableTokens.rowRadius,
            side: BorderSide(
              color: (isDark ? AppColors.darkBorder : AppColors.borderSubtle)
                  .withValues(alpha: AppSlidableTokens.cardBorderAlpha),
            ),
          ),
        ),
        child: child,
      ),
    );
  }
}

/// 露出区不铺底色——透明让页面灰底透出，胶囊固定在最终位置。
class _AppSlidableActionLaneMotion extends StatelessWidget {
  const _AppSlidableActionLaneMotion();

  @override
  Widget build(BuildContext context) {
    final paneData = ActionPane.of(context)!;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: paneData.alignment.x < 0
            ? AppSlidableTokens.outerEdgeGap
            : AppSpacing.none,
        end: paneData.alignment.x > 0
            ? AppSlidableTokens.outerEdgeGap
            : AppSpacing.none,
      ),
      child: Flex(
        key: AppSlideCapsuleAction.laneKey,
        direction: paneData.direction,
        mainAxisAlignment: paneData.alignment.x > 0
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        children: paneData.children,
      ),
    );
  }
}

class _SlideCapsuleReveal extends StatelessWidget {
  const _SlideCapsuleReveal({
    required this.actionIndex,
    required this.actionCount,
    required this.child,
  });

  final int actionIndex;
  final int actionCount;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.systemReduced(context)) return child;
    final controller = Slidable.of(context);
    final paneData = ActionPane.of(context);
    if (controller == null || paneData == null) return child;

    return AnimatedBuilder(
      animation: controller.animation,
      child: child,
      builder: (context, child) {
        final rawProgress = (controller.animation.value / paneData.extentRatio)
            .clamp(AppMotion.hiddenProgress, AppMotion.visibleProgress)
            .toDouble();
        final progress = _actionRevealProgress(paneData, rawProgress);
        return SingleMotionBuilder(
          motion: AppMotion.slidableActionRevealMotion(context),
          from: AppMotion.hiddenProgress,
          value: progress,
          child: child,
          builder: (context, value, child) {
            final opacityValue = value
                .clamp(
                  AppMotion.hiddenProgress,
                  AppMotion.visibleProgress,
                )
                .toDouble();
            final scale = AppSlidableTokens.capsuleRevealScale +
                (AppMotion.visibleProgress -
                        AppSlidableTokens.capsuleRevealScale) *
                    value;
            return Transform.scale(
              key: AppSlideCapsuleAction.revealScaleKey,
              scale: scale,
              alignment: Alignment.center,
              child: Opacity(
                opacity: opacityValue,
                child: child,
              ),
            );
          },
        );
      },
    );
  }

  double _actionRevealProgress(ActionPaneData paneData, double paneProgress) {
    final paneWidth = AppSlidableTokens.actionPaneWidth(actionCount);
    final exposedWidth = paneWidth * paneProgress;
    final revealOrder =
        paneData.alignment.x > 0 ? actionCount - actionIndex - 1 : actionIndex;
    final revealStart = AppSlidableTokens.outerEdgeGap +
        AppSlidableTokens.capsuleHeight +
        revealOrder *
            (AppSlidableTokens.capsuleHeight + AppSlidableTokens.capsuleGap);
    return exposedWidth >= revealStart
        ? AppMotion.visibleProgress
        : AppMotion.hiddenProgress;
  }
}
